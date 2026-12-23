#include <metal_stdlib>
using namespace metal;

/* Scalar definitions shared by the kernels: NaN propagates and no intermediate overflows where the result is finite. */
static inline float kit_max(float x, float y) { return (isnan(x) || isnan(y)) ? x + y : (x > y ? x : y); }
static inline float kit_min(float x, float y) { return (isnan(x) || isnan(y)) ? x + y : (x < y ? x : y); }
static inline float kit_sigmoid(float x) {
  if (x >= 0.0f) return 1.0f / (1.0f + exp(-x));
  float e = exp(x);
  return e / (1.0f + e);
}
static inline float kit_silu(float x) { return x * kit_sigmoid(x); }
static inline float kit_tanh(float x) { return precise::tanh(clamp(x, -20.0f, 20.0f)); }
static inline float kit_gelu(float x) {
  float inner = 0.7978845608f * (x + 0.044715f * x * x * x);
  return 0.5f * x * (1.0f + (isnan(inner) ? inner : kit_tanh(inner)));
}

kernel void kit_ewise_binary(
    device const float *a [[buffer(0)]],
    device const float *b [[buffer(1)]],
    device float *out [[buffer(2)]],
    constant uint &op [[buffer(3)]],
    constant uint &count [[buffer(4)]],
    uint tid [[thread_position_in_grid]]) {
  if (tid >= count) return;
  float x = a[tid];
  float y = b[tid];
  float r = 0.0f;
  if (op == 0u) r = x + y;
  else if (op == 1u) r = x - y;
  else if (op == 2u) r = x * y;
  else if (op == 3u) r = x / y;
  else if (op == 4u) r = kit_max(x, y);
  else if (op == 5u) r = kit_min(x, y);
  out[tid] = r;
}

kernel void kit_ewise_unary(
    device const float *a [[buffer(0)]],
    device float *out [[buffer(1)]],
    constant uint &op [[buffer(2)]],
    constant uint &count [[buffer(3)]],
    uint tid [[thread_position_in_grid]]) {
  if (tid >= count) return;
  float x = a[tid];
  float r = x;
  if (op == 0u) r = -x;
  else if (op == 1u) r = fabs(x);
  else if (op == 2u) r = sqrt(x);
  else if (op == 3u) r = exp(x);
  else if (op == 4u) r = isnan(x) ? x : kit_tanh(x);
  else if (op == 5u) r = kit_sigmoid(x);
  else if (op == 6u) r = x <= 0.0f ? 0.0f : x;
  else if (op == 7u) r = kit_silu(x);
  else if (op == 8u) r = kit_gelu(x);
  out[tid] = r;
}

kernel void kit_swiglu_f32(
    device const float *gate [[buffer(0)]],
    device const float *up [[buffer(1)]],
    device float *out [[buffer(2)]],
    constant uint &count [[buffer(3)]],
    uint tid [[thread_position_in_grid]]) {
  if (tid >= count) return;
  float g = gate[tid];
  out[tid] = kit_silu(g) * up[tid];
}

kernel void kit_softmax_rows(
    device const float *x [[buffer(0)]],
    device float *out [[buffer(1)]],
    constant uint &rows [[buffer(2)]],
    constant uint &cols [[buffer(3)]],
    uint row [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]],
    uint tgSize [[threads_per_threadgroup]],
    uint simdLane [[thread_index_in_simdgroup]],
    uint simdId [[simdgroup_index_in_threadgroup]]) {
  if (row >= rows) return;
  threadgroup float shared[32];
  uint off = row * cols;
  float localMax = -INFINITY;
  for (uint c = tid; c < cols; c += tgSize) {
    localMax = fmax(localMax, x[off + c]);
  }
  localMax = simd_max(localMax);
  if (simdLane == 0u) shared[simdId] = localMax;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  uint numSimds = (tgSize + 31u) / 32u;
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : -INFINITY;
    float m = simd_max(v);
    if (simdLane == 0u) shared[0] = m;
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float rowMax = shared[0];
  float localSum = 0.0f;
  for (uint c = tid; c < cols; c += tgSize) {
    float e = exp(x[off + c] - rowMax);
    out[off + c] = e;
    localSum += e;
  }
  localSum = simd_sum(localSum);
  if (simdLane == 0u) shared[simdId] = localSum;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
    float tot = simd_sum(v);
    if (simdLane == 0u) shared[0] = tot;
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float inv = 1.0f / shared[0];
  for (uint c = tid; c < cols; c += tgSize) {
    out[off + c] *= inv;
  }
}

kernel void kit_rmsnorm_rows(
    device const float *x [[buffer(0)]],
    device const float *w [[buffer(1)]],
    device float *out [[buffer(2)]],
    constant uint &rows [[buffer(3)]],
    constant uint &cols [[buffer(4)]],
    constant float &eps [[buffer(5)]],
    uint row [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]],
    uint tgSize [[threads_per_threadgroup]],
    uint simdLane [[thread_index_in_simdgroup]],
    uint simdId [[simdgroup_index_in_threadgroup]]) {
  if (row >= rows) return;
  threadgroup float shared[32];
  uint off = row * cols;
  float localSq = 0.0f;
  for (uint c = tid; c < cols; c += tgSize) {
    float v = x[off + c];
    localSq += v * v;
  }
  localSq = simd_sum(localSq);
  if (simdLane == 0u) shared[simdId] = localSq;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  uint numSimds = (tgSize + 31u) / 32u;
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
    float tot = simd_sum(v);
    if (simdLane == 0u) shared[0] = rsqrt(tot / float(cols) + eps);
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float scale = shared[0];
  for (uint c = tid; c < cols; c += tgSize) {
    out[off + c] = x[off + c] * scale * w[c];
  }
}

kernel void kit_layernorm_rows(
    device const float *x [[buffer(0)]],
    device const float *wb [[buffer(1)]],
    device float *out [[buffer(2)]],
    constant uint &rows [[buffer(3)]],
    constant uint &cols [[buffer(4)]],
    constant float &eps [[buffer(5)]],
    uint row [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]],
    uint tgSize [[threads_per_threadgroup]],
    uint simdLane [[thread_index_in_simdgroup]],
    uint simdId [[simdgroup_index_in_threadgroup]]) {
  if (row >= rows) return;
  threadgroup float shared[32];
  uint off = row * cols;
  float localSum = 0.0f;
  for (uint c = tid; c < cols; c += tgSize) localSum += x[off + c];
  localSum = simd_sum(localSum);
  if (simdLane == 0u) shared[simdId] = localSum;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  uint numSimds = (tgSize + 31u) / 32u;
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
    float tot = simd_sum(v);
    if (simdLane == 0u) shared[0] = tot / float(cols);
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float mean = shared[0];
  float localVar = 0.0f;
  for (uint c = tid; c < cols; c += tgSize) {
    float d = x[off + c] - mean;
    localVar += d * d;
  }
  localVar = simd_sum(localVar);
  if (simdLane == 0u) shared[simdId] = localVar;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
    float tot = simd_sum(v);
    if (simdLane == 0u) shared[0] = rsqrt(tot / float(cols) + eps);
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float inv = shared[0];
  for (uint c = tid; c < cols; c += tgSize) {
    out[off + c] = (x[off + c] - mean) * inv * wb[c] + wb[cols + c];
  }
}

kernel void kit_reduce_rows(
    device const float *x [[buffer(0)]],
    device float *out [[buffer(1)]],
    constant uint &op [[buffer(2)]],
    constant uint &rows [[buffer(3)]],
    constant uint &cols [[buffer(4)]],
    uint row [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]],
    uint tgSize [[threads_per_threadgroup]],
    uint simdLane [[thread_index_in_simdgroup]],
    uint simdId [[simdgroup_index_in_threadgroup]]) {
  if (row >= rows) return;
  threadgroup float shared[32];
  uint off = row * cols;
  uint numSimds = (tgSize + 31u) / 32u;
  if (op == 0u || op == 1u) {
    float acc = 0.0f;
    for (uint c = tid; c < cols; c += tgSize) acc += x[off + c];
    acc = simd_sum(acc);
    if (simdLane == 0u) shared[simdId] = acc;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    if (simdId == 0u) {
      float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
      float tot = simd_sum(v);
      if (simdLane == 0u) out[row] = (op == 1u) ? (tot / float(cols)) : tot;
    }
  } else if (op == 2u) {
    float acc = -INFINITY;
    uint undefined = 0u;
    for (uint c = tid; c < cols; c += tgSize) {
      float v = x[off + c];
      if (isnan(v)) undefined = 1u;
      else acc = fmax(acc, v);
    }
    acc = simd_max(acc);
    undefined = simd_max(undefined);
    if (simdLane == 0u) shared[simdId] = undefined != 0u ? NAN : acc;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    if (simdId == 0u) {
      float v = simdLane < numSimds ? shared[simdLane] : -INFINITY;
      uint poisoned = simd_max(isnan(v) ? 1u : 0u);
      float m = simd_max(isnan(v) ? -INFINITY : v);
      if (simdLane == 0u) out[row] = poisoned != 0u ? NAN : m;
    }
  } else if (op == 3u) {
    float acc = INFINITY;
    uint undefined = 0u;
    for (uint c = tid; c < cols; c += tgSize) {
      float v = x[off + c];
      if (isnan(v)) undefined = 1u;
      else acc = fmin(acc, v);
    }
    acc = simd_min(acc);
    undefined = simd_max(undefined);
    if (simdLane == 0u) shared[simdId] = undefined != 0u ? NAN : acc;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    if (simdId == 0u) {
      float v = simdLane < numSimds ? shared[simdLane] : INFINITY;
      uint poisoned = simd_max(isnan(v) ? 1u : 0u);
      float m = simd_min(isnan(v) ? INFINITY : v);
      if (simdLane == 0u) out[row] = poisoned != 0u ? NAN : m;
    }
  } else {
    float acc = 0.0f;
    for (uint c = tid; c < cols; c += tgSize) {
      float v = x[off + c];
      acc += v * v;
    }
    acc = simd_sum(acc);
    if (simdLane == 0u) shared[simdId] = acc;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    if (simdId == 0u) {
      float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
      float tot = simd_sum(v);
      if (simdLane == 0u) out[row] = sqrt(tot);
    }
  }
}

kernel void kit_rope_f32(
    device const float *x [[buffer(0)]],
    device float *out [[buffer(1)]],
    constant uint &seqLen [[buffer(2)]],
    constant uint &heads [[buffer(3)]],
    constant uint &headDim [[buffer(4)]],
    constant uint &posOffset [[buffer(5)]],
    constant float &theta [[buffer(6)]],
    uint tid [[thread_position_in_grid]]) {
  uint halfDim = headDim / 2u;
  uint total = seqLen * heads * halfDim;
  if (tid >= total) return;
  uint pair = tid % halfDim;
  uint tmp = tid / halfDim;
  uint h = tmp % heads;
  uint t = tmp / heads;
  float freq = pow(theta, -2.0f * float(pair) / float(headDim));
  float angle = float(t + posOffset) * freq;
  float c = cos(angle);
  float s = sin(angle);
  uint base = ((t * heads + h) * headDim) + pair;
  float x0 = x[base];
  float x1 = x[base + halfDim];
  out[base] = x0 * c - x1 * s;
  out[base + halfDim] = x0 * s + x1 * c;
}

/*
 * Online-softmax causal Grouped-Query Attention (GQA).
 * Q:   [qLen, numHeads, headDim]
 * K,V: [kvLen, numKvHeads, headDim] packed consecutively in kvBuffer (K then V)
 * Out: [qLen, numHeads, headDim]
 * One thread per (queryPos, head, dim) element for coalesced memory access and zero scratch memory.
 */
kernel void kit_sdpa_causal_f32(
    device const float *q [[buffer(0)]],
    device const float *kv [[buffer(1)]],
    device float *out [[buffer(2)]],
    constant uint &qLen [[buffer(3)]],
    constant uint &kvLen [[buffer(4)]],
    constant uint &numHeads [[buffer(5)]],
    constant uint &numKvHeads [[buffer(6)]],
    constant uint &headDim [[buffer(7)]],
    constant uint &pastLen [[buffer(8)]],
    constant uint &causal [[buffer(9)]],
    uint tid [[thread_position_in_grid]]) {
  uint total = qLen * numHeads * headDim;
  if (tid >= total) return;
  uint d = tid % headDim;
  uint tmp = tid / headDim;
  uint h = tmp % numHeads;
  uint qi = tmp / numHeads;
  uint groupSize = numHeads / numKvHeads;
  uint kvh = h / groupSize;
  uint qBase = (qi * numHeads + h) * headDim;
  uint vOffset = kvLen * numKvHeads * headDim;
  float scale = rsqrt(float(headDim));
  uint maxK = causal != 0u ? min(kvLen, pastLen + qi + 1u) : kvLen;

  float runMax = -INFINITY;
  float runSum = 0.0f;
  float acc = 0.0f;

  for (uint ki = 0u; ki < maxK; ++ki) {
    uint kBase = (ki * numKvHeads + kvh) * headDim;
    float dot = 0.0f;
    for (uint j = 0u; j < headDim; ++j) {
      dot += q[qBase + j] * kv[kBase + j];
    }
    float score = dot * scale;
    float nextMax = fmax(runMax, score);
    float alpha = exp(runMax - nextMax);
    float weight = exp(score - nextMax);
    acc = acc * alpha + weight * kv[vOffset + kBase + d];
    runSum = runSum * alpha + weight;
    runMax = nextMax;
  }

  out[qBase + d] = runSum > 0.0f ? (acc / runSum) : 0.0f;
}

kernel void kit_add_f16(
    device const half *a [[buffer(0)]],
    device const half *b [[buffer(1)]],
    device half *out [[buffer(2)]],
    constant uint &count [[buffer(3)]],
    uint tid [[thread_position_in_grid]]) {
  if (tid >= count) return;
  out[tid] = half(float(a[tid]) + float(b[tid]));
}

kernel void kit_add_bias_f16(
    device const half *x [[buffer(0)]],
    device const half *bias [[buffer(1)]],
    device half *out [[buffer(2)]],
    constant uint *dims [[buffer(3)]],
    uint2 at [[thread_position_in_grid]]) {
  uint idx = at.y * dims[1] + at.x;
  out[idx] = half(float(x[idx]) + float(bias[at.x]));
}

kernel void kit_swiglu_f16(
    device const half *gate [[buffer(0)]],
    device const half *up [[buffer(1)]],
    device half *out [[buffer(2)]],
    constant uint &count [[buffer(3)]],
    uint tid [[thread_position_in_grid]]) {
  if (tid >= count) return;
  float g = float(gate[tid]);
  out[tid] = half(kit_silu(g) * float(up[tid]));
}

kernel void kit_rmsnorm_f16(
    device const half *x [[buffer(0)]],
    device const half *w [[buffer(1)]],
    device half *out [[buffer(2)]],
    constant uint &rows [[buffer(3)]],
    constant uint &cols [[buffer(4)]],
    constant uint &rowStride [[buffer(5)]],
    constant float &eps [[buffer(6)]],
    uint row [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]],
    uint tgSize [[threads_per_threadgroup]],
    uint simdLane [[thread_index_in_simdgroup]],
    uint simdId [[simdgroup_index_in_threadgroup]]) {
  if (row >= rows) return;
  threadgroup float shared[32];
  uint off = row * rowStride;
  float localSq = 0.0f;
  for (uint c = tid; c < cols; c += tgSize) {
    float v = float(x[off + c]);
    localSq += v * v;
  }
  localSq = simd_sum(localSq);
  if (simdLane == 0u) shared[simdId] = localSq;
  threadgroup_barrier(mem_flags::mem_threadgroup);
  uint numSimds = (tgSize + 31u) / 32u;
  if (simdId == 0u) {
    float v = simdLane < numSimds ? shared[simdLane] : 0.0f;
    float tot = simd_sum(v);
    if (simdLane == 0u) shared[0] = rsqrt(tot / float(cols) + eps);
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  float scale = shared[0];
  for (uint c = tid; c < cols; c += tgSize) {
    out[off + c] = half(float(x[off + c]) * scale * float(w[c]));
  }
}

/* Rotary positions on half rows of [rows, heads * headDim], pairing element i with i + headDim / 2. */
kernel void kit_rope_f16(
    device const half *x [[buffer(0)]],
    device half *out [[buffer(1)]],
    constant uint *dims [[buffer(2)]],
    constant float *reals [[buffer(3)]],
    uint3 at [[thread_position_in_grid]]) {
  uint headDim = dims[0];
  uint base = at.z * dims[1] + at.y * headDim + at.x;
  uint halfDim = headDim / 2u;
  float angle = float(at.z + dims[2]) * pow(reals[0], -2.0f * float(at.x) / float(headDim));
  float c = cos(angle);
  float s = sin(angle);
  float x0 = float(x[base]);
  float x1 = float(x[base + halfDim]);
  out[base] = half(x0 * c - x1 * s);
  out[base + halfDim] = half(x0 * s + x1 * c);
}

constant uint KIT_MAX_PARTS = 8u;
constant uint KIT_MAX_HEAD_DIM = 256u;

/*
 * Causal grouped-query attention, one threadgroup per query row and head. Each SIMD group keeps a running
 * softmax over its share of the keys, and the first group merges the shares, so a key is scored once per head.
 */
kernel void kit_attend_f16(
    device const half *q [[buffer(0)]],
    device const half *keys [[buffer(1)]],
    device const half *values [[buffer(2)]],
    device half *out [[buffer(3)]],
    constant uint *dims [[buffer(4)]],
    uint2 group [[threadgroup_position_in_grid]],
    uint part [[simdgroup_index_in_threadgroup]],
    uint parts [[simdgroups_per_threadgroup]],
    uint lane [[thread_index_in_simdgroup]],
    uint lanes [[threads_per_simdgroup]]) {
  threadgroup float peaks[KIT_MAX_PARTS];
  threadgroup float totals[KIT_MAX_PARTS];
  threadgroup float shares[KIT_MAX_PARTS * KIT_MAX_HEAD_DIM];

  uint headDim = dims[0];
  uint kvStride = dims[2];
  uint visible = min(dims[3], dims[4] + group.y + 1u);
  device const half *query = q + group.y * dims[1] + group.x * headDim;
  uint kvBase = (group.x / dims[5]) * headDim;
  float scale = rsqrt(float(headDim));
  float peak = -INFINITY;
  float total = 0.0f;
  threadgroup float *share = shares + part * KIT_MAX_HEAD_DIM;

  for (uint d = lane; d < headDim; d += lanes) share[d] = 0.0f;

  for (uint i = part; i < visible; i += parts) {
    device const half *key = keys + i * kvStride + kvBase;
    device const half *value = values + i * kvStride + kvBase;
    float partial = 0.0f;
    for (uint d = lane; d < headDim; d += lanes) partial += float(query[d]) * float(key[d]);
    float score = simd_sum(partial) * scale;
    float next = max(peak, score);
    float keep = exp(peak - next);
    float weight = exp(score - next);
    total = total * keep + weight;
    peak = next;
    for (uint d = lane; d < headDim; d += lanes) share[d] = share[d] * keep + weight * float(value[d]);
  }

  if (lane == 0u) {
    peaks[part] = peak;
    totals[part] = total;
  }
  threadgroup_barrier(mem_flags::mem_threadgroup);
  if (part != 0u) return;

  float top = -INFINITY;
  for (uint p = 0u; p < parts; ++p) top = max(top, peaks[p]);
  float sum = 0.0f;
  for (uint p = 0u; p < parts; ++p) sum += totals[p] * exp(peaks[p] - top);
  device half *target = out + group.y * dims[1] + group.x * headDim;
  for (uint d = lane; d < headDim; d += lanes) {
    float acc = 0.0f;
    for (uint p = 0u; p < parts; ++p) acc += shares[p * KIT_MAX_HEAD_DIM + d] * exp(peaks[p] - top);
    target[d] = half(acc / sum);
  }
}
