# Implementation Roadmap

## Phase 0 — Baseline
- [x] Public Flutter repository, CI workflow and platform scaffolding.
- [x] Quran.ws QVP engine integration baseline.
- [x] Manifest integrity contract and Quran text provenance policy.

## Phase 1 — Quran.ws QVP 1.0 integration
- [x] Upgrade to the official qvp_flutter 1.0.2 package.
- [x] Pin QVP data release v1.1.0 for hafs-kfgqpc-1441.
- [x] Migrate to QVP format 2 and remove legacy words sidecars.
- [x] Verify page/atlas/letter bytes by manifest SHA-256 and byte length.
- [x] Attach published QVL layers when present and load the edition-matched Dar al-Maʿrifa QTD scheme with manifest integrity verification.
- [x] Persist and wire the Flutter-exposed QVP reader settings; cover settings serialization, clamping and invalid values with unit tests.
- [x] Wire word taps, ayah highlighting, range selection and citation text.
- [ ] Run Flutter analyze/tests and all CI build targets on this branch.
- [ ] Verify Android native FFI and Web WASM at runtime.
- [ ] Compare representative pages and tajweed output against authorised print references.

## Phase 2 — Offline data
- [x] Native mobile/desktop first-run full-pack download from the canonical GitHub release.
- [x] Verify pinned archive SHA-256 and every file digest in `VERSION.json`.
- [x] Stage extraction and atomically activate the versioned local page pack.
- [x] Load native pages and atlas from local files without CDN requests.
- [x] Bundle the native QTD scheme and verify it before engine loading.
- [x] Integrate `quran_text: ^0.1.0` for bundled Hafs text and local search.
- [ ] Add resumable downloads and explicit storage-management UI.
- [x] Verify and require all 604 matching QVL layers from the pinned native data-v1.1.0 archive; attach each page's layer before letter-aware features.
- [ ] Verify offline restart on physical Android and desktop devices.
- [ ] Implement Web Cache API / IndexedDB; web remains CDN-backed in this phase.

## Phase 3 — Reader navigation and local state
- [ ] Surah list, juz, hizb and rubʿ navigation from the QVP atlas.
- [ ] SQLite adapters and migrations.
- [ ] Bookmarks, last-read position, history and preferences.

## Phase 4 — Tafsir and study sources
- [ ] Select a trusted, licensed tafsir corpus and verify its provenance.
- [ ] Define surah/ayah identifiers and data-version compatibility.
- [ ] Build local tafsir storage and ayah-linked reader panel.
- [ ] Add translations with independent source attribution and language selection.

## Phase 5 — Search, recitation and accessibility
- [ ] Cross-page search using QVP search and atlas metadata.
- [ ] Audio recitation providers and ayah/word synchronization.
- [x] QVP passage preview for a selected ayah, including cross-page fragments (physical Android rendering verification remains pending).
- [x] Tajweed legend from the loaded QTD scheme in reader settings.
- [ ] Add QVP exact letter hit-testing and a letter detail panel using the now-available matching QVL layer on every native page; preserve the approved long-press word action.
- [ ] Accessibility, screen-reader labels and reading controls.

## Phase 6 — Release
- [ ] Six-platform builds and runtime tests.
- [ ] Performance, accessibility, RTL and data-integrity review.
- [ ] Provenance, licensing and authorised Mushaf verification.

- [x] Replace duplicate plain-text ayah previews with QVP passage rendering in both word and ayah detail sheets; retain copy/save text data without rendering a second ayah text block.
- [x] Add one persisted QVP page appearance setting (automatic, light, dark, paper) and apply it to page paper/ink and passage-preview ink.
- [x] Load and validate the edition-matched QVO ornament set, apply it before page display, and synchronize its dark palette with the unified page appearance setting.
