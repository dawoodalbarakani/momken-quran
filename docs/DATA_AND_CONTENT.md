# Data and Content Policy

## 1. Selected Mushaf

- Narration: Hafs 'an Asim.
- Edition/layout target: King Fahd Glorious Qur'an Printing Complex (KFGQPC), Madinah Mushaf, version 4 (1441 AH), as identified by the QVP data documentation.
- Page count expected: 604.
- The page layout is treated as a verified source asset, not recreated by typesetting a text string.

## 2. QVP data package

The QVP engine repository documents these data artifacts:
- NNN.qvp: vector page geometry, words, ayah fragments, lines, and decorations.
- NNN.words.json: text forms associated with page word keys (including Uthmani, Imlai, QPC, and search forms).
- atlas.qva: cross-page index and navigation boundaries.
- atlas.json: readable atlas representation for tooling.
- Optional ornaments and surah-name assets, whose versions must be compatible with the selected engine.

Upstream references:
- https://github.com/quran-ws/quran-engine
- https://github.com/quran-ws/quran-engine/blob/main/docs/DATA.md
- https://github.com/quran-ws/quran-engine/blob/main/docs/CDN.md
- https://github.com/quran-ws/guidelines

## 3. Provenance and licensing

The upstream QVP data documentation states that Quran.ws publishes its data under CC BY 4.0 with a standing waiver of attribution for use inside an application; attribution is required when republishing the data itself. It also identifies the underlying page artwork as belonging to KFGQPC and includes the Complex's own usage terms.

Project rules:
- Preserve the upstream license/notice files and the exact data release metadata.
- Record the upstream release tag, source commit, data version, engine format version, manifest digest, and retrieval date.
- Do not assume the engine code license also covers page artwork, ornaments, fonts, or Qur'anic text.
- Do not republish the page data as a standalone dataset without checking the applicable attribution and source terms.
- Do not use unverified or mixed-version ornaments.
- Obtain a legal/content review before distribution, especially if the app is commercial or the data is redistributed separately.

## 4. Text integrity and verification

- The displayed Qur'anic text must come from the selected, versioned data source.
- Do not generate Qur'anic text with an LLM.
- Do not silently repair, normalize, recompose, or substitute words in the displayed Mushaf.
- Search normalization must operate on a separate search representation; it must never alter the displayed Uthmani form.
- Verify the first page, selected test pages, page boundaries, surah starts, sajdah markers, and all 604 page assets against an authorised printed Mushaf or an independently verified source.
- Record corrections with source, affected page/word key, evidence, reviewer, and upstream issue/reference.
- Keep source word keys distinct from local database IDs and from visual hit-test indices.

## 5. Release checklist

- [ ] Exact upstream data version pinned.
- [ ] Manifest and file hashes verified.
- [ ] All 604 page assets accounted for.
- [ ] Atlas page/surah/division counts validated.
- [ ] Engine and ornament format compatibility validated.
- [ ] Required notices and license files retained.
- [ ] Sample pages checked against authorised printed Mushaf.
- [ ] Full text and page integrity review recorded.
- [ ] Corrections/update process documented.
