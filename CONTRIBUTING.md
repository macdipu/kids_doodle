# Contributing

## Branches

- `master` — default branch, always releasable
- `feat/<short-name>`, `fix/<short-name>`, `content/<pack-or-item>`

## Commits

Conventional commits with requirement IDs:

```
feat(trace): free trace scoring (FR-TRC-05)
fix(coloring): ripple clipped to region (FR-COL-01)
content(latin): stroke sets for a–z
```

## Code style

- `very_good_analysis` lints, zero warnings
- `dart format` before commit
- Files snake_case; one public widget per file
- Screens: `ConsumerWidget`; controllers: `Notifier` (riverpod_generator)
- No business logic in widgets
- No network packages (see CLAUDE.md)

## Adding content

1. Add or edit JSON in `assets/packs/<pack>/`
2. Add audio/images
3. Run `dart run tool/validate_content.dart`
4. Run golden tests if visuals changed

## Adding a game

1. Implement `GameDefinition` in `lib/core/games/<game_id>/`
2. Register in `GameRegistry`
3. Add `games/<game_id>.json` round data
4. Unit test round builder; widget test board

## Pull requests

- Link requirement IDs
- Screenshots or GIF for UI changes
- Tests included; CI green
- Tested on a low-end Android device for drawing/tracing changes
