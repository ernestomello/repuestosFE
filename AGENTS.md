# AGENTS.md

Uruguayan spare-parts POS with electronic invoicing ("FE" = DGI CFE). Language is **Spanish**; write messages/comments in Spanish.

## Stack
- **Harbour** (xBase/Clipper) `.prg` + **HMG 3.0.35** GUI. Not a modern web/Node project.
- Data is **MySQL** (`comercio_fe`), plus legacy DBF reads.
- FE = Uruguayan electronic invoicing: hand-built XML, wrapped in SOAP, sent via **libcurl** (`hbcurl`/`mxml` libs in `GRepuestos.hbc`).

## Build
- Installed HMG toolchain is required at exact path: `C:\hmg.3.0.35\build.bat` (not present in this repo; build cannot run without it).
- Build via wrapper: `_CompileReport.Bat <GRepuestos.hbp>`.
- `GRepuestos.hbp` lists every `.prg` to compile. **Add new `.prg` files here** or they won't be built.
- **No test framework / lint / CI.** "Verification" = compiling and running manually.

## Code architecture
- Entry point: `menu.prg` `Function main()`.
- `Factura.Prg` is essentially empty; real invoice logic is in `factcliente.Prg` and `facturacion_electronica.Prg`.
- App state lives in `Public` globals (e.g. `oServer` = MySQL connection). Shared mutable globals, not DI/state containers.
- Runtime config from `GRepuestos.ini` via `PARAMETROini()` (in `Funciones_Generales.Prg`). Note: plaintext MySQL credentials in the INI, and a hardcoded `C:\dm\nuevo` path in `menu.prg`.
- Locale: `ESWIN` codepage, Spanish, DD/MM/YY date.

## Gotchas (easy to trip on)
- **Ignore the `.c` files in the repo root.** They are stale Harbour-generated C from old `.prg` sources (Harbour 2.0.0, path `C:/DesarrollosLidei/daniel/`), accidentally committed. `hbmk2` regenerates `.c` from `.prg` at build time; they are not compiled and are unrelated to the actual current build. Never edit them.
- `.Fmg` files are the **form/GUI definitions** (HMG Form Designer). `.Prg` files hold the business logic and do `load window <name>` to instantiate the form. `.Fmg` and its `.Prg` share a base name (case-insensitive; e.g. `articulo.Fmg` vs `articulos.Prg`).
- Filenames are case-insensitive; mixed `.Prg`/`.prg` casing in `.hbp` is normal.
