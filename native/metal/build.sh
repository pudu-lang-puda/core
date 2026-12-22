#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${SCRIPT_DIR}/libkit_metal.dylib"
METALLIB="${SCRIPT_DIR}/kit_kernels.metallib"
AIR="${SCRIPT_DIR}/kit_kernels.air"

if xcrun -sdk macosx metal --version >/dev/null 2>&1; then
  xcrun -sdk macosx metal -O2 -fno-fast-math -c "${SCRIPT_DIR}/kernels.metal" -o "${AIR}"
  xcrun -sdk macosx metallib "${AIR}" -o "${METALLIB}"
  rm -f "${AIR}"
  echo "Built ${METALLIB}"
fi

clang -O3 -shared -fPIC -fobjc-arc \
  -DKIT_METAL_DIR="\"${SCRIPT_DIR}\"" \
  -framework Metal \
  -framework MetalPerformanceShaders \
  -framework Accelerate \
  -framework Foundation \
  "${SCRIPT_DIR}/kit_metal.m" \
  -o "${OUT}"

echo "Built ${OUT}"
