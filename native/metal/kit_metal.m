/**
 * kit_metal.m — Production Apple Silicon Metal, MPS, and Accelerate AMX backend for @pudu-lang-puda/core.
 *
 * Exposes a C ABI consumed by Pudu `foreign` bindings:
 *   - Real Metal device discovery (`MTLCreateSystemDefaultDevice`)
 *   - Persistent unified-memory (`MTLResourceStorageModeShared`) scratch & resident weight handles (FP32 / FP16)
 *   - Hardware-vectorized `vDSP_vdpsp` / `vDSP_vspdp` and `cblas_dgemm` (Apple Silicon AMX FP64)
 *   - Cached `MPSMatrixMultiplication` (FP32 and FP16) for 2D/batched and resident-weight GEMM
 *   - SIMD-group parallel (`simd_max`, `simd_sum`) MSL compute shaders for elementwise binary/unary,
 *     stabilized softmax, fused RMSNorm, fused SwiGLU, and RoPE
 */

#define ACCELERATE_NEW_LAPACK
#import <Accelerate/Accelerate.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#define KIT_MAX_RESIDENT_BUFFERS 256
#define KIT_MAX_MPS_CACHE 32

static NSString *const kKitMetalShaderSource = @"\n"
"#include <metal_stdlib>\n"
"using namespace metal;\n"
"\n"
"kernel void kit_ewise_binary(\n"
"    device const float *a [[buffer(0)]],\n"
"    device const float *b [[buffer(1)]],\n"
"    device float *out [[buffer(2)]],\n"
"    constant uint &op [[buffer(3)]],\n"
"    constant uint &count [[buffer(4)]],\n"
"    uint tid [[thread_position_in_grid]]) {\n"
"  if (tid >= count) return;\n"
"  float x = a[tid];\n"
"  float y = b[tid];\n"
"  float r = 0.0f;\n"
"  if (op == 0u) r = x + y;\n"
"  else if (op == 1u) r = x - y;\n"
"  else if (op == 2u) r = x * y;\n"
"  else if (op == 3u) r = x / y;\n"
"  else if (op == 4u) r = fmax(x, y);\n"
"  else if (op == 5u) r = fmin(x, y);\n"
"  out[tid] = r;\n"
"}\n"
"\n"
"kernel void kit_ewise_unary(\n"
"    device const float *a [[buffer(0)]],\n"
"    device float *out [[buffer(1)]],\n"
"    constant uint &op [[buffer(2)]],\n"
"    constant uint &count [[buffer(3)]],\n"
"    uint tid [[thread_position_in_grid]]) {\n"
"  if (tid >= count) return;\n"
"  float x = a[tid];\n"
"  float r = x;\n"
"  if (op == 0u) r = -x;\n"
"  else if (op == 1u) r = fabs(x);\n"
"  else if (op == 2u) r = sqrt(x);\n"
"  else if (op == 3u) r = exp(x);\n"
"  else if (op == 4u) r = tanh(x);\n"
"  else if (op == 5u) r = 1.0f / (1.0f + exp(-x));\n"
"  else if (op == 6u) r = x > 0.0f ? x : 0.0f;\n"
"  else if (op == 7u) r = x / (1.0f + exp(-x));\n"
"  else if (op == 8u) {\n"
"    float c = 0.7978845608f * (x + 0.044715f * x * x * x);\n"
"    r = 0.5f * x * (1.0f + tanh(c));\n"
"  }\n"
"  out[tid] = r;\n"
"}\n"
"\n"
"kernel void kit_swiglu_f32(\n"
"    device const float *gate [[buffer(0)]],\n"
"    device const float *up [[buffer(1)]],\n"
"    device float *out [[buffer(2)]],\n"
"    constant uint &count [[buffer(3)]],\n"
"    uint tid [[thread_position_in_grid]]) {\n"
"  if (tid >= count) return;\n"
"  float g = gate[tid];\n"
"  out[tid] = (g / (1.0f + exp(-g))) * up[tid];\n"
"}\n"
"\n"
"kernel void kit_softmax_rows(\n"
"    device const float *x [[buffer(0)]],\n"
"    device float *out [[buffer(1)]],\n"
"    constant uint &rows [[buffer(2)]],\n"
"    constant uint &cols [[buffer(3)]],\n"
"    uint row [[threadgroup_position_in_grid]],\n"
"    uint tid [[thread_index_in_threadgroup]],\n"
"    uint tgSize [[threads_per_threadgroup]],\n"
"    uint simdLane [[thread_index_in_simdgroup]],\n"
"    uint simdId [[simdgroup_index_in_threadgroup]]) {\n"
"  if (row >= rows) return;\n"
"  threadgroup float shared[32];\n"
"  uint off = row * cols;\n"
"  float localMax = -INFINITY;\n"
"  for (uint c = tid; c < cols; c += tgSize) {\n"
"    localMax = fmax(localMax, x[off + c]);\n"
"  }\n"
"  localMax = simd_max(localMax);\n"
"  if (simdLane == 0u) shared[simdId] = localMax;\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  uint numSimds = (tgSize + 31u) / 32u;\n"
"  float rowMax = -INFINITY;\n"
"  if (simdId == 0u) {\n"
"    float v = simdLane < numSimds ? shared[simdLane] : -INFINITY;\n"
"    rowMax = simd_max(v);\n"
"    if (simdLane == 0u) shared[0] = rowMax;\n"
"  }\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  rowMax = shared[0];\n"
"  float localSum = 0.0f;\n"
"  for (uint c = tid; c < cols; c += tgSize) {\n"
"    float e = exp(x[off + c] - rowMax);\n"
"    out[off + c] = e;\n"
"    localSum += e;\n"
"  }\n"
"  localSum = simd_sum(localSum);\n"
"  if (simdLane == 0u) shared[simdId] = localSum;\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  if (simdId == 0u) {\n"
"    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;\n"
"    float tot = simd_sum(v);\n"
"    if (simdLane == 0u) shared[0] = tot;\n"
"  }\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  float inv = 1.0f / shared[0];\n"
"  for (uint c = tid; c < cols; c += tgSize) {\n"
"    out[off + c] *= inv;\n"
"  }\n"
"}\n"
"\n"
"kernel void kit_rmsnorm_rows(\n"
"    device const float *x [[buffer(0)]],\n"
"    device const float *w [[buffer(1)]],\n"
"    device float *out [[buffer(2)]],\n"
"    constant uint &rows [[buffer(3)]],\n"
"    constant uint &cols [[buffer(4)]],\n"
"    constant float &eps [[buffer(5)]],\n"
"    uint row [[threadgroup_position_in_grid]],\n"
"    uint tid [[thread_index_in_threadgroup]],\n"
"    uint tgSize [[threads_per_threadgroup]],\n"
"    uint simdLane [[thread_index_in_simdgroup]],\n"
"    uint simdId [[simdgroup_index_in_threadgroup]]) {\n"
"  if (row >= rows) return;\n"
"  threadgroup float shared[32];\n"
"  uint off = row * cols;\n"
"  float localSq = 0.0f;\n"
"  for (uint c = tid; c < cols; c += tgSize) {\n"
"    float v = x[off + c];\n"
"    localSq += v * v;\n"
"  }\n"
"  localSq = simd_sum(localSq);\n"
"  if (simdLane == 0u) shared[simdId] = localSq;\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  uint numSimds = (tgSize + 31u) / 32u;\n"
"  if (simdId == 0u) {\n"
"    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;\n"
"    float tot = simd_sum(v);\n"
"    if (simdLane == 0u) shared[0] = rsqrt(tot / float(cols) + eps);\n"
"  }\n"
"  threadgroup_barrier(mem_flags::mem_threadgroup);\n"
"  float scale = shared[0];\n"
"  for (uint c = tid; c < cols; c += tgSize) {\n"
"    out[off + c] = x[off + c] * scale * w[c];\n"
"  }\n"
"}\n"
"\n"
"kernel void kit_rope_f32(\n"
"    device const float *x [[buffer(0)]],\n"
"    device float *out [[buffer(1)]],\n"
"    constant uint &seqLen [[buffer(2)]],\n"
"    constant uint &heads [[buffer(3)]],\n"
"    constant uint &headDim [[buffer(4)]],\n"
"    constant uint &posOffset [[buffer(5)]],\n"
"    constant float &theta [[buffer(6)]],\n"
"    uint tid [[thread_position_in_grid]]) {\n"
"  uint halfDim = headDim / 2u;\n"
"  uint total = seqLen * heads * halfDim;\n"
"  if (tid >= total) return;\n"
"  uint pair = tid % halfDim;\n"
"  uint tmp = tid / halfDim;\n"
"  uint h = tmp % heads;\n"
"  uint t = tmp / heads;\n"
"  float freq = pow(theta, -2.0f * float(pair) / float(headDim));\n"
"  float angle = float(t + posOffset) * freq;\n"
"  float c = cos(angle);\n"
"  float s = sin(angle);\n"
"  uint base = ((t * heads + h) * headDim) + pair;\n"
"  float x0 = x[base];\n"
"  float x1 = x[base + halfDim];\n"
"  out[base] = x0 * c - x1 * s;\n"
"  out[base + halfDim] = x0 * s + x1 * c;\n"
"}\n";

typedef struct {
  int32_t inUse;
  int32_t isFp16;
  int32_t rows;
  int32_t cols;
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
  int32_t ready;
  id<MTLDevice> device;
  id<MTLCommandQueue> queue;
  id<MTLComputePipelineState> psoBinary;
  id<MTLComputePipelineState> psoUnary;
  id<MTLComputePipelineState> psoSwiglu;
  id<MTLComputePipelineState> psoSoftmax;
  id<MTLComputePipelineState> psoRmsNorm;
  id<MTLComputePipelineState> psoRope;
  id<MTLBuffer> bufA;
  id<MTLBuffer> bufB;
  id<MTLBuffer> bufC;
  size_t capA;
  size_t capB;
  size_t capC;
  double *inAF64;
  size_t capInAF64;
  double *inBF64;
  size_t capInBF64;
  double *outF64;
  size_t capOutF64;
  float *tmpF32;
  size_t capTmpF32;
  KitResidentBuffer resident[KIT_MAX_RESIDENT_BUFFERS];
  KitMpsCacheEntry mpsCache[KIT_MAX_MPS_CACHE];
  int32_t mpsCacheNext;
  uint64_t workingSetBytes;
  int32_t unifiedMemory;
  int32_t maxThreadsPerGroup;
} KitMetalContext;

static KitMetalContext g_ctx = {0};

static void kit_metal_init(void) {
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    @autoreleasepool {
      id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
      if (dev == nil) {
        g_ctx.ready = 0;
        return;
      }
      id<MTLCommandQueue> q = [dev newCommandQueue];
      if (q == nil) {
        g_ctx.ready = 0;
        return;
      }
      NSError *err = nil;
      MTLCompileOptions *opts = [[MTLCompileOptions alloc] init];
      id<MTLLibrary> lib = [dev newLibraryWithSource:kKitMetalShaderSource options:opts error:&err];
      if (lib == nil) {
        g_ctx.ready = 0;
        return;
      }
      g_ctx.psoBinary = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_ewise_binary"] error:&err];
      g_ctx.psoUnary = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_ewise_unary"] error:&err];
      g_ctx.psoSwiglu = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_swiglu_f32"] error:&err];
      g_ctx.psoSoftmax = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_softmax_rows"] error:&err];
      g_ctx.psoRmsNorm = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rmsnorm_rows"] error:&err];
      g_ctx.psoRope = [dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"kit_rope_f32"] error:&err];
      if (!g_ctx.psoBinary || !g_ctx.psoUnary || !g_ctx.psoSwiglu || !g_ctx.psoSoftmax || !g_ctx.psoRmsNorm || !g_ctx.psoRope) {
        g_ctx.ready = 0;
        return;
      }
      g_ctx.device = dev;
      g_ctx.queue = q;
      g_ctx.workingSetBytes = (uint64_t)[dev recommendedMaxWorkingSetSize];
      g_ctx.unifiedMemory = [dev hasUnifiedMemory] ? 1 : 0;
      g_ctx.maxThreadsPerGroup = (int32_t)[dev maxThreadsPerThreadgroup].width;
      g_ctx.ready = 1;
    }
  });
}

static int ensure_buffer(id<MTLBuffer> __strong *buf, size_t *cap, size_t bytes) {
  if (bytes == 0) bytes = 64;
  if (*buf != nil && *cap >= bytes) return 1;
  size_t nextCap = bytes < 4096 ? 4096 : bytes;
  id<MTLBuffer> allocated = [g_ctx.device newBufferWithLength:nextCap options:MTLResourceStorageModeShared];
  if (allocated == nil) return 0;
  *buf = allocated;
  *cap = nextCap;
  return 1;
}

static int ensure_f64_buf(double **buf, size_t *cap, size_t count) {
  if (count == 0) count = 1;
  if (*buf != NULL && *cap >= count) return 1;
  size_t nextCap = count < 1024 ? 1024 : count;
  double *ptr = (double *)realloc(*buf, nextCap * sizeof(double));
  if (ptr == NULL) return 0;
  *buf = ptr;
  *cap = nextCap;
  return 1;
}

static int ensure_f32_buf(float **buf, size_t *cap, size_t count) {
  if (count == 0) count = 1;
  if (*buf != NULL && *cap >= count) return 1;
  size_t nextCap = count < 1024 ? 1024 : count;
  float *ptr = (float *)realloc(*buf, nextCap * sizeof(float));
  if (ptr == NULL) return 0;
  *buf = ptr;
  *cap = nextCap;
  return 1;
}

static MPSMatrixMultiplication *cached_mps_gemm(int32_t batches, int32_t m, int32_t k, int32_t n, int32_t transposeB) {
  for (int32_t i = 0; i < KIT_MAX_MPS_CACHE; ++i) {
    KitMpsCacheEntry *e = &g_ctx.mpsCache[i];
    if (e->valid && e->batches == batches && e->m == m && e->k == k && e->n == n && e->transposeB == transposeB) {
      return e->gemm;
    }
  }
  MPSMatrixMultiplication *gemm = [[MPSMatrixMultiplication alloc] initWithDevice:g_ctx.device
                                                                    transposeLeft:NO
                                                                   transposeRight:(transposeB != 0)
                                                                       resultRows:(NSUInteger)m
                                                                    resultColumns:(NSUInteger)n
                                                                  interiorColumns:(NSUInteger)k
                                                                            alpha:1.0
                                                                             beta:0.0];
  gemm.batchSize = (NSUInteger)batches;
  int32_t slot = g_ctx.mpsCacheNext % KIT_MAX_MPS_CACHE;
  g_ctx.mpsCacheNext = (slot + 1) % KIT_MAX_MPS_CACHE;
  g_ctx.mpsCache[slot].valid = 1;
  g_ctx.mpsCache[slot].batches = batches;
  g_ctx.mpsCache[slot].m = m;
  g_ctx.mpsCache[slot].k = k;
  g_ctx.mpsCache[slot].n = n;
  g_ctx.mpsCache[slot].transposeB = transposeB;
  g_ctx.mpsCache[slot].gemm = gemm;
  return gemm;
}

uint64_t kit_metal_stage_a(int32_t count) {
  if (count < 1) return 0;
  if (!ensure_f64_buf(&g_ctx.inAF64, &g_ctx.capInAF64, (size_t)count)) return 0;
  return (uint64_t)(uintptr_t)g_ctx.inAF64;
}

uint64_t kit_metal_stage_b(int32_t count) {
  if (count < 1) return 0;
  if (!ensure_f64_buf(&g_ctx.inBF64, &g_ctx.capInBF64, (size_t)count)) return 0;
  return (uint64_t)(uintptr_t)g_ctx.inBF64;
}

int32_t kit_metal_available(void) {
  kit_metal_init();
  return g_ctx.ready;
}

uint64_t kit_metal_working_set_bytes(void) {
  kit_metal_init();
  return g_ctx.ready ? g_ctx.workingSetBytes : 0;
}

int32_t kit_metal_unified_memory(void) {
  kit_metal_init();
  return g_ctx.ready ? g_ctx.unifiedMemory : 0;
}

int32_t kit_metal_max_threads(void) {
  kit_metal_init();
  return g_ctx.ready ? g_ctx.maxThreadsPerGroup : 0;
}

uint64_t kit_metal_output_ptr(void) {
  return (uint64_t)(uintptr_t)g_ctx.outF64;
}

/**
 * Uploads staged `inAF64` `[rows, cols]` once into a persistent unified-memory `MTLBuffer`
 * (`isFp16 == 1` stores IEEE-754 half precision for 2x Apple Silicon memory bandwidth; `0` stores float32).
 * Returns a positive handle `[1..KIT_MAX_RESIDENT_BUFFERS]` or `-1` on failure.
 */
int32_t kit_metal_upload_resident(int32_t rows, int32_t cols, int32_t isFp16) {
  kit_metal_init();
  if (!g_ctx.ready || rows < 1 || cols < 1 || !g_ctx.inAF64) return -1;
  int32_t slot = -1;
  for (int32_t i = 0; i < KIT_MAX_RESIDENT_BUFFERS; ++i) {
    if (!g_ctx.resident[i].inUse) {
      slot = i;
      break;
    }
  }
  if (slot < 0) return -2;

  size_t count = (size_t)rows * (size_t)cols;
  size_t elemBytes = isFp16 ? sizeof(__fp16) : sizeof(float);
  @autoreleasepool {
    id<MTLBuffer> buf = [g_ctx.device newBufferWithLength:count * elemBytes options:MTLResourceStorageModeShared];
    if (buf == nil) return -3;
    if (isFp16) {
      if (!ensure_f32_buf(&g_ctx.tmpF32, &g_ctx.capTmpF32, count)) return -3;
      vDSP_vdpsp(g_ctx.inAF64, 1, g_ctx.tmpF32, 1, count);
      __fp16 *dst = (__fp16 *)[buf contents];
      for (size_t i = 0; i < count; ++i) {
        dst[i] = (__fp16)g_ctx.tmpF32[i];
      }
    } else {
      vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[buf contents], 1, count);
    }
    g_ctx.resident[slot].inUse = 1;
    g_ctx.resident[slot].isFp16 = isFp16 ? 1 : 0;
    g_ctx.resident[slot].rows = rows;
    g_ctx.resident[slot].cols = cols;
    g_ctx.resident[slot].buffer = buf;
  }
  return slot + 1;
}

void kit_metal_release_resident(int32_t handle) {
  int32_t slot = handle - 1;
  if (slot < 0 || slot >= KIT_MAX_RESIDENT_BUFFERS) return;
  g_ctx.resident[slot].inUse = 0;
  g_ctx.resident[slot].buffer = nil;
}

/**
 * Executes `A [m, k] @ residentB [k, n]` directly on the Apple Silicon GPU without re-uploading `B`.
 * Stages only `A` (`m * k` floats) into unified memory and runs cached `MPSMatrixMultiplication`.
 */
int32_t kit_metal_matmul_resident(int32_t handleB, int32_t m, int32_t k, int32_t n) {
  kit_metal_init();
  int32_t slot = handleB - 1;
  if (!g_ctx.ready || slot < 0 || slot >= KIT_MAX_RESIDENT_BUFFERS || !g_ctx.resident[slot].inUse) return -1;
  if (m < 1 || k < 1 || n < 1 || !g_ctx.inAF64) return -1;

  KitResidentBuffer *rb = &g_ctx.resident[slot];
  if (rb->rows != k || rb->cols != n) return -4;

  size_t countA = (size_t)m * (size_t)k;
  size_t countC = (size_t)m * (size_t)n;
  size_t elemBytes = rb->isFp16 ? sizeof(__fp16) : sizeof(float);
  MPSDataType dt = rb->isFp16 ? MPSDataTypeFloat16 : MPSDataTypeFloat32;

  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, countA * elemBytes)) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, countC * elemBytes)) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, countC)) return -2;

  if (rb->isFp16) {
    if (!ensure_f32_buf(&g_ctx.tmpF32, &g_ctx.capTmpF32, countA > countC ? countA : countC)) return -2;
    vDSP_vdpsp(g_ctx.inAF64, 1, g_ctx.tmpF32, 1, countA);
    __fp16 *dstA = (__fp16 *)[g_ctx.bufA contents];
    for (size_t i = 0; i < countA; ++i) dstA[i] = (__fp16)g_ctx.tmpF32[i];
  } else {
    vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, countA);
  }

  @autoreleasepool {
    MPSMatrixDescriptor *descA = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)k
                                                                      rowBytes:(NSUInteger)k * elemBytes
                                                                      dataType:dt];
    MPSMatrixDescriptor *descB = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)k
                                                                       columns:(NSUInteger)n
                                                                      rowBytes:(NSUInteger)n * elemBytes
                                                                      dataType:dt];
    MPSMatrixDescriptor *descC = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)n
                                                                      rowBytes:(NSUInteger)n * elemBytes
                                                                      dataType:dt];
    MPSMatrix *matA = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufA descriptor:descA];
    MPSMatrix *matB = [[MPSMatrix alloc] initWithBuffer:rb->buffer descriptor:descB];
    MPSMatrix *matC = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufC descriptor:descC];
    MPSMatrixMultiplication *gemm = cached_mps_gemm(1, m, k, n, 0);

    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    [gemm encodeToCommandBuffer:cmd leftMatrix:matA rightMatrix:matB resultMatrix:matC];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  if (rb->isFp16) {
    const __fp16 *srcC = (const __fp16 *)[g_ctx.bufC contents];
    for (size_t i = 0; i < countC; ++i) g_ctx.outF64[i] = (double)srcC[i];
  } else {
    vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, countC);
  }
  return 0;
}

/**
 * Executes `A [m, k] @ residentB [k, n]` on the Apple Silicon GPU and returns the argmax column index
 * of the last row directly from unified memory without copying the full output matrix back to Pudu.
 */
int32_t kit_metal_matmul_resident_argmax(int32_t handleB, int32_t m, int32_t k, int32_t n) {
  kit_metal_init();
  int32_t slot = handleB - 1;
  if (!g_ctx.ready || slot < 0 || slot >= KIT_MAX_RESIDENT_BUFFERS || !g_ctx.resident[slot].inUse) return -1;
  if (m < 1 || k < 1 || n < 1 || !g_ctx.inAF64) return -1;

  KitResidentBuffer *rb = &g_ctx.resident[slot];
  if (rb->rows != k || rb->cols != n) return -4;

  size_t countA = (size_t)m * (size_t)k;
  size_t countC = (size_t)m * (size_t)n;
  size_t elemBytes = rb->isFp16 ? sizeof(__fp16) : sizeof(float);
  MPSDataType dt = rb->isFp16 ? MPSDataTypeFloat16 : MPSDataTypeFloat32;

  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, countA * elemBytes)) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, countC * elemBytes)) return -2;

  if (rb->isFp16) {
    if (!ensure_f32_buf(&g_ctx.tmpF32, &g_ctx.capTmpF32, countA)) return -2;
    vDSP_vdpsp(g_ctx.inAF64, 1, g_ctx.tmpF32, 1, countA);
    __fp16 *dstA = (__fp16 *)[g_ctx.bufA contents];
    for (size_t i = 0; i < countA; ++i) dstA[i] = (__fp16)g_ctx.tmpF32[i];
  } else {
    vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, countA);
  }

  @autoreleasepool {
    MPSMatrixDescriptor *descA = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)k
                                                                      rowBytes:(NSUInteger)k * elemBytes
                                                                      dataType:dt];
    MPSMatrixDescriptor *descB = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)k
                                                                       columns:(NSUInteger)n
                                                                      rowBytes:(NSUInteger)n * elemBytes
                                                                      dataType:dt];
    MPSMatrixDescriptor *descC = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)n
                                                                      rowBytes:(NSUInteger)n * elemBytes
                                                                      dataType:dt];
    MPSMatrix *matA = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufA descriptor:descA];
    MPSMatrix *matB = [[MPSMatrix alloc] initWithBuffer:rb->buffer descriptor:descB];
    MPSMatrix *matC = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufC descriptor:descC];
    MPSMatrixMultiplication *gemm = cached_mps_gemm(1, m, k, n, 0);

    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    [gemm encodeToCommandBuffer:cmd leftMatrix:matA rightMatrix:matB resultMatrix:matC];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  size_t lastRowOff = (size_t)(m - 1) * (size_t)n;
  int32_t bestIdx = 0;
  if (rb->isFp16) {
    const __fp16 *row = (const __fp16 *)[g_ctx.bufC contents] + lastRowOff;
    float bestVal = (float)row[0];
    for (int32_t j = 1; j < n; ++j) {
      float v = (float)row[j];
      if (v > bestVal) {
        bestVal = v;
        bestIdx = j;
      }
    }
  } else {
    const float *row = (const float *)[g_ctx.bufC contents] + lastRowOff;
    float bestVal = row[0];
    for (int32_t j = 1; j < n; ++j) {
      if (row[j] > bestVal) {
        bestVal = row[j];
        bestIdx = j;
      }
    }
  }
  return bestIdx;
}

int32_t kit_metal_cblas_dgemm_f64(int32_t batches, int32_t m, int32_t k, int32_t n) {
  if (batches < 1 || m < 1 || k < 1 || n < 1 || !g_ctx.inAF64 || !g_ctx.inBF64) return -1;
  size_t strideA = (size_t)m * (size_t)k;
  size_t strideB = (size_t)k * (size_t)n;
  size_t strideC = (size_t)m * (size_t)n;
  size_t countC = (size_t)batches * strideC;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, countC)) return -2;

  for (int32_t b = 0; b < batches; ++b) {
    cblas_dgemm(
        CblasRowMajor,
        CblasNoTrans,
        CblasNoTrans,
        m,
        n,
        k,
        1.0,
        g_ctx.inAF64 + (size_t)b * strideA,
        k,
        g_ctx.inBF64 + (size_t)b * strideB,
        n,
        0.0,
        g_ctx.outF64 + (size_t)b * strideC,
        n);
  }
  return 0;
}

int32_t kit_metal_matmul_f64(int32_t batches, int32_t m, int32_t k, int32_t n) {
  kit_metal_init();
  if (!g_ctx.ready || batches < 1 || m < 1 || k < 1 || n < 1 || !g_ctx.inAF64 || !g_ctx.inBF64) return -1;

  size_t countA = (size_t)batches * (size_t)m * (size_t)k;
  size_t countB = (size_t)batches * (size_t)k * (size_t)n;
  size_t countC = (size_t)batches * (size_t)m * (size_t)n;

  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, countA * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufB, &g_ctx.capB, countB * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, countC * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, countC)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, countA);
  vDSP_vdpsp(g_ctx.inBF64, 1, (float *)[g_ctx.bufB contents], 1, countB);

  @autoreleasepool {
    MPSMatrixDescriptor *descA = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)k
                                                                      matrices:(NSUInteger)batches
                                                                      rowBytes:(NSUInteger)k * sizeof(float)
                                                                   matrixBytes:(NSUInteger)m * (NSUInteger)k * sizeof(float)
                                                                      dataType:MPSDataTypeFloat32];
    MPSMatrixDescriptor *descB = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)k
                                                                       columns:(NSUInteger)n
                                                                      matrices:(NSUInteger)batches
                                                                      rowBytes:(NSUInteger)n * sizeof(float)
                                                                   matrixBytes:(NSUInteger)k * (NSUInteger)n * sizeof(float)
                                                                      dataType:MPSDataTypeFloat32];
    MPSMatrixDescriptor *descC = [MPSMatrixDescriptor matrixDescriptorWithRows:(NSUInteger)m
                                                                       columns:(NSUInteger)n
                                                                      matrices:(NSUInteger)batches
                                                                      rowBytes:(NSUInteger)n * sizeof(float)
                                                                   matrixBytes:(NSUInteger)m * (NSUInteger)n * sizeof(float)
                                                                      dataType:MPSDataTypeFloat32];

    MPSMatrix *matA = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufA descriptor:descA];
    MPSMatrix *matB = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufB descriptor:descB];
    MPSMatrix *matC = [[MPSMatrix alloc] initWithBuffer:g_ctx.bufC descriptor:descC];
    MPSMatrixMultiplication *gemm = cached_mps_gemm(batches, m, k, n, 0);

    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    [gemm encodeToCommandBuffer:cmd leftMatrix:matA rightMatrix:matB resultMatrix:matC];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, countC);
  return 0;
}

int32_t kit_metal_ewise_binary_f64(int32_t op, int32_t count) {
  kit_metal_init();
  if (!g_ctx.ready || count < 1 || op < 0 || op > 5 || !g_ctx.inAF64 || !g_ctx.inBF64) return -1;

  size_t n = (size_t)count;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufB, &g_ctx.capB, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);
  vDSP_vdpsp(g_ctx.inBF64, 1, (float *)[g_ctx.bufB contents], 1, n);

  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoBinary];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufB offset:0 atIndex:1];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:2];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:4];
    NSUInteger tg = g_ctx.psoBinary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}

int32_t kit_metal_ewise_unary_f64(int32_t op, int32_t count) {
  kit_metal_init();
  if (!g_ctx.ready || count < 1 || op < 0 || op > 8 || !g_ctx.inAF64) return -1;

  size_t n = (size_t)count;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);

  @autoreleasepool {
    uint32_t uOp = (uint32_t)op;
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoUnary];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:1];
    [enc setBytes:&uOp length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_ctx.psoUnary.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}

int32_t kit_metal_swiglu_f64(int32_t count) {
  kit_metal_init();
  if (!g_ctx.ready || count < 1 || !g_ctx.inAF64 || !g_ctx.inBF64) return -1;

  size_t n = (size_t)count;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufB, &g_ctx.capB, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);
  vDSP_vdpsp(g_ctx.inBF64, 1, (float *)[g_ctx.bufB contents], 1, n);

  @autoreleasepool {
    uint32_t uCount = (uint32_t)count;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoSwiglu];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufB offset:0 atIndex:1];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:2];
    [enc setBytes:&uCount length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = g_ctx.psoSwiglu.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}

int32_t kit_metal_softmax_rows_f64(int32_t rows, int32_t cols) {
  kit_metal_init();
  if (!g_ctx.ready || rows < 1 || cols < 1 || !g_ctx.inAF64) return -1;

  size_t n = (size_t)rows * (size_t)cols;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);

  @autoreleasepool {
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoSoftmax];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:1];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:3];
    NSUInteger tg = 256;
    if ((NSUInteger)cols < 256) tg = 32;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}

int32_t kit_metal_rmsnorm_rows_f64(int32_t rows, int32_t cols, double eps) {
  kit_metal_init();
  if (!g_ctx.ready || rows < 1 || cols < 1 || !g_ctx.inAF64 || !g_ctx.inBF64) return -1;

  size_t n = (size_t)rows * (size_t)cols;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufB, &g_ctx.capB, (size_t)cols * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);
  vDSP_vdpsp(g_ctx.inBF64, 1, (float *)[g_ctx.bufB contents], 1, (size_t)cols);

  @autoreleasepool {
    uint32_t uRows = (uint32_t)rows;
    uint32_t uCols = (uint32_t)cols;
    float fEps = (float)eps;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoRmsNorm];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufB offset:0 atIndex:1];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:2];
    [enc setBytes:&uRows length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uCols length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&fEps length:sizeof(float) atIndex:5];
    NSUInteger tg = 256;
    if ((NSUInteger)cols < 256) tg = 32;
    [enc dispatchThreadgroups:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}

int32_t kit_metal_rope_f64(int32_t seqLen, int32_t heads, int32_t headDim, int32_t posOffset, double theta) {
  kit_metal_init();
  if (!g_ctx.ready || seqLen < 1 || heads < 1 || headDim < 2 || (headDim % 2) != 0 || !g_ctx.inAF64) return -1;

  size_t n = (size_t)seqLen * (size_t)heads * (size_t)headDim;
  if (!ensure_buffer(&g_ctx.bufA, &g_ctx.capA, n * sizeof(float))) return -2;
  if (!ensure_buffer(&g_ctx.bufC, &g_ctx.capC, n * sizeof(float))) return -2;
  if (!ensure_f64_buf(&g_ctx.outF64, &g_ctx.capOutF64, n)) return -2;

  vDSP_vdpsp(g_ctx.inAF64, 1, (float *)[g_ctx.bufA contents], 1, n);

  @autoreleasepool {
    uint32_t uSeq = (uint32_t)seqLen;
    uint32_t uHeads = (uint32_t)heads;
    uint32_t uDim = (uint32_t)headDim;
    uint32_t uOff = (uint32_t)posOffset;
    float fTheta = (float)theta;
    size_t pairs = n / 2;
    id<MTLCommandBuffer> cmd = [g_ctx.queue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:g_ctx.psoRope];
    [enc setBuffer:g_ctx.bufA offset:0 atIndex:0];
    [enc setBuffer:g_ctx.bufC offset:0 atIndex:1];
    [enc setBytes:&uSeq length:sizeof(uint32_t) atIndex:2];
    [enc setBytes:&uHeads length:sizeof(uint32_t) atIndex:3];
    [enc setBytes:&uDim length:sizeof(uint32_t) atIndex:4];
    [enc setBytes:&uOff length:sizeof(uint32_t) atIndex:5];
    [enc setBytes:&fTheta length:sizeof(float) atIndex:6];
    NSUInteger tg = g_ctx.psoRope.maxTotalThreadsPerThreadgroup;
    if (tg > 256) tg = 256;
    [enc dispatchThreads:MTLSizeMake(pairs, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}
