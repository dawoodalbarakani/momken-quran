# Momken Quran

**مصحف ممكن** — an Arabic-first Flutter Mushaf reader for the Hafs Madinah Mushaf (KFGQPC 1441 AH), powered by the official Quran.ws QVP engine.

## Approved product decisions
- Android, iOS, Web, Windows, macOS and Linux.
- Hafs 'an Asim; KFGQPC Madinah Mushaf, 1441 AH.
- Official `qvp_flutter 1.0.2`, pinned exactly.
- Immutable page-data release `v1.1.0`, edition `hafs-kfgqpc-1441`, QVP format 2.
- Tajweed scheme release `v0.6.0`, Dar al-Maʿrifa edition.
- Native mobile/desktop full-pack download and local offline page storage; Web uses its separate CDN strategy.
- Bundled Hafs text/search via `quran_text 0.1.0`.

## Current implementation
- Quran.ws QVP 1.0.2 native FFI / WebAssembly engine.
- Vector Mushaf page rendering and RTL navigation across 604 pages.
- Native mobile/desktop: download the full GitHub release archive on first use, verify its pinned SHA-256 and every `VERSION.json` file digest, then activate the local pack atomically. No runtime `cdn.quran.ws` requests on these platforms.
- Web: verify and load the atlas/page assets from the immutable Quran.ws CDN manifest.
- Exact word hit testing, word and ayah identification, word/ayah highlighting.
- Short tap toggles reader controls; long press identifies and highlights one word and opens its detail sheet. Pointer movement cancels the long-press action.
- All 604 edition-matched QVL letter layers from the pinned native archive, exact letter hit-testing and Dar al-Maʿrifa tajweed coloring, with per-file SHA-256 verification.
- Arabic RTL, responsive page stage, persistent app theme modes and a synchronized QVP page palette (automatic, light, dark and warm paper), loading and retry states.
- Tap-to-reveal reader chrome with automatic four-second inactivity hiding; Quran page remains full-screen when controls are hidden.
- Dedicated settings and local-search screens, a right-side navigation panel for 114 surahs, 30 juz and direct page jumps (including Arabic-Indic numerals), today-reading sheet, and Mushaf-style five-item bottom navigation.
- Local reading library for verse favorites, bookmarks and personal notes, persisted on-device; library lists support navigation back to the saved page, note editing and deletion.
- Last reading page is restored on the next launch; reading position is stored locally and constrained to the 604-page Mushaf.
- Local khatma plans support 30, 45 and 60 days; unique pages opened during the plan contribute to completion progress.
- Daily reading history records unique opened pages per calendar day and displays the latest seven days on the khatma screen; these are open events, not proof of full-page reading.
- Word, ayah and exact-letter bottom sheets for QVP hit-test results.
- Nine bundled offline SQLite research databases: word lemma/root/stem, ayah lemma/root/stem, similar ayahs, themes and topics. The read-only data repository installs database copies into app-private storage on demand and refreshes them when bundled asset hashes change.
- Long-press word details now resolve the exact word location to verified lemma, root and stem records; the same sheet surfaces ayah morphology, similar-ayah matches, thematic ranges and topic classifications. QVP remains the only source for Quran text and rendering.
- Quran Engine memorisation mode: hide or block the selected ayah or the full page, reveal the next masked word, hide the previous word again, and clear the mask.
- Progressive page recall: the engine dims the page and reveals a configurable two-word window, with a slider to move through the reveal steps.
- Initial online surah playback through `just_audio 0.10.6` and the official MP3Quran v4 API, using a Hafs an Asim murattal recording; playback state, buffering, seeking and API errors are surfaced in an Arabic RTL bottom sheet.
- Memorisation overlays are page-scoped and reset when the reader navigates to another page; the canonical Quran text and page data remain unchanged.

- QVP-native ornament dressing: the Hafs 1441 ayah medallions, surah headers, page frames, margin frames and decorated opening pages are applied from the pinned QVO set; the same QVO medallion dresses ayah passage previews. Dark palette follows the same persisted QVP page appearance setting.

## Engine and data compatibility
The engine and page data are independently versioned. This app pins:
- Engine package: `qvp_flutter 1.0.2`.
- Page data: `qvp/v1.1.0/hafs-kfgqpc-1441`.
- Tajweed scheme: `tajweed/v0.6.0/hafs-kfgqpc-1441/dar-al-maarifa.qtd`.

The 1.0 engine requires QVP format 2. It reads the word text, signs and search form directly from each page; the old `NNN.words.json` sidecars and format-1 checks are removed. Each requested `.qvp` and atlas asset, and each available `.qvl` layer, is verified against the immutable edition manifest before decoding or attaching. The edition-specific QTD tajweed file is verified against its own versioned manifest and its embedded Mushaf id before loading. Tajweed is applied only after the page's matching letter layer has attached successfully.

The 1.0.1 pub package ships its matching JS and WASM assets. CI and Docker verify those assets instead of downloading an older engine build into the package cache.

Native page data is pinned to the GitHub release `data-v1.1.0`, asset `quran-engine-pages-hafs-kfgqpc-1441.tar.gz` (54,040,091 bytes; SHA-256 `dd3a2aabd2b5396257ae7bc8992a5d1db02ffebd83c7a862b6adfe940c4556e3`). The app validates the archive and every file listed in `VERSION.json`, stages extraction, and only then activates the local pack. First run requires a connection and temporary storage; later launches use local files.

`quran_text: ^0.1.0` supplies bundled Hafs text for local ayah lookup and search on native platforms. The native Dar al-Maʿrifa QTD scheme is prepared at build time from the pinned Quran.ws npm package and verified before loading. The pinned native `data-v1.1.0` archive contains 604 QVL layers and the redistributable QVO ornament set plus Hafs 1441 opening frames. Native installation verifies every file digest, and the reader attaches each matching page layer before enabling letter-aware features. Web remains on the CDN manifest path and must not be described as having the native full QVL pack unless its manifest declares those assets. Web continues to use the CDN for page data because the full release bundle is Brotli-compressed and not directly decodable by browser APIs.

## Quran research data

The nine SQLite files under `assets/databases/` are bundled for offline lookup. Their local provenance and licensing discrepancies remain documented in `assets/databases/SOURCE-REGISTRY.md`; integration was explicitly authorized by the owner while licensing review is deferred. The app opens these files read-only and does not alter their source records.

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
python3 tool/prepare_qvp_tajweed_asset.py
flutter analyze
flutter test
flutter build web --wasm
```

## Status
The QVP 1.0.2 integration is under CI verification. A successful build does not prove runtime CDN reachability or visual correctness; Android and browser runtime checks and printed-Mushaf comparison remain release gates. Native full-pack offline storage, local text search, reading-library persistence, last-page restoration, khatma plans and daily reading history are implemented on this branch; web remains CDN-backed. Basic surah audio playback is implemented; reciter selection, repeat controls, background playback and verified ayah/word synchronization remain separate work. Tafsir remains separate work. Runtime verification on real Android/desktop devices and printed-Mushaf comparison are still required.

## Licensing
Engine code, page data, KFGQPC artwork, tajweed schemes, fonts and the application each retain their own notices and terms. Review upstream notices before redistribution.
