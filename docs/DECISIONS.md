# Architecture decision log

Record each significant decision. Newest at the bottom. Format: context → decision → consequences.

## ADR-001 — No backend

- **Context:** Kids app; privacy rules (Play Families, Apple Kids, COPPA); small team.
- **Decision:** All logic and data on device. No server, accounts or cloud sync.
- **Consequences:** Simpler compliance; backup is a parent-exported file; no cross-device sync.

## ADR-002 — Flutter single codebase for Android, iOS, Web

- **Decision:** Flutter with WASM web build; web is an offline PWA.
- **Consequences:** One UI; web storage can be cleared by the browser → backup reminder.

## ADR-003 — Riverpod + go_router + freezed + drift

- **Decision:** Code-generated Riverpod providers, typed go_router routes, freezed models, drift for SQLite (WASM on web).
- **Consequences:** build_runner in workflow; strong typing; easy testing via overrides.

## ADR-004 — Engines are pure Dart

- **Decision:** Tracing, coloring, drawing, drag logic have no Flutter widget imports.
- **Consequences:** Fast unit tests with recorded traces; painters live in the widget layer.

## ADR-005 — Content as data packs

- **Decision:** Cards, strokes, pages, game rounds are JSON in packs; validated in CI.
- **Consequences:** New letters/languages without code; need tooling (validator, svg_to_page, stroke editor).

## ADR-006 — Vector storage for artwork

- **Decision:** Save fills/strokes as JSON plus rendered PNG.
- **Consequences:** Exact undo, re-edit and replay; slightly more storage.

## ADR-007 — Voice language separate from alphabet

- **Decision:** Profile has `voiceLocale` and `alphabetPacks` from v1.0.
- **Consequences:** No migration needed when Bangla/Hindi arrive.

## ADR-008 — Flame only where needed

- **Decision:** Plain widgets for most games; Flame for physics/sprite games.
- **Consequences:** Smaller complexity; one shared GameHost contract.
