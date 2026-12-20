#!/usr/bin/env bash
# Builds one engine variant (mania | plus) for the browser with Emscripten and copies it into ../engine.
#
# STATUS: written from the public build options of the RSDKv5 / Sonic Mania decompilations. It has NOT been run
# (the sandbox this project was made in has no compiler or network). The Emscripten branch of RSDKv5 is a community
# work in progress, so expect to adjust option names or link flags the first time. Everything is overridable below.
#
# Needs: emsdk activated (emcc/emcmake on PATH), git, cmake.
set -euo pipefail
V="${1:?usage: build-engine.sh mania|plus}"
HERE="$(cd "$(dirname "$0")" && pwd)"; WORK="${WORK:-$HERE/work}"; OUT="$HERE/../engine"
RSDK_REPO="${RSDK_REPO:-https://github.com/heyjoeway/RSDKv5-Decompilation}"   # the WebASM port of RSDKv5
RSDK_BRANCH="${RSDK_BRANCH:-emscripten}"
MANIA_REPO="${MANIA_REPO:-https://github.com/RSDKModding/Sonic-Mania-Decompilation}"
MANIA_REF="${MANIA_REF:-master}"
EXTRA_CMAKE="${EXTRA_CMAKE:-}"            # for example: -DWITH_RSDK=on if the option is named differently in your checkout
EXTRA_LDFLAGS="${EXTRA_LDFLAGS:-}"        # for example: -sASYNCIFY if the branch still uses a blocking main loop

case "$V" in
  mania) PLUS="-DRETRO_DISABLE_PLUS=on  -DMANIA_PRE_PLUS=on";  EXPORT=createRSDKMania ;;   # original release, no Plus content
  plus)  PLUS="-DRETRO_DISABLE_PLUS=off -DMANIA_PRE_PLUS=off"; EXPORT=createRSDKPlus  ;;   # Mania Plus
  *) echo "variant must be mania or plus"; exit 1 ;;
esac

mkdir -p "$WORK" "$OUT"; cd "$WORK"
echo "== RSDKv5 source: $RSDK_REPO ($RSDK_BRANCH)"
if ! git ls-remote --exit-code "$RSDK_REPO" >/dev/null 2>&1; then
  echo "ERROR: cannot reach $RSDK_REPO (does the repository exist and is it public?)"; exit 1; fi
echo "Branches available there:"; git ls-remote --heads "$RSDK_REPO" | sed 's|.*refs/heads/|  |'
if ! git ls-remote --exit-code --heads "$RSDK_REPO" "$RSDK_BRANCH" >/dev/null 2>&1; then
  echo "ERROR: branch '$RSDK_BRANCH' not found. Re-run with RSDK_BRANCH=<one of the branches above>."; exit 1; fi
[ -d RSDKv5 ] || git clone --recursive --branch "$RSDK_BRANCH" "$RSDK_REPO" RSDKv5
echo "== Mania source: $MANIA_REPO"
[ -d Mania ]  || git clone --recursive "$MANIA_REPO" Mania
(cd Mania && git checkout "$MANIA_REF" >/dev/null 2>&1 || true)
# build RSDKv5 from the WebASM branch with Mania linked in statically
rm -rf Mania/dependencies/RSDKv5 && ln -s "$WORK/RSDKv5" Mania/dependencies/RSDKv5

# These are the exports index.html needs: FS + IDBFS (persistent files), callMain (start), a per-variant factory name.
LD="-sMODULARIZE=1 -sEXPORT_NAME=$EXPORT -sFORCE_FILESYSTEM=1 -lidbfs.js \
 -sEXPORTED_RUNTIME_METHODS=FS,IDBFS,callMain,ENV -sINVOKE_RUN=0 -sEXIT_RUNTIME=0 \
 -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=268435456 -sMAXIMUM_MEMORY=2147483648 $EXTRA_LDFLAGS"

emcmake cmake -S Mania -B "build-$V" -DCMAKE_BUILD_TYPE=Release -DWITH_RSDK=on -DGAME_STATIC=on $PLUS $EXTRA_CMAKE \
  -DCMAKE_EXE_LINKER_FLAGS="$LD"
cmake --build "build-$V" --parallel

JS="$(find "build-$V" -name '*.js' -newer Mania/CMakeLists.txt | head -n1)"; WASM="${JS%.js}.wasm"
[ -f "$JS" ] && [ -f "$WASM" ] || { echo "Could not find the built .js/.wasm under build-$V"; exit 1; }
cp "$WASM" "$OUT/rsdkv5-$V.wasm"; sed "s/$(basename "$WASM")/rsdkv5-$V.wasm/g" "$JS" > "$OUT/rsdkv5-$V.js"
echo "Wrote $OUT/rsdkv5-$V.js and .wasm"
