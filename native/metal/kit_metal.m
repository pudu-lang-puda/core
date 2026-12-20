/**
 * kit_metal.m — Production Apple Silicon Metal & MPS GPU backend for @pudu-lang-puda/core.
 *
 * Exposes a C ABI consumed by Pudu `foreign` bindings:
 *   - Real Metal device discovery (`MTLCreateSystemDefaultDevice`)
 *   - Persistent unified-memory (`MTLResourceStorageModeShared`) buffer pool
 *   - Hardware-vectorized `vDSP_vdpsp` / `vDSP_vspdp` binary64 <-> float32 conversion
 *   - `MPSMatrixMultiplication` for batched/2D GEMM on Apple GPU
 *   - Compiled MSL compute shaders for elementwise binary/unary ops, softmax, and RMSNorm
 */

#define ACCELERATE_NEW_LAPACK
#import <Accelerate/Accelerate.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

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
"kernel void kit_softmax_rows(\n"
"    device const float *x [[buffer(0)]],\n"
"    device float *out [[buffer(1)]],\n"
"    constant uint &rows [[buffer(2)]],\n"
"    constant uint &cols [[buffer(3)]],\n"
"    uint row [[thread_position_in_grid]]) {\n"
"  if (row >= rows) return;\n"
"  uint off = row * cols;\n"
"  float peak = x[off];\n"
"  for (uint c = 1u; c < cols; ++c) {\n"
"    peak = fmax(peak, x[off + c]);\n"
"  }\n"
"  float sum = 0.0f;\n"
"  for (uint c = 0u; c < cols; ++c) {\n"
"    float e = exp(x[off + c] - peak);\n"
"    out[off + c] = e;\n"
"    sum += e;\n"
"  }\n"
"  float inv = 1.0f / sum;\n"
"  for (uint c = 0u; c < cols; ++c) {\n"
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
"    uint row [[thread_position_in_grid]]) {\n"
"  if (row >= rows) return;\n"
"  uint off = row * cols;\n"
"  float sq = 0.0f;\n"
"  for (uint c = 0u; c < cols; ++c) {\n"
"    float v = x[off + c];\n"
"    sq += v * v;\n"
"  }\n"
"  float scale = rsqrt(sq / float(cols) + eps);\n"
"  for (uint c = 0u; c < cols; ++c) {\n"
"    out[off + c] = x[off + c] * scale * w[c];\n"
"  }\n"
"}\n";

typedef struct {
  int32_t ready;
  id<MTLDevice> device;
  id<MTLCommandQueue> queue;
  id<MTLComputePipelineState> psoBinary;
  id<MTLComputePipelineState> psoUnary;
  id<MTLComputePipelineState> psoSoftmax;
  id<MTLComputePipelineState> psoRmsNorm;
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
  char deviceName[128];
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
      id<MTLFunction> fnBin = [lib newFunctionWithName:@"kit_ewise_binary"];
      id<MTLFunction> fnUn = [lib newFunctionWithName:@"kit_ewise_unary"];
      id<MTLFunction> fnSm = [lib newFunctionWithName:@"kit_softmax_rows"];
      id<MTLFunction> fnRms = [lib newFunctionWithName:@"kit_rmsnorm_rows"];
      g_ctx.psoBinary = [dev newComputePipelineStateWithFunction:fnBin error:&err];
      g_ctx.psoUnary = [dev newComputePipelineStateWithFunction:fnUn error:&err];
      g_ctx.psoSoftmax = [dev newComputePipelineStateWithFunction:fnSm error:&err];
      g_ctx.psoRmsNorm = [dev newComputePipelineStateWithFunction:fnRms error:&err];
      if (!g_ctx.psoBinary || !g_ctx.psoUnary || !g_ctx.psoSoftmax || !g_ctx.psoRmsNorm) {
        g_ctx.ready = 0;
        return;
      }
      g_ctx.device = dev;
      g_ctx.queue = q;
      const char *name = [[dev name] UTF8String];
      if (name != NULL) {
        strncpy(g_ctx.deviceName, name, sizeof(g_ctx.deviceName) - 1);
        g_ctx.deviceName[sizeof(g_ctx.deviceName) - 1] = '\0';
      } else {
        strcpy(g_ctx.deviceName, "Apple Metal GPU");
      }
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

    MPSMatrixMultiplication *gemm = [[MPSMatrixMultiplication alloc] initWithDevice:g_ctx.device
                                                                      transposeLeft:NO
                                                                     transposeRight:NO
                                                                         resultRows:(NSUInteger)m
                                                                      resultColumns:(NSUInteger)n
                                                                    interiorColumns:(NSUInteger)k
                                                                              alpha:1.0
                                                                               beta:0.0];
    gemm.batchSize = (NSUInteger)batches;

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
    NSUInteger tg = (NSUInteger)rows < 64 ? (NSUInteger)rows : 64;
    [enc dispatchThreads:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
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
    NSUInteger tg = (NSUInteger)rows < 64 ? (NSUInteger)rows : 64;
    [enc dispatchThreads:MTLSizeMake((NSUInteger)rows, 1, 1) threadsPerThreadgroup:MTLSizeMake(tg, 1, 1)];
    [enc endEncoding];
    [cmd commit];
    [cmd waitUntilCompleted];
    if ([cmd status] != MTLCommandBufferStatusCompleted) return -3;
  }

  vDSP_vspdp((const float *)[g_ctx.bufC contents], 1, g_ctx.outF64, 1, n);
  return 0;
}
