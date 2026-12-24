# GedcomLexer (macOS)

macOS port of **GedcomLexer** by Stanley Mitchell (<http://www.genapps.net>,
GPL v2) for Nextpad++: view and edit GEDCOM genealogy files (`.ged`) with
syntax highlighting of level, xref id, tag, pointer, value and escape tokens,
grammar-error highlighting, and record folding (outline mode) — the
strongest-demand lexer of the Windows plugin set (~130k downloads).

The lexer is registered by the HOST: Nextpad++ **1.1.5+** probes the dylib's
Lexilla exports and reads `plugins/Config/GedcomLexer.xml`. Styles are edited
in **Settings → Style Configurator → GEDCOM**.

**Requires Nextpad++ 1.1.5 or newer** (external-lexer support; no degraded
mode — the catalog entry is npp-min 1.1.5).

## Port notes

- `src/Lexer.cpp` (the GEDCOM state machine, folding, grammar errors) is
  upstream code compiled against the host's Scintilla/Lexilla headers and
  lexlib sources (the Windows build vendored its own Scintilla copy — dropped
  to avoid ABI drift; the `ILexer5` crosses the dylib boundary into the host).
- The Windows config machinery (embedded default XML written on first run,
  `.last` backup merge behind `#if 0`, repair MessageBoxes, tinyxml) collapses
  to a shipped `Config/GedcomLexer.xml` re-copied only when missing, so Style
  Configurator edits survive.
- The Win32 About dialog is an `NSAlert`; `DebugTrace` is a no-op.

## Install layout

```
GedcomLexer/GedcomLexer.dylib
GedcomLexer/resources/GedcomLexer.xml
Config/GedcomLexer.xml         ← load-bearing: the host refuses a lexer
                                  plugin whose Config XML is missing
```

## Build

```sh
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j8
cmake --install build
```
