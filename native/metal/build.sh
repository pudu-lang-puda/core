#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${SCRIPT_DIR}/libkit_metal.dylib"

clang -O3 -shared -fPIC -fobjc-arc \
  -framework Metal \
  -framework MetalPerformanceShaders \
  -framework Accelerate \
  -framework Foundation \
  "${SCRIPT_DIR}/kit_metal.m" \
  -o "${OUT}"

echo "Built ${OUT}"
