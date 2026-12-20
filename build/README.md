# Building the engine

The page (`index.html`) is a front end. The game itself is the RSDKv5 engine plus the Sonic Mania decompilation compiled to
WebAssembly, one build per version, because Mania and Mania Plus are separate compile-time configurations:

| File | Build options |
|---|---|
| `engine/rsdkv5-mania.js/.wasm` | `RETRO_DISABLE_PLUS=on`, `MANIA_PRE_PLUS=on` |
| `engine/rsdkv5-plus.js/.wasm`  | `RETRO_DISABLE_PLUS=off` |

Both read the same `Data.rsdk` (Mania Plus data also runs the original-release build).

## Build
Locally (emsdk activated): `bash build/build-engine.sh mania && bash build/build-engine.sh plus`
In the cloud: push this folder to GitHub, run the **Build engine** workflow, download the artifacts into `engine/`.

**This has not been run.** The environment this project was created in had no compiler and no network, so the script is a
best effort from the decompilations' documented CMake options and the community WebASM branch of RSDKv5. Expect to tweak
`RSDK_BRANCH`, `EXTRA_CMAKE` or `EXTRA_LDFLAGS` (for example `-sASYNCIFY`) on the first run.

## What the page expects from the engine
* `createRSDKMania` / `createRSDKPlus` factory (`MODULARIZE`), exporting `FS`, `IDBFS`, `callMain`.
* It runs with `/game` as the working directory: `Data.rsdk`, `Settings.ini`, `mods/`, and save files (`*.bin`) live there.
* The canvas is `#canvas`; the engine should render to it with SDL2/WebGL and read the keyboard from the page.
* Optional: call `onRSDKExit` (or `quit`) when the game exits; the page then reloads.

## Mods
Everything the RSDKv5 mod loader does with data works unchanged: `mods/<folder>/mod.ini`, `Data/` overrides, `modSettings.ini`,
`mods/modconfig.ini` (the page writes it from your load order). Native-code mods (`.dll`/`.so`) cannot run in a browser and are
kept off. WebAssembly logic mods are only recognised if you build the engine with dynamic linking (`-sMAIN_MODULE=2`
and export `loadDynamicLibrary`); that path is untested.
