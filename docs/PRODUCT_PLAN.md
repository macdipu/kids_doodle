# Product plan

## Vision

A single Flutter app where children aged 2–6 learn numbers, the alphabet, shapes and colors by tracing with a finger, coloring, drawing and playing short games. Fully offline, no reading required, no ads.

## Audience

| Age band | Can do | App gives them |
| --- | --- | --- |
| Toddler (2–3) | Tap, simple drag, scribble | Tap-to-fill coloring, big shapes, sound-and-name, pop games |
| Pre-K (3–4) | Drag along a path, match | Guided tracing with dots and arrows, shape sorting, color mixing |
| Kinder (4–6) | Controlled strokes, sequencing | Free tracing with scoring, word-picture matching, counting puzzles |

## Goals

- A child plays alone for 10–15 minutes with zero reading: every instruction is spoken and shown.
- Every activity teaches one clear skill.
- No backend: fully offline after install (web too, once cached); no accounts; no ads.
- Same experience on phone, tablet and browser.

## Success measures

- A child finishes at least 3 activities per session.
- Tracing accuracy rises over repeated attempts on the same letter.
- Parents open the Parent Zone weekly.

## Learning worlds

| World | Items | Launch count |
| --- | --- | --- |
| ABC Forest | A–Z, a–z | 52 |
| 123 Beach | 0–20 | 21 |
| Shape Mountain | circle, square, triangle, rectangle, star, heart, oval, diamond, pentagon, hexagon, crescent, arrow | 12 |
| Color Lake | red, blue, yellow, green, orange, purple, pink, brown, black, white | 10 |
| Art Studio | coloring book, drawing pad, stickers | 60+ pages |

## Six steps per item

1. **Meet** — animated item, name and sound, picture words (A = Apple, Ant)
2. **Watch** — hand animation draws strokes in order
3. **Dot trace** — start dot, arrows, snap to path
4. **Free trace** — faint outline, accuracy scored
5. **Color** — the item's coloring page
6. **Play** — a mini-game using the item

## Feature summary

- **Tracing** — dot, arrow, free and memory modes; stroke order enforced; 5 brushes; letter comes alive on completion.
- **Coloring** — 6 modes (tap fill, brush inside lines, free paint, color by number, magic reveal, pattern/sticker); spoken color names; mixing pot.
- **Drawing pad** — 8 brushes, mirror mode, shape stamps, backgrounds, replay.
- **Drag games** — 8 games on one engine.
- **Mini-games** — 12 in catalog, 8 at v1.0.
- **Rewards** — stars, stickers, buddy wardrobe, gallery, daily gift (no streak pressure).
- **Parent Zone** — profiles, progress, settings, screen time, export, backup.

## Feature ideas from top kids apps

| Idea | Seen in | Our version |
| --- | --- | --- |
| Animal guide per letter | ABC Kids Tracing & Phonics Fox | Each letter card has a buddy animal |
| Trace with animated stickers | Writing Wizard | Sticker brush |
| Play with letter after tracing | Writing Wizard | Tilt/tap play for 10 s |
| 5-star ladder of difficulty | Writing Wizard | Dots → arrows → outline → faint → memory |
| Parent word lists with recorded audio | Writing Wizard | "Trace my name" (v1.x) |
| Printable worksheets | Writing Wizard | On-device PDF (v1.x) |
| Learning path or free choice | Bimi Boo | Footprint path + free islands |
| Books and songs | Khan Academy Kids, Bimi Boo | Read-along book per world, alphabet sing-along |
| Adaptive difficulty | Khan Academy Kids | Games and tracing tolerance adapt |
| Fully offline | Khan Academy Kids | Everything bundled |

## Open decisions

- [ ] Mascot design
- [x] Monetisation: **free for now** (decided 2026-12-10); no purchases or paywall in v1.0. Revisit one-time unlock or parent-gated packs later
- [x] Launch languages: **English only** for v1.0 (decided 2026-12-10). Bangla stays a v1.x content pack; the voiceLocale/alphabetPacks model remains in place
- [ ] Uppercase or lowercase first by default
- [x] Voice: **on-device TTS at v1** (decided 2026-12-10); no recorded clips yet, so `AudioService` uses TTS as the primary path and clip support stays optional
- [x] Coloring page source: **art is created in-repo by Claude** as SVG (decided 2026-12-10), run through `tool/svg_to_page.dart`; must follow the artist checklist in `docs/CONTENT_SPEC.md`
