#!/usr/bin/env bash
# Compiles Edge.pudu to the WebAssembly module the edge host runs: .build/edge.wasm.
#
# The compiler emits C11 and hands it to the system C compiler. A stand-in for that compiler,
# first on PATH, keeps a copy of the emitted file; the copy is then built for wasm32 against the
# small runtime beside this script.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
site="$(dirname "$here")"
out="$site/.build"
llvm="${LLVM_BIN:-/opt/homebrew/opt/llvm@17/bin}"
clang="$llvm/clang"
linker="$llvm/wasm-ld"

for tool in "$clang" "$linker"; do
  [ -x "$tool" ] || { echo "edge/build.sh: $tool is missing; set LLVM_BIN to a folder with clang and wasm-ld" >&2; exit 1; }
done

mkdir -p "$out/bin"
native="$(command -v cc)"
[ "$native" != "$out/bin/cc" ] || { echo "edge/build.sh: run without $out/bin on PATH" >&2; exit 1; }

for name in cc clang gcc; do
  cat > "$out/bin/$name" <<SHIM
#!/usr/bin/env bash
for given in "\$@"; do case "\$given" in *.c) cp "\$given" "$out/edge.c" ;; esac; done
exec "$native" "\$@"
SHIM
  chmod +x "$out/bin/$name"
done

rm -f "$out/edge.c"
cd "$site"
# Kept products would skip the C compiler, and with it the copy.
PUDU_CACHE=off PATH="$out/bin:$PATH" pudu build Edge.pudu --native -o "$out/edge"
[ -f "$out/edge.c" ] || { echo "edge/build.sh: the compiler handed over no C source" >&2; exit 1; }

flags=(--target=wasm32-unknown-unknown -std=c11 -O3 -flto -mbulk-memory -msimd128 -isystem "$here/libc" -fno-builtin-malloc)
"$clang" "${flags[@]}" -w -c "$out/edge.c" -o "$out/edge.o"
"$clang" "${flags[@]}" -Wall -Wextra -Werror -c "$here/runtime.c" -o "$out/runtime.o"
"$linker" --no-entry --gc-sections --strip-all -z stack-size=1048576 "$out/edge.o" "$out/runtime.o" -o "$out/edge.wasm"

echo "built .build/edge.wasm ($(wc -c < "$out/edge.wasm" | tr -d ' ') bytes)"
