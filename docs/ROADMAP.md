# Roadmap

Estimates for one developer plus outsourced art and voice. No backend work in any phase.

| Phase | Weeks | Scope | Gate to pass |
| --- | --- | --- | --- |
| 0 — Prototype | 1–3 | Tracing engine, stroke editor, 5 letters traceable, tap-fill letter A page, local drift DB | Kid playtest (3–5 children) |
| 1 — MVP on Android | 4–10 | A–Z uppercase, 0–9, 26 coloring pages (a milestone toward the 60+ required at launch by FR-COL-10), drawing pad, 4 drag games, rewards, profiles, parent gate | Play closed test, Families policy check |
| 2 — v1.0 launch | 11–16 | Lowercase, 0–20, Shapes + Colors worlds, 8 mini-games, Parent Zone, backup, iOS + offline web PWA | Store review (Play + Apple Kids) |
| 3 — v1.x growth | After launch | Bangla pack, guided draw, books, all 12 mini-games, trace my name, PDF worksheets, more pages | — |
| 4 — v2 | Later | Hindi pack, more Asian languages, RTL (Urdu) | — |

## Progress (2026-12-10)

Phase 0 engine work is done and Phase 1 has started, but nothing has been tried on a device and no playtest has happened. The phase gates are therefore not yet passed. See `STATUS.md` for details.

## First tasks (week 1)

- [x] Create Flutter project: Riverpod, go_router, drift, freezed, flutter_svg; enable web (WASM)
- [x] Add `CLAUDE.md`, lints (very_good_analysis), CI workflow
- [x] Domain models + drift schema v1 (with `voiceLocale` / `alphabetPacks` from day one)
- [ ] Build the stroke editor (strokes for A–Z were authored by hand-written coordinates, not with the editor, and need refitting to the font)
- [x] Trace screen with dot-guide mode and scoring
- [x] Convert a letter-A style page into region SVG; test tap-to-fill (pages are written directly as path JSON; `tool/svg_to_page.dart` does not exist yet)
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
