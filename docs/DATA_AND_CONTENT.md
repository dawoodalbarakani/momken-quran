# Data and Content Policy

## 1. Selected Mushaf
- Narration: Hafs 'an Asim.
- Edition/layout: King Fahd Glorious Qur'an Printing Complex (KFGQPC), Madinah Mushaf, version 4 (1441 AH), as identified by QVP upstream.
- Expected corpus: 604 pages, 114 surahs, 6,236 ayahs and 77,432 words.
- The page layout is a verified source asset, not re-typeset from generated text.

## 2. Pinned QVP release
- Engine wrapper: `qvp_flutter 1.0.2`.
- Page-data release: `qvp/v1.1.0/hafs-kfgqpc-1441` (immutable release, QVP format 2).
- Expected corpus: 604 `.qvp` page files plus `atlas.qva`; the manifest records SHA-256 digests and byte lengths for the published files.
- Native Android/iOS builds verify the complete page archive digest, then verify each extracted file against `VERSION.json` before decoding.
- The pinned page manifest does **not** include a complete set of `NNN.qvl` letter layers. The upstream data release exposes a standalone `042.qvl` sample, which is not sufficient for all-page letter interaction or tajweed colouring. The app must not claim full letter support until a complete set is obtained and each layer is proven to match its exact QVP page.
- The Dar al-Maʿrifa tajweed scheme is pinned separately at `v0.6.0` and verified against its own SHA-256 metadata and the `hafs-kfgqpc-1441` edition.
- Do not enable ornament dressing from an arbitrary `.qvo` file. The set must match both the pinned engine and the page-data release, and its embedded/source licence must be reviewed first.

Upstream references:
- https://github.com/quran-ws/quran-engine
- https://github.com/quran-ws/quran-engine/blob/main/docs/DATA.md
- https://github.com/quran-ws/quran-engine/blob/main/docs/CDN.md
- https://github.com/quran-ws/guidelines

## 3. Provenance and licensing
Quran.ws documents the page data under CC BY 4.0 with a standing attribution waiver for use inside an application; attribution is required when republishing the data itself. The underlying page artwork belongs to KFGQPC and is subject to the Complex's published usage terms.

Project rules:
- Preserve upstream license/notice files and exact data-release metadata.
- Record source release, source commit, data version, engine format version, digests and retrieval date.
- Do not assume the engine-code license also covers page artwork, ornaments, fonts or Qur'anic text.
- Do not republish page data as a standalone dataset without checking the applicable terms.
- Do not use unverified or mixed-version ornaments.
- Complete legal/content review before distribution, particularly if commercial or redistributing data separately.

## 4. Text integrity
- Displayed Qur'anic text must come from the selected, versioned source.
- Never generate Quran text with an LLM.
- Never silently repair, normalize, recompose or substitute displayed words.
- Search normalization must operate on a separate search representation and must never alter displayed Uthmani text.
- Verify the first page, selected test pages, page boundaries, surah starts, sajdah markers and all 604 assets against an authorised printed Mushaf or independently verified source.
- Record corrections with source, affected page/word key, evidence, reviewer and upstream issue.
- Keep source word keys distinct from local IDs and visual hit-test indices.

## 5. Release checklist
- [x] Pin engine wrapper and data release.
- [x] Verify release metadata shape and digest map in code.
- [x] Verify downloaded page/sidecar/atlas bytes before decoding.
- [ ] Confirm all 604 page assets and manifest digests at release audit.
- [ ] Compare representative pages against authorised printed Mushaf.
- [ ] Complete full text and page integrity review.
- [ ] Retain required notices and complete licensing review.
- [ ] Document corrections and update process.
