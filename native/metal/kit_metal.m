/**
 * kit_metal.m — Native Apple Silicon Metal, MPS, and Accelerate backend for @pudu-lang-puda/core.
 *
 * Capabilities:
 *   - Immutable shared MTLDevice + MSL pipeline catalog loaded from kit_kernels.metallib or kernels.metal
 *     (binary, unary, SwiGLU, SIMD-group softmax, RMSNorm, LayerNorm, row reductions, RoPE, and causal GQA SDPA)
 *   - Thread-safe independent execution contexts (`kit_metal_ctx_create` / `kit_metal_ctx_destroy`)
 *     with per-context command queues, staging buffers, MPS caches, and memory budgets
 *   - Generation-tagged device-resident buffers (`MTLResourceStorageModeShared`, FP16/FP32)
 *     with overflow-safe size math and MPS row-byte alignment padding
 *   - Asynchronous command batching (`kit_metal_batch_begin` / `kit_metal_batch_commit_wait`)
 *     for zero-roundtrip GPU-to-GPU op chaining
 *   - Separate Accelerate FP64 (`cblas_dgemm`) and Metal MPS FP32/FP16 execution paths
 */

#define ACCELERATE_NEW_LAPACK
#import <Accelerate/Accelerate.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define KIT_METAL_ABI_VERSION 3
#define KIT_MAX_CONTEXTS 32
#define KIT_MAX_RESIDENT_BUFFERS 512
#define KIT_MAX_MPS_CACHE 64

#define KIT_OK 0
#define KIT_ERR_UNAVAILABLE -1
#define KIT_ERR_INVALID_ARG -2
#define KIT_ERR_ALLOC -3
#define KIT_ERR_OVERFLOW -4
#define KIT_ERR_EXEC -5
#define KIT_ERR_INVALID_HANDLE -6
#define KIT_ERR_BUDGET -7
#define KIT_ERR_SHAPE -8
#define KIT_ERR_ALIGNMENT -9
#define KIT_ERR_BATCH_STATE -10

#ifndef KIT_METAL_DIR
#define KIT_METAL_DIR "native/metal"
#endif

static id<MTLLibrary> load_metal_library(id<MTLDevice> dev) {
  NSError *err = nil;
  NSString *baseDir = [NSString stringWithUTF8String:KIT_METAL_DIR];
  NSArray<NSString *> *libCandidates = @[
    [baseDir stringByAppendingPathComponent:@"kit_kernels.metallib"],
    @"native/metal/kit_kernels.metallib"
  ];
  for (NSString *path in libCandidates) {
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
      NSURL *url = [NSURL fileURLWithPath:path];
      id<MTLLibrary> lib = [dev newLibraryWithURL:url error:&err];
      if (lib != nil) return lib;
    }
  }
  NSArray<NSString *> *srcCandidates = @[
    [baseDir stringByAppendingPathComponent:@"kernels.metal"],
    @"native/metal/kernels.metal"
  ];
  for (NSString *path in srcCandidates) {
    NSString *src = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&err];
    if (src != nil) {
      MTLCompileOptions *opts = [[MTLCompileOptions alloc] init];
      /* The kernels rely on infinities and NaN, which the default mode assumes absent. */
      if (@available(macOS 15.0, *)) {
        opts.mathMode = MTLMathModeSafe;
      } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        opts.fastMathEnabled = NO;
#pragma clang diagnostic pop
      }
      id<MTLLibrary> lib = [dev newLibraryWithSource:src options:opts error:&err];
      if (lib != nil) return lib;
    }
  }
  return nil;
}

typedef struct {
  int32_t ready;
  id<MTLDevice> device;
  id<MTLComputePipelineState> psoBinary;
  id<MTLComputePipelineState> psoUnary;
  id<MTLComputePipelineState> psoSwiglu;
  id<MTLComputePipelineState> psoSoftmax;
  id<MTLComputePipelineState> psoRmsNorm;
  id<MTLComputePipelineState> psoLayerNorm;
  id<MTLComputePipelineState> psoReduceRows;
  id<MTLComputePipelineState> psoRope;
  id<MTLComputePipelineState> psoSdpa;
  id<MTLComputePipelineState> psoAddF16;
  id<MTLComputePipelineState> psoAddBiasF16;
  id<MTLComputePipelineState> psoSwigluF16;
  id<MTLComputePipelineState> psoRmsNormF16;
  id<MTLComputePipelineState> psoRopeF16;
  id<MTLComputePipelineState> psoAttendF16;
  uint64_t workingSetBytes;
  int32_t unifiedMemory;
  int32_t maxThreadsPerGroup;
  char deviceName[128];
} KitMetalShared;

typedef struct {
  int32_t inUse;
  uint32_t generation;
  int32_t isFp16;
  int32_t rows;
  int32_t cols;
  size_t rowBytes;
  size_t byteSize;
  id<MTLBuffer> buffer;
} KitResidentBuffer;

typedef struct {
  int32_t valid;
  int32_t batches;
  int32_t m;
  int32_t k;
  int32_t n;
  int32_t transposeB;
  MPSMatrixMultiplication *gemm;
} KitMpsCacheEntry;

typedef struct {
  int32_t valid;
  int32_t k;
  int32_t n;
  int32_t transposeB;
  MPSMatrixVectorMultiplication *gemv;
} KitMpsRowCacheEntry;

typedef struct {
  int32_t inUse;
  uint32_t generation;
  pthread_mutex_t lock;
  id<MTLCommandQueue> queue;
  id<MTLBuffer> bufA;
  id<MTLBuffer> bufB;
  id<MTLBuffer> bufC;
  size_t capA;
  size_t capB;
  size_t capC;
  double *inAF64;
  size_t capInAF64;
  size_t stagedA;
  double *inBF64;
  size_t capInBF64;
  double *outF64;
  size_t capOutF64;
  float *tmpF32;
  size_t capTmpF32;
  KitResidentBuffer resident[KIT_MAX_RESIDENT_BUFFERS];
  KitMpsCacheEntry mpsCache[KIT_MAX_MPS_CACHE];
  int32_t mpsCacheNext;
  KitMpsRowCacheEntry mpsRowCache[KIT_MAX_MPS_CACHE];
  int32_t mpsRowCacheNext;
  uint64_t residentBudgetBytes;
  uint64_t residentBytes;
  uint64_t peakResidentBytes;
  uint64_t gpuOps;
  uint64_t amxOps;
  uint64_t batchCount;
  int32_t lastError;
  int32_t inBatch;
  int32_t batchOps;
  id<MTLCommandBuffer> batchCmd;
} KitMetalContext;

static KitMetalShared g_shared = {0};
static pthread_mutex_t g_registry_lock = PTHREAD_MUTEX_INITIALIZER;
static KitMetalContext g_contexts[KIT_MAX_CONTEXTS] = {0};

static int checked_mul_size(size_t a, size_t b, size_t *out) {
  return !__builtin_mul_overflow(a, b, out);
}

static int checked_mul3_size(size_t a, size_t b, size_t c, size_t *out) {
  size_t ab = 0;
  if (!checked_mul_size(a, b, &ab)) return 0;
  return checked_mul_size(ab, c, out);
}

static int checked_mul4_size(size_t a, size_t b, size_t c, size_t d, size_t *out) {
  size_t abc = 0;
  if (!checked_mul3_size(a, b, c, &abc)) return 0;
  return checked_mul_size(abc, d, out);
}

static size_t mps_aligned_row_bytes(size_t cols, size_t elemBytes) {
  size_t raw = cols * elemBytes;
  return (raw + 3u) & ~(size_t)3u;
}

static void kit_metal_init_shared(void) {
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    @autoreleasepool {
      id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
      if (dev == nil) {
        g_shared.ready = 0;
        return;
      }
      NSError *err = nil;
      id<MTLLibrary> lib = load_metal_library(dev);
      if (lib == nil) {
        g_shared.ready = 0;
        return;
      }
      g_shared.psoBinary = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_ewise_binary"] error:&err];
      g_shared.psoUnary = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_ewise_unary"] error:&err];
      g_shared.psoSwiglu = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_swiglu_f32"] error:&err];
      g_shared.psoSoftmax = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_softmax_rows"] error:&err];
      g_shared.psoRmsNorm = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rmsnorm_rows"] error:&err];
      g_shared.psoLayerNorm = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_layernorm_rows"] error:&err];
      g_shared.psoReduceRows = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_reduce_rows"] error:&err];
      g_shared.psoRope = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rope_f32"] error:&err];
      g_shared.psoSdpa = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_sdpa_causal_f32"] error:&err];
      g_shared.psoAddF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_add_f16"] error:&err];
      g_shared.psoAddBiasF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_add_bias_f16"] error:&err];
      g_shared.psoSwigluF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_swiglu_f16"] error:&err];
      g_shared.psoRmsNormF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rmsnorm_f16"] error:&err];
      g_shared.psoRopeF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rope_f16"] error:&err];
      g_shared.psoAttendF16 = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_attend_f16"] error:&err];
      if (!g_shared.psoBinary || !g_shared.psoUnary || !g_shared.psoSwiglu ||
          !g_shared.psoSoftmax || !g_shared.psoRmsNorm || !g_shared.psoLayerNorm ||
          !g_shared.psoReduceRows || !g_shared.psoRope || !g_shared.psoSdpa ||
          !g_shared.psoAddF16 || !g_shared.psoAddBiasF16 || !g_shared.psoSwigluF16 || !g_shared.psoRmsNormF16 ||
          !g_shared.psoRopeF16 || !g_shared.psoAttendF16) {
        g_shared.ready = 0;
        return;
      }
      g_shared.device = dev;
      g_shared.workingSetBytes = (uint64_t)[dev recommendedMaxWorkingSetSize];
      g_shared.unifiedMemory = [dev hasUnifiedMemory] ? 1 : 0;
      g_shared.maxThreadsPerGroup = (int32_t)[dev maxThreadsPerThreadgroup].width;
      const char *nm = [[dev name] UTF8String];
      if (nm != NULL) {
        strncpy(g_shared.deviceName, nm, sizeof(g_shared.deviceName) - 1);
        g_shared.deviceName[sizeof(g_shared.deviceName) - 1] = '\0';
      } else {
        g_shared.deviceName[0] = '\0';
      }
      g_shared.ready = 1;
    }
  });
}

static int init_context_slot(KitMetalContext *ctx, uint64_t budgetBytes) {
  pthread_mutex_init(&ctx->lock, NULL);
  ctx->inUse = 1;
  ctx->generation = ctx->generation == 0 ? 1u : ctx->generation + 1u;
  ctx->residentBudgetBytes = budgetBytes > 0 ? budgetBytes : (4ULL * 1024ULL * 1024ULL * 1024ULL);
  ctx->residentBytes = 0;
  ctx->peakResidentBytes = 0;
  ctx->gpuOps = 0;
  ctx->amxOps = 0;
  ctx->batchCount = 0;
  ctx->lastError = KIT_OK;
  ctx->inBatch = 0;
  ctx->batchOps = 0;
  ctx->batchCmd = nil;
  ctx->mpsCacheNext = 0;
  memset(ctx->resident, 0, sizeof(ctx->resident));
  memset(ctx->mpsCache, 0, sizeof(ctx->mpsCache));
  kit_metal_init_shared();
  if (g_shared.ready) {
    ctx->queue = [g_shared.device newCommandQueue];
  } else {
    ctx->queue = nil;
  }
  return 1;
}

static KitMetalContext *acquire_context(int32_t handle) {
  pthread_mutex_lock(&g_registry_lock);
  KitMetalContext *ctx = NULL;
  if (handle == 0) {
    if (!g_contexts[0].inUse) {
      init_context_slot(&g_contexts[0], 4ULL * 1024ULL * 1024ULL * 1024ULL);
    }
    ctx = &g_contexts[0];
  } else if (handle > 0) {
    uint32_t u = (uint32_t)handle;
    uint32_t slot = u & 0xFFu;
    uint32_t gen = u >> 8u;
    if (slot > 0 && slot < KIT_MAX_CONTEXTS && g_contexts[slot].inUse && g_contexts[slot].generation == gen) {
      ctx = &g_contexts[slot];
    }
  }
  pthread_mutex_unlock(&g_registry_lock);
  return ctx;
}

static int ensure_buffer(id<MTLBuffer> __strong *buf, size_t *cap, size_t bytes) {
  if (bytes == 0) bytes = 64;
  if (*buf != nil && *cap >= bytes) return 1;
  size_t nextCap = bytes < 4096 ? 4096 : bytes;
  id<MTLBuffer> allocated = [g_shared.device newBufferWithLength:nextCap options:MTLResourceStorageModeShared];
  if (allocated == nil) return 0;
  *buf = allocated;
  *cap = nextCap;
  return 1;
}

static int ensure_f64_buf(double **buf, size_t *cap, size_t count) {
  if (count == 0) count = 1;
  if (*buf != NULL && *cap >= count) return 1;
  size_t nextCap = count < 1024 ? 1024 : count;
  size_t bytes = 0;
  if (!checked_mul_size(nextCap, sizeof(double), &bytes)) return 0;
  double *ptr = (double *)realloc(*buf, bytes);
  if (ptr == NULL) return 0;
  *buf = ptr;
  *cap = nextCap;
  return 1;
}

static int ensure_f32_buf(float **buf, size_t *cap, size_t count) {
  if (count == 0) count = 1;
  if (*buf != NULL && *cap >= count) return 1;
  size_t nextCap = count < 1024 ? 1024 : count;
  size_t bytes = 0;
  if (!checked_mul_size(nextCap, sizeof(float), &bytes)) return 0;
  float *ptr = (float *)realloc(*buf, bytes);
  if (ptr == NULL) return 0;
  *buf = ptr;
  *cap = nextCap;
  return 1;
}

static MPSMatrixMultiplication *cached_mps_gemm(KitMetalContext *ctx, int32_t batches, int32_t m, int32_t k, int32_t n, int32_t transposeB) {
  for (int32_t i = 0; i < KIT_MAX_MPS_CACHE; ++i) {
    KitMpsCacheEntry *e = &ctx->mpsCache[i];
    if (e->valid && e->batches == batches && e->m == m && e->k == k && e->n == n && e->transposeB == transposeB) {
      return e->gemm;
    }
  }
  MPSMatrixMultiplication *gemm = [[MPSMatrixMultiplication alloc] initWithDevice:g_shared.device
                                                                    transposeLeft:NO
                                                                   transposeRight:(transposeB != 0)
                                                                       resultRows:(NSUInteger)m
                                                                    resultColumns:(NSUInteger)n
                                                                  interiorColumns:(NSUInteger)k
                                                                            alpha:1.0
                                                                             beta:0.0];
  gemm.batchSize = (NSUInteger)batches;
  int32_t slot = ctx->mpsCacheNext % KIT_MAX_MPS_CACHE;
  ctx->mpsCacheNext = (slot + 1) % KIT_MAX_MPS_CACHE;
  ctx->mpsCache[slot].valid = 1;
  ctx->mpsCache[slot].batches = batches;
  ctx->mpsCache[slot].m = m;
  ctx->mpsCache[slot].k = k;
  ctx->mpsCache[slot].n = n;
  ctx->mpsCache[slot].transposeB = transposeB;
  ctx->mpsCache[slot].gemm = gemm;
  return gemm;
}

static int same_shape(const KitResidentBuffer *a, const KitResidentBuffer *b) {
  return a->rows == b->rows && a->cols == b->cols;
}

static KitResidentBuffer *lookup_resident(KitMetalContext *ctx, int32_t handle) {
  if (handle <= 0) return NULL;
  uint32_t u = (uint32_t)handle;
  uint32_t slot = (u & 0xFFFu) - 1u;
  uint32_t gen = u >> 12u;
  if (slot >= KIT_MAX_RESIDENT_BUFFERS) return NULL;
  KitResidentBuffer *rb = &ctx->resident[slot];
  if (!rb->inUse) return NULL;
  if (gen != 0 && rb->generation != gen) return NULL;
  return rb;
}

/* The product of one row with a k by n matrix, or with a transposed n by k one, read as op(B)^T applied to a vector. */
static MPSMatrixVectorMultiplication *cached_mps_gemv(KitMetalContext *ctx, int32_t k, int32_t n, int32_t transposeB) {
  for (int32_t i = 0; i < KIT_MAX_MPS_CACHE; ++i) {
    KitMpsRowCacheEntry *e = &ctx->mpsRowCache[i];
    if (e->valid && e->k == k && e->n == n && e->transposeB == transposeB) return e->gemv;
  }
  MPSMatrixVectorMultiplication *gemv = [[MPSMatrixVectorMultiplication alloc] initWithDevice:g_shared.device
                                                                                    transpose:(transposeB == 0)
                                                                                         rows:(NSUInteger)n
                                                                                      columns:(NSUInteger)k
                                                                                        alpha:1.0
                                                                                         beta:0.0];
  int32_t slot = ctx->mpsRowCacheNext % KIT_MAX_MPS_CACHE;
  ctx->mpsRowCacheNext = (slot + 1) % KIT_MAX_MPS_CACHE;
  ctx->mpsRowCache[slot].valid = 1;
  ctx->mpsRowCache[slot].k = k;
  ctx->mpsRowCache[slot].n = n;
  ctx->mpsRowCache[slot].transposeB = transposeB;
  ctx->mpsRowCache[slot].gemv = gemv;
  return gemv;
}

/*
 * Records out [m, n] = a [m, k] times b, or times b^T when transposeB is set, all in one precision.
 * One half-precision row goes to the matrix-vector routine: on it the matrix-matrix routine reads
 * memory several times slower. Full precision keeps the matrix-matrix routine, which is as fast there.
 */
static void encode_product_locked(
    KitMetalContext *ctx,
    id<MTLCommandBuffer> cmd,
    id<MTLBuffer> a,
    size_t rowBytesA,
    const KitResidentBuffer *b,
    id<MTLBuffer> out,
    size_t rowBytesOut,
    int32_t m,
    int32_t k,
    int32_t n,
    int32_t transposeB) {
  MPSDataType dt = b->isFp16 ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
  MPSMatrixDescriptor *descB = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)b->rows columns:(NSUInteger)b->cols rowBytes:b->rowBytes dataType:dt];
  MPSMatrix *matB = [[MPSMatrix alloc] initWithBuffer:b->buffer descriptor:descB];
  if (m == 1 && b->isFp16) {
    MPSVector *vecA = [[MPSVector alloc] initWithBuffer:a descriptor:[MPSVectorDescriptor vectorDescriptorWithLength:(NSUInteger)k dataType:dt]];
    MPSVector *vecOut = [[MPSVector alloc] initWithBuffer:out descriptor:[MPSVectorDescriptor vectorDescriptorWithLength:(NSUInteger)n dataType:dt]];
    [cached_mps_gemv(ctx, k, n, transposeB) encodeToCommandBuffer:cmd inputMatrix:matB inputVector:vecA resultVector:vecOut];
    return;
  }
  MPSMatrixDescriptor *descA = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m columns:(NSUInteger)k rowBytes:rowBytesA dataType:dt];
  MPSMatrixDescriptor *descOut = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m columns:(NSUInteger)n rowBytes:rowBytesOut dataType:dt];
  MPSMatrix *matA = [[MPSMatrix alloc] initWithBuffer:a descriptor:descA];
  MPSMatrix *matOut = [[MPSMatrix alloc] initWithBuffer:out descriptor:descOut];
  [cached_mps_gemm(ctx, 1, m, k, n, transposeB) encodeToCommandBuffer:cmd leftMatrix:matA rightMatrix:matB resultMatrix:matOut];
}

static void write_f64_to_buf(KitMetalContext *ctx, const double *src, void *dst, int32_t rows, int32_t cols, size_t rowBytes, int32_t isFp16) {
  size_t count = (size_t)rows * (size_t)cols;
  if (isFp16) {
    vDSP_vdpsp(src, 1, ctx->tmpF32, 1, count);
    uint8_t *base = (uint8_t *)dst;
    for (int32_t r = 0; r < rows; ++r) {
      __fp16 *rowPtr = (__fp16 *)(base + (size_t)r * rowBytes);
      const float *srcRow = ctx->tmpF32 + (size_t)r * (size_t)cols;
      for (int32_t c = 0; c < cols; ++c) rowPtr[c] = (__fp16)srcRow[c];
    }
  } else {
    if (rowBytes == (size_t)cols * sizeof(float)) {
      vDSP_vdpsp(src, 1, (float *)dst, 1, count);
    } else {
      uint8_t *base = (uint8_t *)dst;
      for (int32_t r = 0; r < rows; ++r) {
        vDSP_vdpsp(src + (size_t)r * (size_t)cols, 1, (float *)(base + (size_t)r * rowBytes), 1, (size_t)cols);
      }
    }
  }
}

static void read_buf_to_f64(const void *src, double *dst, int32_t rows, int32_t cols, size_t rowBytes, int32_t isFp16) {
  if (isFp16) {
    const uint8_t *base = (const uint8_t *)src;
    for (int32_t r = 0; r < rows; ++r) {
      const __fp16 *rowPtr = (const __fp16 *)(base + (size_t)r * rowBytes);
      double *dstRow = dst + (size_t)r * (size_t)cols;
      for (int32_t c = 0; c < cols; ++c) dstRow[c] = (double)rowPtr[c];
    }
  } else {
    if (rowBytes == (size_t)cols * sizeof(float)) {
      vDSP_vspdp((const float *)src, 1, dst, 1, (size_t)rows * (size_t)cols);
    } else {
      const uint8_t *base = (const uint8_t *)src;
      for (int32_t r = 0; r < rows; ++r) {
        vDSP_vspdp((const float *)(base + (size_t)r * rowBytes), 1, dst + (size_t)r * (size_t)cols, 1, (size_t)cols);
      }
    }
  }
}

/* The first largest of `n` packed values. */
static int32_t argmax_of(const void *row, int32_t n, int32_t isFp16) {
  int32_t best = 0;
  float bestValue = isFp16 ? (float)((const __fp16 *)row)[0] : ((const float *)row)[0];
  for (int32_t j = 1; j < n; ++j) {
    float value = isFp16 ? (float)((const __fp16 *)row)[j] : ((const float *)row)[j];
    if (value > bestValue) {
      bestValue = value;
      best = j;
    }
  }
  return best;
}

/* Submits the recorded work and waits for it. An open batch stays open: the next operation starts a new command buffer. */
static int32_t submit_batch_locked(KitMetalContext *ctx) {
  id<MTLCommandBuffer> cmd = ctx->batchCmd;
  int32_t ops = ctx->batchOps;
  ctx->batchCmd = nil;
  ctx->batchOps = 0;
  if (cmd == nil || ops == 0) return KIT_OK;
  [cmd commit];
  [cmd waitUntilCompleted];
  ctx->batchCount += 1;
  if ([cmd status] != MTLCommandBufferStatusCompleted) {
    ctx->lastError = KIT_ERR_EXEC;
    return KIT_ERR_EXEC;
  }
  return KIT_OK;
}

/* Submits the recorded work and ends the batch. */
static int32_t close_batch_locked(KitMetalContext *ctx) {
  ctx->inBatch = 0;
  return submit_batch_locked(ctx);
}

static id<MTLCommandBuffer> active_cmd_locked(KitMetalContext *ctx, int *isBatchedOut) {
  if (ctx->inBatch) {
    if (ctx->batchCmd == nil) ctx->batchCmd = [ctx->queue commandBuffer];
    ctx->batchOps += 1;
    *isBatchedOut = 1;
    return ctx->batchCmd;
  }
  *isBatchedOut = 0;
  return [ctx->queue commandBuffer];
}

/* ABI Version & Device Discovery */

int32_t kit_metal_abi_version(void) { return KIT_METAL_ABI_VERSION; }

int32_t kit_metal_available(void) {
  kit_metal_init_shared();
  return g_shared.ready;
}

uint64_t kit_metal_working_set_bytes(void) {
  kit_metal_init_shared();
  return g_shared.ready ? g_shared.workingSetBytes : 0;
}

int32_t kit_metal_unified_memory(void) {
  kit_metal_init_shared();
  return g_shared.ready ? g_shared.unifiedMemory : 0;
}

int32_t kit_metal_max_threads(void) {
  kit_metal_init_shared();
  return g_shared.ready ? g_shared.maxThreadsPerGroup : 0;
}

int32_t kit_metal_device_name_len(void) {
  kit_metal_init_shared();
  return g_shared.ready ? (int32_t)strlen(g_shared.deviceName) : 0;
}

int32_t kit_metal_device_name_byte(int32_t index) {
  kit_metal_init_shared();
  if (!g_shared.ready || index < 0) return 0;
  size_t len = strlen(g_shared.deviceName);
  if ((size_t)index >= len) return 0;
  return (int32_t)(uint8_t)g_shared.deviceName[index];
}

int32_t kit_metal_vdsp_binary_f64(int32_t op, int32_t count) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (count < 1 || op < 0 || op > 3 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = (size_t)count;
  if (!ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  if (op == 0) {
    vDSP_vaddD(ctx->inAF64, 1, ctx->inBF64, 1, ctx->outF64, 1, n);
  } else if (op == 1) {
    vDSP_vsubD(ctx->inBF64, 1, ctx->inAF64, 1, ctx->outF64, 1, n);
  } else if (op == 2) {
    vDSP_vmulD(ctx->inAF64, 1, ctx->inBF64, 1, ctx->outF64, 1, n);
  } else {
    vDSP_vdivD(ctx->inBF64, 1, ctx->inAF64, 1, ctx->outF64, 1, n);
  }
  ctx->amxOps += 1;
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

int32_t kit_metal_vdsp_softmax_f64(int32_t rows, int32_t cols) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (rows < 1 || cols < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t total = (size_t)rows * (size_t)cols;
  if (!ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, total)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  int nCols = (int)cols;
  for (int32_t r = 0; r < rows; ++r) {
    const double *src = ctx->inAF64 + (size_t)r * (size_t)cols;
    double *dst = ctx->outF64 + (size_t)r * (size_t)cols;
    double maxVal = 0.0;
    vDSP_maxvD(src, 1, &maxVal, (vDSP_Length)cols);
    double negMax = -maxVal;
    vDSP_vsaddD(src, 1, &negMax, dst, 1, (vDSP_Length)cols);
    vvexp(dst, dst, &nCols);
    double sumVal = 0.0;
    vDSP_sveD(dst, 1, &sumVal, (vDSP_Length)cols);
    vDSP_vsdivD(dst, 1, &sumVal, dst, 1, (vDSP_Length)cols);
  }
  ctx->amxOps += 1;
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

/* Execution Context Lifecycle */

int32_t kit_metal_ctx_create(uint64_t budgetBytes) {
  kit_metal_init_shared();
  pthread_mutex_lock(&g_registry_lock);
  int32_t handle = KIT_ERR_ALLOC;
  for (int32_t slot = 1; slot < KIT_MAX_CONTEXTS; ++slot) {
    if (!g_contexts[slot].inUse) {
      init_context_slot(&g_contexts[slot], budgetBytes);
      handle = (int32_t)((g_contexts[slot].generation << 8u) | (uint32_t)slot);
      break;
    }
  }
  pthread_mutex_unlock(&g_registry_lock);
  return handle;
}

/* Frees everything the context owns, then answers how its last submission ended. */
int32_t kit_metal_ctx_destroy(int32_t ctxHandle) {
  if (ctxHandle <= 0) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&g_registry_lock);
  uint32_t u = (uint32_t)ctxHandle;
  uint32_t slot = u & 0xFFu;
  uint32_t gen = u >> 8u;
  if (slot == 0 || slot >= KIT_MAX_CONTEXTS || !g_contexts[slot].inUse || g_contexts[slot].generation != gen) {
    pthread_mutex_unlock(&g_registry_lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  KitMetalContext *ctx = &g_contexts[slot];
  pthread_mutex_lock(&ctx->lock);
  int32_t closeRc = close_batch_locked(ctx);
  for (int32_t i = 0; i < KIT_MAX_RESIDENT_BUFFERS; ++i) {
    ctx->resident[i].inUse = 0;
    ctx->resident[i].buffer = nil;
  }
  for (int32_t i = 0; i < KIT_MAX_MPS_CACHE; ++i) {
    ctx->mpsCache[i].valid = 0;
    ctx->mpsCache[i].gemm = nil;
    ctx->mpsRowCache[i].valid = 0;
    ctx->mpsRowCache[i].gemv = nil;
  }
  ctx->bufA = nil;
  ctx->bufB = nil;
  ctx->bufC = nil;
  ctx->queue = nil;
  free(ctx->inAF64);
  free(ctx->inBF64);
  free(ctx->outF64);
  free(ctx->tmpF32);
  ctx->inAF64 = NULL;
  ctx->inBF64 = NULL;
  ctx->outF64 = NULL;
  ctx->tmpF32 = NULL;
  ctx->capA = ctx->capB = ctx->capC = 0;
  ctx->stagedA = ctx->capInAF64 = ctx->capInBF64 = ctx->capOutF64 = ctx->capTmpF32 = 0;
  ctx->residentBytes = 0;
  ctx->inUse = 0;
  pthread_mutex_unlock(&ctx->lock);
  pthread_mutex_destroy(&ctx->lock);
  pthread_mutex_unlock(&g_registry_lock);
  return closeRc;
}

uint64_t kit_metal_ctx_resident_bytes(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t v = ctx->residentBytes;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

uint64_t kit_metal_ctx_peak_bytes(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t v = ctx->peakResidentBytes;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

uint64_t kit_metal_ctx_gpu_ops(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t v = ctx->gpuOps;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

uint64_t kit_metal_ctx_amx_ops(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t v = ctx->amxOps;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

uint64_t kit_metal_ctx_batch_count(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t v = ctx->batchCount;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

int32_t kit_metal_ctx_last_error(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  int32_t v = ctx->lastError;
  pthread_mutex_unlock(&ctx->lock);
  return v;
}

uint64_t kit_metal_ctx_stage_a(int32_t ctxHandle, int32_t count) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx || count < 1) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t ptr = ensure_f64_buf(&ctx->inAF64, &ctx->capInAF64, (size_t)count) ? (uint64_t)(uintptr_t)ctx->inAF64 : 0;
  ctx->stagedA = ptr ? (size_t)count : 0;
  pthread_mutex_unlock(&ctx->lock);
  return ptr;
}

uint64_t kit_metal_ctx_stage_b(int32_t ctxHandle, int32_t count) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx || count < 1) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t ptr = ensure_f64_buf(&ctx->inBF64, &ctx->capInBF64, (size_t)count) ? (uint64_t)(uintptr_t)ctx->inBF64 : 0;
  pthread_mutex_unlock(&ctx->lock);
  return ptr;
}

uint64_t kit_metal_ctx_output_ptr(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return 0;
  pthread_mutex_lock(&ctx->lock);
  uint64_t ptr = (uint64_t)(uintptr_t)ctx->outF64;
  pthread_mutex_unlock(&ctx->lock);
  return ptr;
}

uint64_t kit_metal_stage_a(int32_t count) { return kit_metal_ctx_stage_a(0, count); }
uint64_t kit_metal_stage_b(int32_t count) { return kit_metal_ctx_stage_b(0, count); }
uint64_t kit_metal_output_ptr(void) { return kit_metal_ctx_output_ptr(0); }

/* Device-Resident Tensor Buffers */

static int32_t alloc_resident_locked(KitMetalContext *ctx, int32_t rows, int32_t cols, int32_t isFp16, int uploadFromStageA) {
  if (!g_shared.ready || ctx->queue == nil) return KIT_ERR_UNAVAILABLE;
  if (rows < 1 || cols < 1) return KIT_ERR_INVALID_ARG;
  if (uploadFromStageA && !ctx->inAF64) return KIT_ERR_INVALID_ARG;

  size_t elemBytes = isFp16 ? sizeof(__fp16) : sizeof(float);
  size_t count = 0;
  if (!checked_mul_size((size_t)rows, (size_t)cols, &count)) return KIT_ERR_OVERFLOW;
  if (uploadFromStageA && ctx->stagedA != count) return KIT_ERR_SHAPE;
  size_t rowBytes = mps_aligned_row_bytes((size_t)cols, elemBytes);
  size_t totalBytes = 0;
  if (!checked_mul_size((size_t)rows, rowBytes, &totalBytes)) return KIT_ERR_OVERFLOW;
  if (ctx->residentBytes + (uint64_t)totalBytes > ctx->residentBudgetBytes) {
    ctx->lastError = KIT_ERR_BUDGET;
    return KIT_ERR_BUDGET;
  }

  int32_t slot = -1;
  for (int32_t i = 0; i < KIT_MAX_RESIDENT_BUFFERS; ++i) {
    if (!ctx->resident[i].inUse) {
      slot = i;
      break;
    }
  }
  if (slot < 0) return KIT_ERR_ALLOC;

  @autoreleasepool {
    id<MTLBuffer> buf = [g_shared.device newBufferWithLength:totalBytes options:MTLResourceStorageModeShared];
    if (buf == nil) return KIT_ERR_ALLOC;
    if (uploadFromStageA) {
      if (isFp16 && !ensure_f32_buf(&ctx->tmpF32, &ctx->capTmpF32, count)) return KIT_ERR_ALLOC;
      write_f64_to_buf(ctx, ctx->inAF64, [buf contents], rows, cols, rowBytes, isFp16);
    } else {
      memset([buf contents], 0, totalBytes);
    }
    KitResidentBuffer *rb = &ctx->resident[slot];
    rb->inUse = 1;
    rb->generation = (rb->generation & 0xFFFFu) + 1u;
    if (rb->generation == 0) rb->generation = 1u;
    rb->isFp16 = isFp16 ? 1 : 0;
    rb->rows = rows;
    rb->cols = cols;
    rb->rowBytes = rowBytes;
    rb->byteSize = totalBytes;
    rb->buffer = buf;
    ctx->residentBytes += (uint64_t)totalBytes;
    if (ctx->residentBytes > ctx->peakResidentBytes) ctx->peakResidentBytes = ctx->residentBytes;
    return (int32_t)((rb->generation << 12u) | (uint32_t)(slot + 1));
  }
}

int32_t kit_metal_buf_upload(int32_t ctxHandle, int32_t rows, int32_t cols, int32_t isFp16) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  int32_t h = alloc_resident_locked(ctx, rows, cols, isFp16, 1);
  pthread_mutex_unlock(&ctx->lock);
  return h;
}

int32_t kit_metal_buf_alloc(int32_t ctxHandle, int32_t rows, int32_t cols, int32_t isFp16) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  int32_t h = alloc_resident_locked(ctx, rows, cols, isFp16, 0);
  pthread_mutex_unlock(&ctx->lock);
  return h;
}

int32_t kit_metal_buf_download(int32_t ctxHandle, int32_t bufHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  int32_t submitRc = submit_batch_locked(ctx);
  if (submitRc != KIT_OK) {
    pthread_mutex_unlock(&ctx->lock);
    return submitRc;
  }
  KitResidentBuffer *rb = lookup_resident(ctx, bufHandle);
  if (!rb) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  size_t count = (size_t)rb->rows * (size_t)rb->cols;
  if (!ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, count)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  read_buf_to_f64([rb->buffer contents], ctx->outF64, rb->rows, rb->cols, rb->rowBytes, rb->isFp16);
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

/* Command buffers retain the buffers they were recorded with, so a release leaves recorded work intact. */
int32_t kit_metal_buf_release(int32_t ctxHandle, int32_t bufHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  KitResidentBuffer *rb = lookup_resident(ctx, bufHandle);
  if (!rb) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  if (ctx->residentBytes >= (uint64_t)rb->byteSize) {
    ctx->residentBytes -= (uint64_t)rb->byteSize;
  } else {
    ctx->residentBytes = 0;
  }
  rb->inUse = 0;
  rb->buffer = nil;
  rb->byteSize = 0;
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

int32_t kit_metal_upload_resident(int32_t rows, int32_t cols, int32_t isFp16) {
  return kit_metal_buf_upload(0, rows, cols, isFp16);
}

void kit_metal_release_resident(int32_t handle) {
  (void)kit_metal_buf_release(0, handle);
}

/* Async Command Batching */

int32_t kit_metal_batch_begin(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  if (ctx->inBatch) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_BATCH_STATE;
  }
  ctx->inBatch = 1;
  ctx->batchOps = 0;
  ctx->batchCmd = [ctx->queue commandBuffer];
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

int32_t kit_metal_batch_commit_wait(int32_t ctxHandle) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!ctx->inBatch) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_BATCH_STATE;
  }
  int32_t rc = close_batch_locked(ctx);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

/* Device-to-Device Batched GPU Operations */

int32_t kit_metal_dev_matmul(int32_t ctxHandle, int32_t hA, int32_t hB, int32_t hOut, int32_t transposeB) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *a = lookup_resident(ctx, hA);
  KitResidentBuffer *b = lookup_resident(ctx, hB);
  KitResidentBuffer *c = lookup_resident(ctx, hOut);
  if (!a || !b || !c) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  if (a->isFp16 != b->isFp16 || a->isFp16 != c->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  int32_t m = a->rows;
  int32_t k = a->cols;
  int32_t n = transposeB ? b->rows : b->cols;
  int32_t bk = transposeB ? b->cols : b->rows;
  if (bk != k || c->rows != m || c->cols != n) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    encode_product_locked(ctx, cmd, a->buffer, a->rowBytes, b, c->buffer, c->rowBytes, m, k, n, transposeB ? 1 : 0);
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_dev_binary(int32_t ctxHandle, int32_t op, int32_t hA, int32_t hB, int32_t hOut) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *a = lookup_resident(ctx, hA);
  KitResidentBuffer *b = lookup_resident(ctx, hB);
  KitResidentBuffer *c = lookup_resident(ctx, hOut);
  if (!a || !b || !c || op < 0 || op > 5) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t count = (size_t)a->rows * (size_t)a->cols;
  if (!same_shape(a, b) || !same_shape(a, c)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  if (a->isFp16 && b->isFp16 && c->isFp16 && op == 0) {
    int32_t rc = KIT_OK;
    @autoreleasepool {
      uint32_t uCount = (uint32_t)(a->byteSize / sizeof(__fp16));
      int isBatched = 0;
      id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
      id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
      [enc setComputePipelineState:g_shared.psoAddF16];
      [enc setBuffer:a->buffer offset:0 atIndex:0];
      [enc setBuffer:b->buffer offset:0 atIndex:1];
      [enc setBuffer:c->buffer offset:0 atIndex:2];
      [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
      NSUInteger tg = g_shared.psoAddF16.maxTotalThreadsPerThreadgroup;
      if (tg > 256) tg = 256;
      [enc dispatchThreads:MTLSizeMake(uCount, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
      [enc endEncoding];
      ctx->gpuOps += 1;
      if (!isBatched) {
        [cmd commit];
        [cmd waitUntilCompleted];
        if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
      }
    }
    pthread_mutex_unlock(&ctx->lock);
    return rc;
  }
  if (a->isFp16 || b->isFp16 || c->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoBinary];
    [enc setBuffer:a->buffer offset:0 atIndex:0];
    [enc setBuffer:b->buffer offset:0 atIndex:1];
    [enc setBuffer:c->buffer offset:0 atIndex:2];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:4];
    NSUInteger tg = g_shared.psoBinary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(count, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_dev_unary(int32_t ctxHandle, int32_t op, int32_t hA, int32_t hOut) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *a = lookup_resident(ctx, hA);
  KitResidentBuffer *c = lookup_resident(ctx, hOut);
  if (!a || !c || op < 0 || op > 8 || a->isFp16 || c->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t count = (size_t)a->rows * (size_t)a->cols;
  if (!same_shape(a, c)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoUnary];
    [enc setBuffer:a->buffer offset:0 atIndex:0];
    [enc setBuffer:c->buffer offset:0 atIndex:1];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_shared.psoUnary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(count, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_dev_swiglu(int32_t ctxHandle, int32_t hGate, int32_t hUp, int32_t hOut) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *g = lookup_resident(ctx, hGate);
  KitResidentBuffer *u = lookup_resident(ctx, hUp);
  KitResidentBuffer *o = lookup_resident(ctx, hOut);
  if (!g || !u || !o) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t count = (size_t)g->rows * (size_t)g->cols;
  if (!same_shape(g, u) || !same_shape(g, o)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  if (g->isFp16 && u->isFp16 && o->isFp16) {
    int32_t rc = KIT_OK;
    @autoreleasepool {
      uint32_t uCount = (uint32_t)(g->byteSize / sizeof(__fp16));
      int isBatched = 0;
      id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
      id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
      [enc setComputePipelineState:g_shared.psoSwigluF16];
      [enc setBuffer:g->buffer offset:0 atIndex:0];
      [enc setBuffer:u->buffer offset:0 atIndex:1];
      [enc setBuffer:o->buffer offset:0 atIndex:2];
      [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
      NSUInteger tg = g_shared.psoSwigluF16.maxTotalThreadsPerThreadgroup;
      if (tg > 256) tg = 256;
      [enc dispatchThreads:MTLSizeMake(uCount, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
      [enc endEncoding];
      ctx->gpuOps += 1;
      if (!isBatched) {
        [cmd commit];
        [cmd waitUntilCompleted];
        if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
      }
    }
    pthread_mutex_unlock(&ctx->lock);
    return rc;
  }
  if (g->isFp16 || u->isFp16 || o->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uCount = (uint32_t)count;
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoSwiglu];
    [enc setBuffer:g->buffer offset:0 atIndex:0];
    [enc setBuffer:u->buffer offset:0 atIndex:1];
    [enc setBuffer:o->buffer offset:0 atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_shared.psoSwiglu.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(count, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_dev_rmsnorm(int32_t ctxHandle, int32_t hX, int32_t hW, int32_t hOut, double eps) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *x = lookup_resident(ctx, hX);
  KitResidentBuffer *w = lookup_resident(ctx, hW);
  KitResidentBuffer *o = lookup_resident(ctx, hOut);
  if (!x || !w || !o) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  if (w->rows != 1 || w->cols != x->cols || !same_shape(x, o)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  if (x->isFp16 && w->isFp16 && o->isFp16) {
    int32_t rc = KIT_OK;
    @autoreleasepool {
      uint32_t uRows = (uint32_t)x->rows;
      uint32_t uCols = (uint32_t)x->cols;
      uint32_t uStride = (uint32_t)(x->rowBytes / sizeof(__fp16));
      float fEps = (float)eps;
      int isBatched = 0;
      id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
      id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
      [enc setComputePipelineState:g_shared.psoRmsNormF16];
      [enc setBuffer:x->buffer offset:0 atIndex:0];
      [enc setBuffer:w->buffer offset:0 atIndex:1];
      [enc setBuffer:o->buffer offset:0 atIndex:2];
      [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
      [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
      [enc setBytes:&uStride length:sizeof(uint32_t) atIndex:5];
      [enc setBytes:&fEps length:sizeof(float) atIndex:6];
      NSUInteger tg = (NSUInteger)x->cols < 256 ? 32 : 256;
      [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)x->rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
      [enc endEncoding];
      ctx->gpuOps += 1;
      if (!isBatched) {
        [cmd commit];
        [cmd waitUntilCompleted];
        if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
      }
    }
    pthread_mutex_unlock(&ctx->lock);
    return rc;
  }
  if (x->isFp16 || w->isFp16 || o->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uRows = (uint32_t)x->rows;
    uint32_t uCols = (uint32_t)x->cols;
    float fEps = (float)eps;
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoRmsNorm];
    [enc setBuffer:x->buffer offset:0 atIndex:0];
    [enc setBuffer:w->buffer offset:0 atIndex:1];
    [enc setBuffer:o->buffer offset:0 atIndex:2];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&fEps length:sizeof(float) atIndex:5];
    NSUInteger tg = (NSUInteger)x->cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)x->rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_dev_softmax(int32_t ctxHandle, int32_t hX, int32_t hOut) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_UNAVAILABLE;
  }
  KitResidentBuffer *x = lookup_resident(ctx, hX);
  KitResidentBuffer *o = lookup_resident(ctx, hOut);
  if (!x || !o || x->isFp16 || o->isFp16) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  if (!same_shape(x, o)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uRows = (uint32_t)x->rows;
    uint32_t uCols = (uint32_t)x->cols;
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoSoftmax];
    [enc setBuffer:x->buffer offset:0 atIndex:0];
    [enc setBuffer:o->buffer offset:0 atIndex:1];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = (NSUInteger)x->cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)x->rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    ctx->gpuOps += 1;
    if (!isBatched) {
      [cmd commit];
      [cmd waitUntilCompleted];
      if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
    }
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

/* Staged Resident & Direct Operations (Default Context) */

int32_t kit_metal_matmul_resident(int32_t handleB, int32_t m, int32_t k, int32_t n) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || m < 1 || k < 1 || n < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  KitResidentBuffer *rb = lookup_resident(ctx, handleB);
  if (!rb) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  if (rb->rows != k || rb->cols != n) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  size_t elemBytes = rb->isFp16 ? sizeof(__fp16) : sizeof(float);
  size_t rowBytesA = mps_aligned_row_bytes((size_t)k, elemBytes);
  size_t rowBytesC = mps_aligned_row_bytes((size_t)n, elemBytes);
  size_t bytesA = 0, bytesC = 0, countA = 0, countC = 0;
  if (!checked_mul_size((size_t)m, rowBytesA, &bytesA) ||
      !checked_mul_size((size_t)m, rowBytesC, &bytesC) ||
      !checked_mul_size((size_t)m, (size_t)k, &countA) ||
      !checked_mul_size((size_t)m, (size_t)n, &countC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytesA) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytesC) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, countC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  if (rb->isFp16 && !ensure_f32_buf(&ctx->tmpF32, &ctx->capTmpF32, countA)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  write_f64_to_buf(ctx, ctx->inAF64, [ctx->bufA contents], m, k, rowBytesA, rb->isFp16);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    encode_product_locked(ctx, cmd, ctx->bufA, rowBytesA, rb, ctx->bufC, rowBytesC, m, k, n, 0);
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) {
    read_buf_to_f64([ctx->bufC contents], ctx->outF64, m, n, rowBytesC, rb->isFp16);
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_matmul_resident_argmax(int32_t handleB, int32_t m, int32_t k, int32_t n) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || m < 1 || k < 1 || n < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  KitResidentBuffer *rb = lookup_resident(ctx, handleB);
  if (!rb) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_HANDLE;
  }
  if (rb->rows != k || rb->cols != n) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  size_t elemBytes = rb->isFp16 ? sizeof(__fp16) : sizeof(float);
  size_t rowBytesA = mps_aligned_row_bytes((size_t)k, elemBytes);
  size_t rowBytesC = mps_aligned_row_bytes((size_t)n, elemBytes);
  size_t bytesA = 0, bytesC = 0, countA = 0;
  if (!checked_mul_size((size_t)m, rowBytesA, &bytesA) ||
      !checked_mul_size((size_t)m, rowBytesC, &bytesC) ||
      !checked_mul_size((size_t)m, (size_t)k, &countA)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytesA) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytesC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  if (rb->isFp16 && !ensure_f32_buf(&ctx->tmpF32, &ctx->capTmpF32, countA)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  write_f64_to_buf(ctx, ctx->inAF64, [ctx->bufA contents], m, k, rowBytesA, rb->isFp16);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    encode_product_locked(ctx, cmd, ctx->bufA, rowBytesA, rb, ctx->bufC, rowBytesC, m, k, n, 0);
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc != KIT_OK) {
    pthread_mutex_unlock(&ctx->lock);
    return rc;
  }

  const uint8_t *lastRowBytes = (const uint8_t *)[ctx->bufC contents] + (size_t)(m - 1) * rowBytesC;
  int32_t bestIdx = argmax_of(lastRowBytes, n, rb->isFp16);
  pthread_mutex_unlock(&ctx->lock);
  return bestIdx;
}

int32_t kit_metal_cblas_dgemm_t_f64(int32_t batches, int32_t m, int32_t k, int32_t n, int32_t transposeB) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (batches < 1 || m < 1 || k < 1 || n < 1 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t strideA = 0, strideB = 0, strideC = 0, countC = 0;
  if (!checked_mul_size((size_t)m, (size_t)k, &strideA) ||
      !checked_mul_size((size_t)k, (size_t)n, &strideB) ||
      !checked_mul_size((size_t)m, (size_t)n, &strideC) ||
      !checked_mul_size((size_t)batches, strideC, &countC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, countC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  enum CBLAS_TRANSPOSE transB = transposeB ? CblasTrans : CblasNoTrans;
  int ldb = transposeB ? k : n;
  for (int32_t b = 0; b < batches; ++b) {
    cblas_dgemm(
        CblasRowMajor,
        CblasNoTrans,
        transB,
        m,
        n,
        k,
        1.0,
        ctx->inAF64 + (size_t)b * strideA,
        k,
        ctx->inBF64 + (size_t)b * strideB,
        ldb,
        0.0,
        ctx->outF64 + (size_t)b * strideC,
        n);
  }
  ctx->amxOps += 1;
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

int32_t kit_metal_cblas_dgemm_f64(int32_t batches, int32_t m, int32_t k, int32_t n) {
  return kit_metal_cblas_dgemm_t_f64(batches, m, k, n, 0);
}

int32_t kit_metal_matmul_t_f64(int32_t batches, int32_t m, int32_t k, int32_t n, int32_t transposeB) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || batches < 1 || m < 1 || k < 1 || n < 1 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t countA = 0, countB = 0, countC = 0, bytesA = 0, bytesB = 0, bytesC = 0;
  if (!checked_mul3_size((size_t)batches, (size_t)m, (size_t)k, &countA) ||
      !checked_mul3_size((size_t)batches, (size_t)k, (size_t)n, &countB) ||
      !checked_mul3_size((size_t)batches, (size_t)m, (size_t)n, &countC) ||
      !checked_mul_size(countA, sizeof(float), &bytesA) ||
      !checked_mul_size(countB, sizeof(float), &bytesB) ||
      !checked_mul_size(countC, sizeof(float), &bytesC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytesA) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, bytesB) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytesC) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, countC)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, countA);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, countB);

  NSUInteger bRows = transposeB ? (NSUInteger)n : (NSUInteger)k;
  NSUInteger bCols = transposeB ? (NSUInteger)k : (NSUInteger)n;
  int32_t rc = KIT_OK;
  @autoreleasepool {
    MPSMatrixDescriptor *descA = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m columns:(NSUInteger)k matrices:(NSUInteger)batches rowBytes:(NSUInteger)k * sizeof(float) matrixBytes:(NSUInteger)m * (NSUInteger)k * sizeof(float) dataType:MPSDataTypeFloat32];
    MPSMatrixDescriptor *descB = [MPSMatrixDescriptor matrixDescriptorWithRows:bRows columns:bCols matrices:(NSUInteger)batches rowBytes:bCols * sizeof(float) matrixBytes:bRows * bCols * sizeof(float) dataType:MPSDataTypeFloat32];
    MPSMatrixDescriptor *descC = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m columns:(NSUInteger)n matrices:(NSUInteger)batches rowBytes:(NSUInteger)n * sizeof(float) matrixBytes:(NSUInteger)m * (NSUInteger)n * sizeof(float) dataType:MPSDataTypeFloat32];
    MPSMatrix *matA = [[MPSMatrix alloc] initWithBuffer:ctx->bufA descriptor:descA];
    MPSMatrix *matB = [[MPSMatrix alloc] initWithBuffer:ctx->bufB descriptor:descB];
    MPSMatrix *matC = [[MPSMatrix alloc] initWithBuffer:ctx->bufC descriptor:descC];
    MPSMatrixMultiplication *gemm = cached_mps_gemm(ctx, batches, m, k, n, transposeB ? 1 : 0);
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    [gemm encodeToCommandBuffer:cmd leftMatrix:matA rightMatrix:matB resultMatrix:matC];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) {
    vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, countC);
  }
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_matmul_f64(int32_t batches, int32_t m, int32_t k, int32_t n) {
  return kit_metal_matmul_t_f64(batches, m, k, n, 0);
}

int32_t kit_metal_ewise_binary_f64(int32_t op, int32_t count) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || count < 1 || op < 0 || op > 5 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = (size_t)count;
  size_t bytes = 0;
  if (!checked_mul_size(n, sizeof(float), &bytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoBinary];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufB offset:0 atIndex:1];
    [enc setBuffer:ctx->bufC offset:0 atIndex:2];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:4];
    NSUInteger tg = g_shared.psoBinary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_ewise_unary_f64(int32_t op, int32_t count) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || count < 1 || op < 0 || op > 8 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = (size_t)count;
  size_t bytes = 0;
  if (!checked_mul_size(n, sizeof(float), &bytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoUnary];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufC offset:0 atIndex:1];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_shared.psoUnary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_swiglu_f64(int32_t count) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || count < 1 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = (size_t)count;
  size_t bytes = 0;
  if (!checked_mul_size(n, sizeof(float), &bytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoSwiglu];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufB offset:0 atIndex:1];
    [enc setBuffer:ctx->bufC offset:0 atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_shared.psoSwiglu.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_softmax_rows_f64(int32_t rows, int32_t cols) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || rows < 1 || cols < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = 0, bytes = 0;
  if (!checked_mul_size((size_t)rows, (size_t)cols, &n) || !checked_mul_size(n, sizeof(float), &bytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoSoftmax];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufC offset:0 atIndex:1];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = (NSUInteger)cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_rmsnorm_rows_f64(int32_t rows, int32_t cols, double eps) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || rows < 1 || cols < 1 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = 0, bytes = 0, wBytes = 0;
  if (!checked_mul_size((size_t)rows, (size_t)cols, &n) ||
      !checked_mul_size(n, sizeof(float), &bytes) ||
      !checked_mul_size((size_t)cols, sizeof(float), &wBytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, wBytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, (size_t)cols);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    float fEps = (float)eps;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoRmsNorm];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufB offset:0 atIndex:1];
    [enc setBuffer:ctx->bufC offset:0 atIndex:2];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&fEps length:sizeof(float) atIndex:5];
    NSUInteger tg = (NSUInteger)cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_layernorm_rows_f64(int32_t rows, int32_t cols, double eps) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || rows < 1 || cols < 1 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = 0, bytes = 0, wbCount = 0, wbBytes = 0;
  if (!checked_mul_size((size_t)rows, (size_t)cols, &n) ||
      !checked_mul_size(n, sizeof(float), &bytes) ||
      !checked_mul_size((size_t)cols, 2u, &wbCount) ||
      !checked_mul_size(wbCount, sizeof(float), &wbBytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, wbBytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, wbCount);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    float fEps = (float)eps;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoLayerNorm];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufB offset:0 atIndex:1];
    [enc setBuffer:ctx->bufC offset:0 atIndex:2];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&fEps length:sizeof(float) atIndex:5];
    NSUInteger tg = (NSUInteger)cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}



int32_t kit_metal_reduce_rows_f64(int32_t op, int32_t rows, int32_t cols) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || op < 0 || op > 4 || rows < 1 || cols < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = 0, bytes = 0, outBytes = 0;
  if (!checked_mul_size((size_t)rows, (size_t)cols, &n) ||
      !checked_mul_size(n, sizeof(float), &bytes) ||
      !checked_mul_size((size_t)rows, sizeof(float), &outBytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, outBytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, (size_t)rows)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoReduceRows];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufC offset:0 atIndex:1];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
    NSUInteger tg = (NSUInteger)cols < 256 ? 32 : 256;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, (size_t)rows);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_rope_f64(int32_t seqLen, int32_t heads, int32_t headDim, int32_t posOffset, double theta) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || seqLen < 1 || heads < 1 || headDim < 2 || (headDim % 2) != 0 || posOffset < 0 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t n = 0, bytes = 0;
  if (!checked_mul3_size((size_t)seqLen, (size_t)heads, (size_t)headDim, &n) ||
      !checked_mul_size(n, sizeof(float), &bytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, n)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, n);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uSeq = (uint32_t)seqLen;
    uint32_t uHeads = (uint32_t)heads;
    uint32_t uDim = (uint32_t)headDim;
    uint32_t uOff = (uint32_t)posOffset;
    float fTheta = (float)theta;
    size_t pairs = n / 2;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoRope];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufC offset:0 atIndex:1];
    [enc setBytes:&uSeq length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uHeads length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uDim length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&uOff length:sizeof(uint32_t) atIndex:5];
    [enc setBytes:&fTheta length:sizeof(float) atIndex:6];
    NSUInteger tg = g_shared.psoRope.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(pairs, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, n);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

int32_t kit_metal_sdpa_causal_f64(
    int32_t qLen,
    int32_t kvLen,
    int32_t numHeads,
    int32_t numKvHeads,
    int32_t headDim,
    int32_t pastLen,
    int32_t causal) {
  KitMetalContext *ctx = acquire_context(0);
  if (!ctx) return KIT_ERR_UNAVAILABLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || qLen < 1 || kvLen < 1 || numHeads < 1 || numKvHeads < 1 ||
      (numHeads % numKvHeads) != 0 || headDim < 1 || pastLen < 0 || !ctx->inAF64 || !ctx->inBF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  size_t qCount = 0, kvSingle = 0, kvCount = 0, qBytes = 0, kvBytes = 0;
  if (!checked_mul3_size((size_t)qLen, (size_t)numHeads, (size_t)headDim, &qCount) ||
      !checked_mul3_size((size_t)kvLen, (size_t)numKvHeads, (size_t)headDim, &kvSingle) ||
      !checked_mul_size(kvSingle, 2u, &kvCount) ||
      !checked_mul_size(qCount, sizeof(float), &qBytes) ||
      !checked_mul_size(kvCount, sizeof(float), &kvBytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, qBytes) ||
      !ensure_buffer(&ctx->bufB, &ctx->capB, kvBytes) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, qBytes) ||
      !ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, qCount)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  vDSP_vdpsp(ctx->inAF64, 1, (float *)[ctx->bufA contents], 1, qCount);
  vDSP_vdpsp(ctx->inBF64, 1, (float *)[ctx->bufB contents], 1, kvCount);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    uint32_t uQLen = (uint32_t)qLen;
    uint32_t uKvLen = (uint32_t)kvLen;
    uint32_t uHeads = (uint32_t)numHeads;
    uint32_t uKvHeads = (uint32_t)numKvHeads;
    uint32_t uDim = (uint32_t)headDim;
    uint32_t uPast = (uint32_t)pastLen;
    uint32_t uCausal = causal ? 1u : 0u;
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_shared.psoSdpa];
    [enc setBuffer:ctx->bufA offset:0 atIndex:0];
    [enc setBuffer:ctx->bufB offset:0 atIndex:1];
    [enc setBuffer:ctx->bufC offset:0 atIndex:2];
    [enc setBytes:&uQLen length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uKvLen length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&uHeads length:sizeof(uint32_t) atIndex:5];
    [enc setBytes:&uKvHeads length:sizeof(uint32_t) atIndex:6];
    [enc setBytes:&uDim length:sizeof(uint32_t) atIndex:7];
    [enc setBytes:&uPast length:sizeof(uint32_t) atIndex:8];
    [enc setBytes:&uCausal length:sizeof(uint32_t) atIndex:9];
    NSUInteger tg = g_shared.psoSdpa.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(qCount, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc == KIT_OK) vDSP_vspdp((const float *)[ctx->bufC contents], 1, ctx->outF64, 1, qCount);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

/* Streams a raw BF16 tensor directly from a binary checkpoint file (path bytes staged in inAF64) into a resident GPU MTLBuffer. */
int32_t kit_metal_buf_load_bf16(int32_t ctxHandle, int32_t pathLen, uint64_t byteOffset, int32_t rows, int32_t cols, int32_t isFp16) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || pathLen < 1 || pathLen >= 1024 || rows < 1 || cols < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  char path[1024];
  memcpy(path, (const char *)ctx->inAF64, (size_t)pathLen);
  path[pathLen] = '\0';

  size_t count = 0, rawBytes = 0, totalBytes = 0;
  size_t elemBytes = isFp16 ? sizeof(__fp16) : sizeof(float);
  size_t rowBytes = mps_aligned_row_bytes((size_t)cols, elemBytes);
  if (!checked_mul_size((size_t)rows, (size_t)cols, &count) ||
      !checked_mul_size(count, 2u, &rawBytes) ||
      !checked_mul_size((size_t)rows, rowBytes, &totalBytes)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_OVERFLOW;
  }
  if (ctx->residentBytes + (uint64_t)totalBytes > ctx->residentBudgetBytes) {
    ctx->lastError = KIT_ERR_BUDGET;
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_BUDGET;
  }
  int32_t slot = -1;
  for (int32_t i = 0; i < KIT_MAX_RESIDENT_BUFFERS; ++i) {
    if (!ctx->resident[i].inUse) {
      slot = i;
      break;
    }
  }
  if (slot < 0) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }

  FILE *fp = fopen(path, "rb");
  if (!fp) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  if (fseeko(fp, (off_t)byteOffset, SEEK_SET) != 0) {
    fclose(fp);
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  uint16_t *bf16 = (uint16_t *)malloc(rawBytes);
  if (!bf16) {
    fclose(fp);
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  size_t got = fread(bf16, 1, rawBytes, fp);
  fclose(fp);
  if (got != rawBytes) {
    free(bf16);
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }

  int32_t handle = KIT_ERR_ALLOC;
  @autoreleasepool {
    id<MTLBuffer> buf = [g_shared.device newBufferWithLength:totalBytes options:MTLResourceStorageModeShared];
    if (buf != nil) {
      uint8_t *base = (uint8_t *)[buf contents];
      for (int32_t r = 0; r < rows; ++r) {
        const uint16_t *srcRow = bf16 + (size_t)r * (size_t)cols;
        if (isFp16) {
          __fp16 *dstRow = (__fp16 *)(base + (size_t)r * rowBytes);
          for (int32_t c = 0; c < cols; ++c) {
            uint32_t bits = ((uint32_t)srcRow[c]) << 16u;
            float f = 0.0f;
            memcpy(&f, &bits, sizeof(float));
            dstRow[c] = (__fp16)f;
          }
        } else {
          float *dstRow = (float *)(base + (size_t)r * rowBytes);
          for (int32_t c = 0; c < cols; ++c) {
            uint32_t bits = ((uint32_t)srcRow[c]) << 16u;
            float f = 0.0f;
            memcpy(&f, &bits, sizeof(float));
            dstRow[c] = f;
          }
        }
      }
      KitResidentBuffer *rb = &ctx->resident[slot];
      rb->inUse = 1;
      rb->generation = (rb->generation & 0xFFFFu) + 1u;
      if (rb->generation == 0) rb->generation = 1u;
      rb->isFp16 = isFp16 ? 1 : 0;
      rb->rows = rows;
      rb->cols = cols;
      rb->rowBytes = rowBytes;
      rb->byteSize = totalBytes;
      rb->buffer = buf;
      ctx->residentBytes += (uint64_t)totalBytes;
      if (ctx->residentBytes > ctx->peakResidentBytes) ctx->peakResidentBytes = ctx->residentBytes;
      handle = (int32_t)((rb->generation << 12u) | (uint32_t)(slot + 1));
    }
  }
  free(bf16);
  pthread_mutex_unlock(&ctx->lock);
  return handle;
}

/* Copies one row of a resident GPU embedding table into ctx->outF64 without copying the full table. */
int32_t kit_metal_buf_gather_row(int32_t ctxHandle, int32_t bufHandle, int32_t rowIdx) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  int32_t submitRc = submit_batch_locked(ctx);
  if (submitRc != KIT_OK) {
    pthread_mutex_unlock(&ctx->lock);
    return submitRc;
  }
  KitResidentBuffer *rb = lookup_resident(ctx, bufHandle);
  if (!rb || rowIdx < 0 || rowIdx >= rb->rows) {
    pthread_mutex_unlock(&ctx->lock);
    return rb ? KIT_ERR_INVALID_ARG : KIT_ERR_INVALID_HANDLE;
  }
  if (!ensure_f64_buf(&ctx->outF64, &ctx->capOutF64, (size_t)rb->cols)) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  const uint8_t *rowPtr = (const uint8_t *)[rb->buffer contents] + (size_t)rowIdx * rb->rowBytes;
  if (rb->isFp16) {
    const __fp16 *p = (const __fp16 *)rowPtr;
    for (int32_t c = 0; c < rb->cols; ++c) ctx->outF64[c] = (double)p[c];
  } else {
    vDSP_vspdp((const float *)rowPtr, 1, ctx->outF64, 1, (size_t)rb->cols);
  }
  pthread_mutex_unlock(&ctx->lock);
  return KIT_OK;
}

/* Multiplies staged A [m, k] by resident B^T [n, k] on GPU and returns the last-row argmax column index. */
int32_t kit_metal_ctx_matmul_t_argmax(int32_t ctxHandle, int32_t handleB, int32_t m, int32_t k, int32_t n) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) return KIT_ERR_INVALID_HANDLE;
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil || m < 1 || k < 1 || n < 1 || !ctx->inAF64) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_INVALID_ARG;
  }
  int32_t submitRc = submit_batch_locked(ctx);
  if (submitRc != KIT_OK) {
    pthread_mutex_unlock(&ctx->lock);
    return submitRc;
  }
  KitResidentBuffer *rb = lookup_resident(ctx, handleB);
  if (!rb || rb->rows != n || rb->cols != k || ctx->stagedA != (size_t)m * (size_t)k) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_SHAPE;
  }
  size_t elemBytes = rb->isFp16 ? sizeof(__fp16) : sizeof(float);
  size_t rowBytesA = mps_aligned_row_bytes((size_t)k, elemBytes);
  size_t rowBytesC = mps_aligned_row_bytes((size_t)n, elemBytes);
  size_t bytesA = (size_t)m * rowBytesA;
  size_t bytesC = (size_t)m * rowBytesC;
  size_t countA = (size_t)m * (size_t)k;
  if (!ensure_buffer(&ctx->bufA, &ctx->capA, bytesA) ||
      !ensure_buffer(&ctx->bufC, &ctx->capC, bytesC) ||
      (rb->isFp16 && !ensure_f32_buf(&ctx->tmpF32, &ctx->capTmpF32, countA))) {
    pthread_mutex_unlock(&ctx->lock);
    return KIT_ERR_ALLOC;
  }
  write_f64_to_buf(ctx, ctx->inAF64, [ctx->bufA contents], m, k, rowBytesA, rb->isFp16);
  int32_t rc = KIT_OK;
  @autoreleasepool {
    id<MTLCommandBuffer> cmd = [ctx->queue commandBuffer];
    encode_product_locked(ctx, cmd, ctx->bufA, rowBytesA, rb, ctx->bufC, rowBytesC, m, k, n, 1);
    [cmd commit];
    [cmd waitUntilCompleted];
    ctx->gpuOps += 1;
    if ([cmd status] != MTLCommandBufferStatusCompleted) rc = KIT_ERR_EXEC;
  }
  if (rc != KIT_OK) {
    pthread_mutex_unlock(&ctx->lock);
    return rc;
  }
  const uint8_t *lastRowBytes = (const uint8_t *)[ctx->bufC contents] + (size_t)(m - 1) * rowBytesC;
  int32_t bestIdx = argmax_of(lastRowBytes, n, rb->isFp16);
  pthread_mutex_unlock(&ctx->lock);
  return bestIdx;
}

/* Decoding steps over half-precision resident buffers. Each joins an open batch, or runs alone without one. */

/* The constants a step's kernel reads: whole numbers after its buffers, then reals when it has any. */
typedef struct {
  const uint32_t *dims;
  size_t dimCount;
  const float *reals;
  size_t realCount;
} KitStepConstants;

static int32_t finish_step_locked(KitMetalContext *ctx, id<MTLCommandBuffer> cmd, int isBatched) {
  ctx->gpuOps += 1;
  if (isBatched) return KIT_OK;
  [cmd commit];
  [cmd waitUntilCompleted];
  return [cmd status] == MTLCommandBufferStatusCompleted ? KIT_OK : KIT_ERR_EXEC;
}

/* `byGroups` reads `grid` as threadgroups, otherwise as threads. */
static int32_t run_step_locked(
    KitMetalContext *ctx,
    id<MTLComputePipelineState> pso,
    KitResidentBuffer *const *buffers,
    NSUInteger bufferCount,
    KitStepConstants constants,
    MTLSize grid,
    MTLSize group,
    int byGroups) {
  @autoreleasepool {
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:pso];
    for (NSUInteger i = 0; i < bufferCount; ++i) [enc setBuffer:buffers[i]->buffer offset:0 atIndex:i];
    [enc setBytes:constants.dims length:constants.dimCount * sizeof(uint32_t) atIndex:bufferCount];
    if (constants.realCount > 0) [enc setBytes:constants.reals length:constants.realCount * sizeof(float) atIndex:bufferCount + 1];
    if (byGroups) {
      [enc dispatchThreadgroups:grid threadsPerThreadgroup:group];
    } else {
      [enc dispatchThreads:grid threadsPerThreadgroup:group];
    }
    [enc endEncoding];
    return finish_step_locked(ctx, cmd, isBatched);
  }
}

/* The context with its lock held, or NULL with the reason in `rc`. */
static KitMetalContext *begin_step(int32_t ctxHandle, int32_t *rc) {
  KitMetalContext *ctx = acquire_context(ctxHandle);
  if (!ctx) {
    *rc = KIT_ERR_INVALID_HANDLE;
    return NULL;
  }
  pthread_mutex_lock(&ctx->lock);
  if (!g_shared.ready || ctx->queue == nil) {
    pthread_mutex_unlock(&ctx->lock);
    *rc = KIT_ERR_UNAVAILABLE;
    return NULL;
  }
  return ctx;
}

static int32_t copy_rows_locked(KitMetalContext *ctx, int32_t hSrc, int32_t srcRow, int32_t hDst, int32_t dstRow, int32_t count) {
  KitResidentBuffer *src = lookup_resident(ctx, hSrc);
  KitResidentBuffer *dst = lookup_resident(ctx, hDst);
  if (!src || !dst) return KIT_ERR_INVALID_HANDLE;
  if (src->cols != dst->cols) return KIT_ERR_SHAPE;
  if (src->isFp16 != dst->isFp16 || src == dst || count < 1 || srcRow < 0 || dstRow < 0) return KIT_ERR_INVALID_ARG;
  if (srcRow > src->rows - count || dstRow > dst->rows - count) return KIT_ERR_INVALID_ARG;
  @autoreleasepool {
    int isBatched = 0;
    id<MTLCommandBuffer> cmd = active_cmd_locked(ctx, &isBatched);
    id<MTLBlitCommandEncoder> enc = [cmd blitCommandEncoder];
    [enc copyFromBuffer:src->buffer
           sourceOffset:(NSUInteger)srcRow * src->rowBytes
               toBuffer:dst->buffer
      destinationOffset:(NSUInteger)dstRow * dst->rowBytes
                   size:(NSUInteger)count * src->rowBytes];
    [enc endEncoding];
    return finish_step_locked(ctx, cmd, isBatched);
  }
}

int32_t kit_metal_dev_copy_rows(int32_t ctxHandle, int32_t hSrc, int32_t srcRow, int32_t hDst, int32_t dstRow, int32_t count) {
  int32_t rc = KIT_OK;
  KitMetalContext *ctx = begin_step(ctxHandle, &rc);
  if (!ctx) return rc;
  rc = copy_rows_locked(ctx, hSrc, srcRow, hDst, dstRow, count);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

static int32_t add_bias_locked(KitMetalContext *ctx, int32_t hX, int32_t hBias, int32_t hOut) {
  KitResidentBuffer *x = lookup_resident(ctx, hX);
  KitResidentBuffer *bias = lookup_resident(ctx, hBias);
  KitResidentBuffer *out = lookup_resident(ctx, hOut);
  if (!x || !bias || !out) return KIT_ERR_INVALID_HANDLE;
  if (bias->rows != 1 || bias->cols != x->cols || !same_shape(x, out)) return KIT_ERR_SHAPE;
  if (!x->isFp16 || !bias->isFp16 || !out->isFp16) return KIT_ERR_INVALID_ARG;
  KitResidentBuffer *buffers[] = {x, bias, out};
  uint32_t dims[] = {(uint32_t)x->cols, (uint32_t)(x->rowBytes / sizeof(__fp16))};
  return run_step_locked(ctx, g_shared.psoAddBiasF16, buffers, 3, (KitStepConstants){dims, 2, NULL, 0}, MTLSizeMake((NSUInteger)x->cols, (NSUInteger)x->rows, 1), MTLSizeMake(32, 1, 1), 0);
}

int32_t kit_metal_dev_add_bias(int32_t ctxHandle, int32_t hX, int32_t hBias, int32_t hOut) {
  int32_t rc = KIT_OK;
  KitMetalContext *ctx = begin_step(ctxHandle, &rc);
  if (!ctx) return rc;
  rc = add_bias_locked(ctx, hX, hBias, hOut);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

static int32_t rope_locked(KitMetalContext *ctx, int32_t hX, int32_t hOut, int32_t heads, int32_t startPos, double theta) {
  KitResidentBuffer *x = lookup_resident(ctx, hX);
  KitResidentBuffer *out = lookup_resident(ctx, hOut);
  if (!x || !out) return KIT_ERR_INVALID_HANDLE;
  if (!same_shape(x, out)) return KIT_ERR_SHAPE;
  if (!x->isFp16 || !out->isFp16 || x == out || startPos < 0 || !(theta > 0.0)) return KIT_ERR_INVALID_ARG;
  if (heads < 1 || x->cols % heads != 0 || (x->cols / heads) % 2 != 0) return KIT_ERR_INVALID_ARG;
  uint32_t headDim = (uint32_t)(x->cols / heads);
  KitResidentBuffer *buffers[] = {x, out};
  uint32_t dims[] = {headDim, (uint32_t)(x->rowBytes / sizeof(__fp16)), (uint32_t)startPos};
  float reals[] = {(float)theta};
  return run_step_locked(ctx, g_shared.psoRopeF16, buffers, 2, (KitStepConstants){dims, 3, reals, 1}, MTLSizeMake(headDim / 2u, (NSUInteger)heads, (NSUInteger)x->rows), MTLSizeMake(32, 1, 1), 0);
}

int32_t kit_metal_dev_rope(int32_t ctxHandle, int32_t hX, int32_t hOut, int32_t heads, int32_t startPos, double theta) {
  int32_t rc = KIT_OK;
  KitMetalContext *ctx = begin_step(ctxHandle, &rc);
  if (!ctx) return rc;
  rc = rope_locked(ctx, hX, hOut, heads, startPos, theta);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

/* Keys one SIMD group takes before another joins, and the limits the attention kernel's arrays are sized for. */
#define KIT_KEYS_PER_PART 16
#define KIT_MAX_PARTS 8
#define KIT_MAX_HEAD_DIM 256

static int32_t attend_locked(KitMetalContext *ctx, int32_t hQ, int32_t hK, int32_t hV, int32_t hOut, int32_t heads, int32_t kvHeads, int32_t kvLen, int32_t pastLen) {
  KitResidentBuffer *q = lookup_resident(ctx, hQ);
  KitResidentBuffer *k = lookup_resident(ctx, hK);
  KitResidentBuffer *v = lookup_resident(ctx, hV);
  KitResidentBuffer *out = lookup_resident(ctx, hOut);
  if (!q || !k || !v || !out) return KIT_ERR_INVALID_HANDLE;
  if (!q->isFp16 || !k->isFp16 || !v->isFp16 || !out->isFp16) return KIT_ERR_INVALID_ARG;
  if (out == k || out == v) return KIT_ERR_INVALID_ARG;
  if (heads < 1 || kvHeads < 1 || heads % kvHeads != 0 || q->cols % heads != 0) return KIT_ERR_INVALID_ARG;
  int32_t headDim = q->cols / heads;
  if (headDim > KIT_MAX_HEAD_DIM || pastLen < 0 || kvLen < 1 || kvLen > k->rows) return KIT_ERR_INVALID_ARG;
  if (!same_shape(q, out) || !same_shape(k, v) || k->cols != kvHeads * headDim) return KIT_ERR_SHAPE;
  NSUInteger width = g_shared.psoAttendF16.threadExecutionWidth;
  NSUInteger parts = ((NSUInteger)kvLen + KIT_KEYS_PER_PART - 1) / KIT_KEYS_PER_PART;
  NSUInteger most = g_shared.psoAttendF16.maxTotalThreadsPerThreadgroup / width;
  if (parts > KIT_MAX_PARTS) parts = KIT_MAX_PARTS;
  if (parts > most) parts = most;
  KitResidentBuffer *buffers[] = {q, k, v, out};
  uint32_t dims[] = {
      (uint32_t)headDim,
      (uint32_t)(q->rowBytes / sizeof(__fp16)),
      (uint32_t)(k->rowBytes / sizeof(__fp16)),
      (uint32_t)kvLen,
      (uint32_t)pastLen,
      (uint32_t)(heads / kvHeads)};
  return run_step_locked(ctx, g_shared.psoAttendF16, buffers, 4, (KitStepConstants){dims, 6, NULL, 0}, MTLSizeMake((NSUInteger)heads, (NSUInteger)q->rows, 1), MTLSizeMake(width * parts, 1, 1), 1);
}

int32_t kit_metal_dev_attend(int32_t ctxHandle, int32_t hQ, int32_t hK, int32_t hV, int32_t hOut, int32_t heads, int32_t kvHeads, int32_t kvLen, int32_t pastLen) {
  int32_t rc = KIT_OK;
  KitMetalContext *ctx = begin_step(ctxHandle, &rc);
  if (!ctx) return rc;
  rc = attend_locked(ctx, hQ, hK, hV, hOut, heads, kvHeads, kvLen, pastLen);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}

static int32_t argmax_row_locked(KitMetalContext *ctx, int32_t hBuf, int32_t row) {
  int32_t rc = submit_batch_locked(ctx);
  if (rc != KIT_OK) return rc;
  KitResidentBuffer *rb = lookup_resident(ctx, hBuf);
  if (!rb) return KIT_ERR_INVALID_HANDLE;
  if (row < 0 || row >= rb->rows) return KIT_ERR_INVALID_ARG;
  const uint8_t *start = (const uint8_t *)[rb->buffer contents] + (size_t)row * rb->rowBytes;
  return argmax_of(start, rb->cols, rb->isFp16);
}

/* Submits the recorded work, then answers the first largest column of one row. */
int32_t kit_metal_buf_argmax_row(int32_t ctxHandle, int32_t hBuf, int32_t row) {
  int32_t rc = KIT_OK;
  KitMetalContext *ctx = begin_step(ctxHandle, &rc);
  if (!ctx) return rc;
  rc = argmax_row_locked(ctx, hBuf, row);
  pthread_mutex_unlock(&ctx->lock);
  return rc;
}
