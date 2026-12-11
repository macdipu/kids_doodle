# Kid UX and design system

Built for children who cannot read: big targets, pictures instead of words, sound on every action.

## UX rules

- Touch targets ≥ 64 dp; primary ≥ 72 dp; 16 dp spacing
- Max 2 taps from home to any activity type; home button always top-left
- No text-only buttons; icon + spoken label
- No swipe-to-navigate; no hidden gestures
- Landscape-first on tablet/web; portrait on phones for trace and coloring
- Left-handed mode mirrors tool rails
- Wrong answers never use harsh sounds; always a gentle "boing" and a hint
- Every screen has a way back; no dead ends
- Rewards celebrate effort: minimum 1 star for any completion
- No streaks, no loss of rewards for missed days
- Screens follow the child's age band (ADR-029): 2–3 sees everything 20 % bigger, livelier motion, pictures first, dot tracing only and a repeated spoken hint when idle on home; 3–4 has today's look without words or free trace; 4–6 gets everything with calmer motion. The parent's difficulty override counts as the age band

## Design tokens

| Token | Value |
| --- | --- |
| Palette | Sunny yellow, sky blue, leaf green, coral, grape purple — warm and saturated but soft |
| Background | Light cream / pastel, never pure white |
| Typography | Rounded sans (Baloo 2 / Fredoka / Nunito) for UI; school-style font with single-storey a and g for tracing |
| Script fonts | Noto Sans Bengali, Noto Sans Devanagari, etc. per pack |
| Corners | 20–28 dp radius, chunky outlines |
| Motion | Bouncy springs, 200–400 ms; nothing flashing faster than 3×/s |

## Characters

- Mascot buddy (owl, placeholder) — greets by name, cheers, sleeps at time's up
- World characters: ABC Forest owl, 123 Beach crab, Shape Mountain goat, Color Lake frog
- One animal per letter (A Ant, B Bear, ...)

## Audio

- Voice for every letter, sound, number, shape, color, instruction and praise (~600 clips per language)
- Background music per world, low volume, ducks under voice
- SFX library: pop, sparkle, boing, snap, cheer, click

## Animation tools

| Tool | Use |
| --- | --- |
| Rive | Mascot and letter-comes-alive state machines |
| Lottie | Confetti, stars, reward bursts |
| Flutter animations | Button bounce, ripples, fills |

## Parent gate

A challenge a pre-reader cannot pass: "Hold the 3 and the 7 together for 2 seconds" or "Type twenty-four". 3 failures → 60 s lockout.
