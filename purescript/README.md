# aoc2026 (PureScript via gopurs)

gopurs has no Windows support, so builds run inside WSL (Ubuntu), which needs Go 1.27+, gopurs
1.1.2, and Node (for spago). The result can still be a native Windows exe.

## Setup (Windows, once and after every `npm install`)

```powershell
npm install
./fix-purs-shim.ps1   # spago can't spawn npm's purs.cmd shim; see the script's header
```

## Build (WSL)

```bash
./build.sh fetch   # after changing dependencies in spago.yaml
./build.sh exe     # -> aoc2026.exe (cross-compiled for Windows)
./build.sh test    # spec suite
./build.sh linux   # -> aoc2026 (run from WSL)
```

spago only fetches packages; gopurs compiles from `spago.yaml`/`spago.lock` with its own frontend
and owns `output/`. The editor (`.zed/settings.json`) typechecks with `purs` into `output-ide/`.

Every library with JS FFI is overridden with its `gopurs-*` Go port in `spago.yaml`, pinned to
the revisions in gopurs's `bootstrap-sources.json` for the installed gopurs version. Your own FFI
is a `.go` file beside the `.purs` module; no `.js` file is needed.
