# Momken Quran

**مصحف ممكن** — an Arabic-first Flutter Mushaf reader for the Hafs Madinah Mushaf (KFGQPC 1441 AH), powered by the official Quran.ws QVP engine.

## Approved product decisions
- Android, iOS, Web, Windows, macOS and Linux.
- Hafs 'an Asim; KFGQPC Madinah Mushaf, 1441 AH.
- Official `qvp_flutter 1.0.1`, pinned exactly.
- Immutable page-data release `v1.1.0`, edition `hafs-kfgqpc-1441`, QVP format 2.
- Tajweed scheme release `v0.6.0`, Dar al-Maʿrifa edition.
- Native mobile/desktop full-pack download and local offline page storage; Web uses its separate CDN strategy.
- Bundled Hafs text/search via `quran_text 0.1.0`.

## Current implementation
- Quran.ws QVP 1.0.1 native FFI / WebAssembly engine.
- Vector Mushaf page rendering and RTL navigation across 604 pages.
- Native mobile/desktop: download the full GitHub release archive on first use, verify its pinned SHA-256 and every `VERSION.json` file digest, then activate the local pack atomically. No runtime `cdn.quran.ws` requests on these platforms.
- Web: verify and load the atlas/page assets from the immutable Quran.ws CDN manifest.
- Exact word hit testing, word and ayah identification, word/ayah highlighting.
- Long-press range selection and selection text with citation.
- Optional QVL letter layers, exact letter taps and Dar al-Maʿrifa tajweed coloring, with QTD manifest SHA-256 verification.
- Arabic RTL, responsive page stage, light/dark themes, loading and retry states.

## Engine and data compatibility
The engine and page data are independently versioned. This app pins:
- Engine package: `qvp_flutter 1.0.1`.
- Page data: `qvp/v1.1.0/hafs-kfgqpc-1441`.
- Tajweed scheme: `tajweed/v0.6.0/hafs-kfgqpc-1441/dar-al-maarifa.qtd`.

The 1.0 engine requires QVP format 2. It reads the word text, signs and search form directly from each page; the old `NNN.words.json` sidecars and format-1 checks are removed. Each requested `.qvp` and atlas asset, and each available `.qvl` layer, is verified against the immutable edition manifest before decoding or attaching. The edition-specific QTD tajweed file is verified against its own versioned manifest and its embedded Mushaf id before loading. Tajweed is applied only after the page's matching letter layer has attached successfully.

The 1.0.1 pub package ships its matching JS and WASM assets. CI and Docker verify those assets instead of downloading an older engine build into the package cache.

## Text integrity and interpretation
- Never synthesize, normalize, silently correct or retype Quranic text.
- Use `wordTextStandard` for labels and copied text; the engine's `word.text` is font-encoded and is not a general-purpose label string.
- Tafsir is not part of the QVP renderer. It requires a separately sourced, licensed and versioned tafsir dataset/API and is not represented as available in this engine milestone.
- Verify rendered pages against an authorised printed Mushaf before release.

## Development

Requires Flutter 3.44+ and Dart 3.12+ (CI follows the latest stable Flutter release).

```bash
bash tool/bootstrap_platforms.sh
flutter pub get
bash tool/prepare_qvp_web_engine.sh
flutter analyze
flutter test
flutter build web --wasm
```

## Status
The QVP 1.0.1 integration is under CI verification. A successful build does not prove runtime CDN reachability or visual correctness; Android and browser runtime checks and printed-Mushaf comparison remain release gates. Durable offline storage, full-pack downloads, audio and tafsir remain separate work.

## Licensing
Engine code, page data, KFGQPC artwork, tajweed schemes, fonts and the application each retain their own notices and terms. Review upstream notices before redistribution.
