# Play Store assets

Graphics for the Google Play listing of Smart Kids Doodle. Listing text and form answers are in `docs/STORE_LISTING.md`. The images are clean and unframed; add captions in Play Console (suggestions below).

## Files

| File | Size (px) | Play Console field |
| --- | --- | --- |
| `icon_512.png` | 512 x 512 | App icon |
| `feature_graphic_1024x500.png` | 1024 x 500 | Feature graphic |
| `phone_01_home.png` to `phone_08_parent.png` | 1080 x 1920 | Phone screenshots (8) |
| `tablet7_01_home.png` to `tablet7_04_draw.png` | 1920 x 1200 | 7-inch tablet screenshots (4) |
| `tablet10_01_home.png` to `tablet10_04_draw.png` | 2560 x 1600 | 10-inch tablet screenshots (4) |

The whole folder is about 4.5 MB.

## How they were made

- Icon: `flutter test tool/gen_app_icon.dart --plain-name store` writes the full-bleed 512 px icon from the same drawing code as the launcher icon.
- Feature graphic: `flutter test tool/gen_store_assets.dart` draws the 1024 x 500 banner (logo, colours and Roboto font from the app).
- Screenshots: taken from the real app (profile build) on the Android emulator (Pixel 10 Pro XL image) with a screen size override, then captured with `adb exec-out screencap -p`.

```bash
# phone
adb -s emulator-5554 shell wm size 1080x1920
adb -s emulator-5554 shell wm density 420
# 7-inch tablet: wm size 1920x1200, wm density 320
# 10-inch tablet: wm size 2560x1600, wm density 320

# clean status bar (10:00, full battery, wifi)
adb shell settings put global sysui_demo_allowed 1
adb shell am broadcast -a com.android.systemui.demo -e command enter
adb shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 1000
adb shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false
adb shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false

# lock rotation, then play through the app with adb shell input tap / motionevent
adb shell settings put system accelerometer_rotation 0
adb exec-out screencap -p > store/phone_01_home.png

# restore
adb shell wm size reset
adb shell wm density reset
adb shell am broadcast -a com.android.systemui.demo -e command exit
```

Tips: keep strokes away from the screen edges (the Android back gesture starts there). Use continuous `input motionevent DOWN/MOVE/UP` for traces and drawings. Drawings and traces were scripted, so they look tidy rather than childlike.

## What each screenshot shows

Phone (portrait):

1. `phone_01_home.png` - the home map with the activity tiles, star counter and mascot.
2. `phone_02_hub.png` - the letter B hub with its five steps and star ratings.
3. `phone_03_trace.png` - tracing B with the dotted guide, a numbered start marker and the green trail.
4. `phone_04_color.png` - coloring the B page with the palette and tool rows.
5. `phone_05_draw.png` - the drawing pad with rainbow, glitter and neon brushes and the tool dock.
6. `phone_06_game.png` - the letter-to-picture game mid-round.
7. `phone_07_reward.png` - the reward screen with three stars, confetti and the mascot.
8. `phone_08_parent.png` - the Parent Zone progress report (generic child name, no personal data).

Tablet (landscape), same style for both sizes: `*_01_home` (home tiles), `*_02_trace` (tracing B), `*_03_color` (coloring B), `*_04_draw` (drawing pad with the side dock).

## Suggested captions

1. Learn letters and numbers by playing
2. Five fun steps for every letter
3. Trace with your finger
4. Color with a tap
5. Draw with magical brushes
6. Playful mini-games
7. Stars for every try
8. Grown-ups see progress in the Parent Zone

## Upload checklist (Play Console, Store presence, Main store listing)

- [ ] App icon: `icon_512.png`
- [ ] Feature graphic: `feature_graphic_1024x500.png`
- [ ] Phone screenshots: `phone_01` to `phone_08`, in order
- [ ] 7-inch tablet screenshots: `tablet7_01` to `tablet7_04`
- [ ] 10-inch tablet screenshots: `tablet10_01` to `tablet10_04`
- [ ] Add the captions above if wanted
- [ ] Re-check every image before upload: no personal data, nothing the app does not do

## Known quirks

- A small search-sparkle icon sits beside the clock in the status bar on every shot (emulator system UI); crop or retake on a real device if it bothers you.
- The tablet shots show two wifi icons (emulator demo mode).
- Star counts differ between shots (16, 19, 11) because they were taken on different runs.
- The child profile is the default name, "Buddy".
- On the 7-inch home shot the "continue A" paw badge and the flower trail are cut at the bottom of the scrolling tile area.
- The drawings have no flower stems (scripted strokes).
- Not yet retaken on a real device; do that once a physical phone is available.
