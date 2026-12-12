# Roadmap

Estimates for one developer plus outsourced art and voice. No backend work in any phase.

| Phase | Weeks | Scope | Gate to pass |
| --- | --- | --- | --- |
| 0 — Prototype | 1–3 | Tracing engine, stroke editor, 5 letters traceable, tap-fill letter A page, local drift DB | Kid playtest (3–5 children) |
| 1 — MVP on Android | 4–10 | A–Z uppercase, 0–9, 26 coloring pages (a milestone toward the 60+ required at launch by FR-COL-10), drawing pad, 4 drag games, rewards, profiles, parent gate | Play closed test, Families policy check |
| 2 — v1.0 launch | 11–16 | Lowercase, 0–20, Shapes + Colors worlds, 8 mini-games, Parent Zone, backup, iOS + offline web PWA | Store review (Play + Apple Kids) |
| 3 — v1.x growth | After launch | Bangla pack, guided draw, books, all 12 mini-games, trace my name, PDF worksheets, more pages | — |
| 4 — v2 | Later | Hindi pack, more Asian languages, RTL (Urdu) | — |

## Release target: v1.0 on Google Play by 2027-02-28

Set on 2026-12-11 (ADR-035). Android only; iOS and the web PWA follow after launch. Play review for apps in the Families program can take one to two weeks, so the build goes in by 2027-02-14.

| By | Milestone |
| --- | --- |
| 2026-12-20 | Numbers 0–20 (cards, strokes, pages) — done 2026-12-11; balloon pop — done 2026-12-11 |
| 2026-12-27 | Bubble count, dot-to-dot, feed the monster — done 2026-12-11 |
| 2027-01-03 | Lowercase a–z — done 2026-12-11 |
| 2027-01-10 | Shapes world — done 2026-12-11; Colors world — done 2026-12-11; release signing — project side done 2026-12-11 (reads `android/key.properties`, `RELEASE.md`, ADR-067), upload key created 2026-12-11 (`android/app/kids_doodle.jks`, not in git) and a release bundle signed with it; first build on a real low-end Android phone (≥ 55 fps on tracing and drawing) |
| 2027-01-17 | Play closed test track live (Families policy check); privacy policy reviewed — drafted 2026-12-11 (`PRIVACY_POLICY.md`, shown in Parent Zone), published to `https://macdipu.github.io/kids_doodle/privacy-policy/` by the `privacy-policy` workflow once GitHub Pages is switched on; owner to fill name/contact/date and review it |
| 2027-01-24 | Recorded voice (letter names and sounds, prompts); sound safari (built early with text-to-speech, ADR-059; its letter sounds drop in here) |
| 2027-01-31 | Playtest with 3–5 children; fixes. Feature freeze |
| 2027-02-07 | Store listing, screenshots, content rating, data safety form; release candidate — listing text, IARC and Data safety answers drafted 2026-12-11 (`STORE_LISTING.md`); screenshots, 512 px icon and feature graphic made 2026-12-12 (`store/`); Play Console forms still to do |
| 2027-02-14 | Submit to Play for review |
| 2027-02-28 | v1.0 public on Google Play |

If a milestone slips by more than a week, cut scope rather than move the date: Shapes and Colors worlds and the 60+ coloring pages (FR-COL-10) are the first candidates to trim, with a note in STATUS.md.

## Progress (2026-12-10)

Phase 0 engine work is done and Phase 1 has started, but nothing has been tried on a device and no playtest has happened. The phase gates are therefore not yet passed. See `STATUS.md` for details.

## First tasks (week 1)

- [x] Create Flutter project: Riverpod, go_router, drift, freezed, flutter_svg; enable web (WASM)
- [x] Add `CLAUDE.md`, lints (very_good_analysis), CI workflow
- [x] Domain models + drift schema v1 (with `voiceLocale` / `alphabetPacks` from day one)
- [x] Build the stroke editor (`tool/stroke_editor/`, ADR-068: for new scripts and a school font; strokes for A–Z are generated from the coloring-page glyphs by `tool/gen_uppercase_fit.dart`, ADR-058)
- [x] Trace screen with dot-guide mode and scoring
- [x] Convert a letter-A style page into region SVG; test tap-to-fill (the shipped pages are written directly as path JSON or by generators; `tool/svg_to_page.dart` converts an artist SVG, ADR-068)
- [x] Placeholder audio (TTS); letters only, numbers not authored yet

## Risks

| Risk | Mitigation |
| --- | --- |
| Stroke authoring is slow | Stroke editor in week 1–2; uppercase + 0–9 first |
| Coloring art volume | Commission in batches; strict SVG checklist |
| Voice cost/quality | TTS for prototype; one pro session before launch |
| Low-end Android lag | Stroke baking, profile early on cheap device |
| Store rejections | Follow Families/Kids rules from day one |
| Web audio/canvas quirks | Separate web QA pass |
