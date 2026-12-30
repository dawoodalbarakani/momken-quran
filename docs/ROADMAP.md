# Implementation Roadmap

## Phase 0 — Baseline
- [x] New public repository, Flutter shell and CI workflow.
- [x] QVP and SDK compatibility constraints.
- [x] Manifest-integrity unit tests.

## Phase 1 — QVP integration
- [x] Integrate qvp_flutter 0.8.0 public API.
- [x] Pin QVP data release v0.9.0 (Hafs KFGQPC Madinah).
- [x] Validate VERSION.json, 604 pages and SHA-256.
- [x] Implement one engine owner and deterministic disposal.
- [x] Render page 1 through QvpPageView.
- [x] Add previous/next page navigation and word tap highlight.
- [ ] Run Flutter analyze and tests in CI.
- [ ] Verify native FFI and Web WASM runtime.
- [ ] Visually compare page 1 with authorised printed Mushaf.

## Phase 2 — Durable offline data
- [ ] Persist verified pages and sidecars.
- [ ] Implement Web Cache API / IndexedDB.
- [ ] Download manager, progress, atomic activation and rollback.
- [ ] Offline restart and corrupted-data recovery tests.

## Phase 3 — Reader navigation and local state
- [ ] Surah list, juz, hizb and rubʿ navigation.
- [ ] SQLite adapters and migrations.
- [ ] Bookmarks, last-read position, history and preferences.

## Phase 4 — Search and interaction
- [ ] Cross-page search from verified sidecars / atlas.
- [ ] Word and ayah selection, citation and copy.
- [ ] Search normalization isolated from displayed Uthmani text.

## Phase 5 — Release
- [ ] Six-platform builds and runtime tests.
- [ ] Performance, accessibility and RTL review.
- [ ] Provenance, licensing and Mushaf verification.
