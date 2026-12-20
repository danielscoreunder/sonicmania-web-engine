# Sonic Mania – Web

Front end for a browser port of the Sonic Mania decompilation, in the design of the Sonic 2 web port.

* Toggle **Mania / Mania Plus** (the logo changes). Each version has its own engine build, mod load order and save slots.
* Bring your own `Data.rsdk`. Mania and Mania Plus data are recognised by reading the file's header.
* Mods: zip / folder / link install, drag and drop, priority order, per-version load orders and named profiles, search,
  details with file counts, overlap detection, native-code warnings, `mod.ini` and `modSettings.ini` editors, export.
* Save slots with automatic backups, file manager, touch controls, screenshots.

Serve the folder over http(s) (IndexedDB needs it): `python3 -m http.server`.
**Play needs the engine files in `engine/`; see `build/README.md`.**
