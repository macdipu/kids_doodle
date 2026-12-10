# Smart Kids Doodle

Offline Flutter learning app for children aged 2–6. Kids learn letters (A–Z, a–z), numbers (0–20), shapes and colors by tracing with a finger, coloring, drawing and playing short games.

- Platforms: Android, iOS, Web (offline PWA) — one Flutter codebase
- No backend: everything runs and is stored on the device
- No accounts, no ads, no analytics SDKs
- Languages: English first; Bangla, Hindi and other Asian languages as content packs later

## Features (v1.0)

- Tracing: letters, numbers and shapes with dot, arrow, free and memory modes, stroke-order checking and star scoring
- Coloring studio: tap-to-fill, brush inside lines, free paint, color by number, magic reveal, patterns and stickers
- Drawing pad: crayon, marker, paint, chalk, rainbow, glitter, neon and stamp brushes; mirror mode; replay
- Drag-and-drop games: shape sorter, shadow match, count and drop, number train, color sort and more
- Mini-games: balloon pop, memory cards, feed the monster, sound safari and more
- Rewards: stars, sticker book, buddy wardrobe, gallery (fridge wall)
- Parent Zone behind a parent gate: profiles, progress, settings, screen time, backup

## Status

Early development. A child can already trace A–Z, color with tap fill, collect stars and stickers; drawing, games, most of Parent Zone and backup are not built. See [docs/STATUS.md](docs/STATUS.md) for a requirement-by-requirement list. Voice is on-device text-to-speech, and v1.0 is English only.

## Getting started

```bash
flutter --version          # stable channel
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart run tool/validate_content.dart
flutter run                # Android / iOS
flutter run -d chrome      # Web
flutter build web --wasm   # Web release
```

## Project structure

```
lib/
  main.dart
  app/          # app widget, router, theme, l10n
  core/         # domain, db, content, audio, engines, services, shared widgets
  features/     # one folder per screen / feature
assets/         # content packs, audio, images, rive, lottie, fonts
tool/           # content validator, svg_to_page, stroke editor
test/  integration_test/
docs/           # all specs (start with docs/REQUIREMENTS.md)
```

## Documentation

| File | What it covers |
| --- | --- |
| [CLAUDE.md](CLAUDE.md) | Rules for AI coding assistants working in this repo |
| [docs/STATUS.md](docs/STATUS.md) | What is built, partial or not started |
| [docs/PRODUCT_PLAN.md](docs/PRODUCT_PLAN.md) | Vision, audience, features, screens |
| [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md) | Functional and non-functional requirements |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, packages, providers, routing |
| [docs/DATA_MODEL.md](docs/DATA_MODEL.md) | Domain models and drift schema |
| [docs/CONTENT_SPEC.md](docs/CONTENT_SPEC.md) | Content JSON formats and asset pipeline |
| [docs/TRACING_ENGINE.md](docs/TRACING_ENGINE.md) | Tracing algorithm and scoring |
| [docs/COLORING_DRAWING.md](docs/COLORING_DRAWING.md) | Coloring and drawing engines |
| [docs/GAMES.md](docs/GAMES.md) | Game framework, drag engine, game catalog |
| [docs/SCREENS.md](docs/SCREENS.md) | Screen-by-screen specs |
| [docs/UX_GUIDELINES.md](docs/UX_GUIDELINES.md) | Kid UX rules and design system |
| [docs/LOCALIZATION.md](docs/LOCALIZATION.md) | Multi-language and multi-script design |
| [docs/TESTING.md](docs/TESTING.md) | Test strategy, budgets, CI |
| [docs/PRIVACY.md](docs/PRIVACY.md) | Privacy and store compliance |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phases, milestones, first tasks |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Architecture decision log |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Branching, commits, code style |
| [CHANGELOG.md](CHANGELOG.md) | Release notes |
