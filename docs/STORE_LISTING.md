# Google Play store listing (draft)

Draft texts and form answers for the v1.0 Play release (ROADMAP milestone 2027-02-07, ADR-035, ADR-067). Everything here is derived from the code as of 2026-12-11. Items marked **OWNER** need a decision or a check by the owner; the answers are not legal advice.

## Store texts

### App name (≤ 30 characters)

`Smart Kids Doodle: ABC Tracing` (30 characters)

Shorter alternative: `Smart Kids Doodle` (17). Play does not allow words like "best", "free", "#1" or emoji in the name.

### Short description (≤ 80 characters)

`Trace letters and numbers, color, draw and play. Offline, no ads. Ages 2-6.` (75 characters)

### Full description (≤ 4000 characters)

```
Smart Kids Doodle is a calm, playful place for children aged 2 to 6 to trace, color, draw and learn. Every child screen works with pictures and voice, so even children who cannot read yet can play on their own.

TRACE LETTERS AND NUMBERS
• Uppercase A-Z, lowercase a-z and numbers 0-20
• Watch each letter being written, then trace it with a finger
• Gentle guides and stars for every try
• Shapes and colors worlds to explore and color too

COLOR
• More than 150 coloring pages: letters, numbers, shapes, colors, animals, birds, fruits, vegetables and vehicles
• Tap to fill, brushes, free paint, color by number, magic reveal, patterns and stickers
• Mix two colors in the mixing pot and see what you get

DRAW
• A drawing pad with 8 brushes, including crayon, chalk, glitter, neon and rainbow
• Mirror drawing, stamps and backgrounds
• Watch your drawing replay stroke by stroke
• Every picture is saved in your child's own gallery

PLAY AND LEARN
• Mini-games such as balloon pop, bubble count, dot-to-dot, feed the monster, memory cards and sound safari
• Drag-and-drop games: shape sorter, shadow match, number train, sort by size and more
• Games adapt to your child: a little easier or a little harder, never a fail screen
• Picture cards with animals, birds, fruits, vegetables and vehicles, and first words like CAT, DOG and BUS

REWARDS THAT MOTIVATE
• Earn stars and stickers for every activity
• Fill a sticker book and dress up the mascot

FOR PARENTS
• Up to 4 child profiles, each with its own progress
• Progress report: what your child has practised and how it went
• Daily play-time limit
• Save your child's pictures, print tracing sheets and back up everything to a file you keep
• All grown-up settings are behind a parent check

SAFE AND PRIVATE
• Works fully offline, no internet needed
• No ads, no in-app purchases
• No accounts, no data collection, no tracking
• Everything stays on your device
```

About 2,000 characters (limit 4,000). **OWNER:** check each feature line against the build you submit (lines describing content that is cut before launch must go: Play treats misleading descriptions as a policy violation). The counts above match `docs/STATUS.md` on 2026-12-11 (154 coloring pages, 8 mini-games, 7+ drag games, 50 picture cards, 15 words).

### Category and contact details

- App or game: **App** (OWNER: "Game → Educational" is the alternative; the app is mostly tracing and coloring, so App → Education fits better and is what this draft assumes)
- Category: **Education**
- Tags: OWNER to pick in Play Console (e.g. Educational, Drawing, Coloring)
- Contact email: **[CONTACT EMAIL]** (required, shown publicly)
- Website: optional
- Privacy policy URL: **required** for apps aimed at children. Use `https://macdipu.github.io/kids_doodle/privacy-policy/`. The `privacy-policy` workflow (`.github/workflows/privacy-policy.yml`) renders `docs/PRIVACY_POLICY.md` with pandoc and deploys it to GitHub Pages on every push to `master` that changes the file. **OWNER:** set repo Settings → Pages → Build and deployment → Source to "GitHub Actions" once, run the workflow, open the URL, and fill `[DEVELOPER NAME]`, `[CONTACT EMAIL]` and `[EFFECTIVE DATE]` in the policy before submitting (the workflow warns while placeholders remain); the same file is shown in the app's Parent Zone.

## Graphics

- App icon: 512 × 512 PNG, 32-bit. Made: `store/icon_512.png` (`flutter test tool/gen_app_icon.dart --plain-name store`).
- Feature graphic: 1024 × 500 PNG/JPEG. Made: `store/feature_graphic_1024x500.png` (`flutter test tool/gen_store_assets.dart`).
- Phone screenshots: 2 to 8, 16:9 or 9:16, each side 320–3840 px. Play recommends at least 4 at 1080 × 1920 or larger for the listing to be shown in more places.
  Made: 8 phone shots (1080 × 1920), 4 for 7-inch tablets (1920 × 1200) and 4 for 10-inch tablets (2560 × 1600) in `store/`; `store/README.md` has captions and the upload checklist.
- 7-inch and 10-inch tablet screenshots: recommended (the app supports landscape tablets), up to 8 each.

### Screens to capture (do not capture yet)

Capture on a real phone in portrait (and a tablet in landscape), with a child profile that has some progress, music off, and no system notifications. Child screens have no text, so the pictures speak for themselves; add a short caption in the image only if the owner wants one.

1. Home map (`/home`) with several worlds unlocked and the mascot
2. Tracing a letter mid-stroke, uppercase A or B (`/trace/...`), dot guide visible
3. Watch step: a letter being drawn by the animation
4. Coloring: a picture page (an animal) part-filled, palette visible
5. Coloring: magic reveal or color by number in progress
6. Drawing pad with a finished colourful drawing (glitter/rainbow brushes) and the tool rows
7. A mini-game: balloon pop or feed the monster
8. A drag game: shape sorter or shadow match
9. Reward screen with stars, then the sticker book
10. Parent Zone: progress report for one child (shows the parent features; text is fine here)

## Families program and Teacher Approved

Target audience and content (Play Console → Policy → App content → Target audience and content):

- Target age groups: **5 and under** and **6–8** (the app is for 2–6). **OWNER:** choosing only "5 and under" is also possible; either puts the app in the Families program and under the Families policy.
- Appeals to children: yes. The store listing and the app are designed for children.

Families policy checklist (as it applies to this code):

- [x] No ads and no ad SDKs (`pubspec.yaml` has none)
- [x] No SDKs that collect data; no analytics, crash reporting or attribution (NFR-07)
- [x] No network access at all in the Android release (no `INTERNET` permission; `RELEASE.md` → Permissions)
- [x] No location, camera, microphone, contacts or photo permissions
- [x] No in-app purchases
- [x] Links, sharing, export and settings behind the parent gate (FR-PAR-01, NFR-09)
- [x] No chat or sharing between users; children only enter a nickname, set up by a parent behind the gate
- [x] Privacy policy written and shown in the app's Parent Zone (`PRIVACY_POLICY.md`)
- [ ] Privacy policy live at `https://macdipu.github.io/kids_doodle/privacy-policy/` (GitHub Pages source set to GitHub Actions) and linked in the listing (**OWNER**)
- [ ] Contact email and developer name filled in the policy and the listing (**OWNER**)
- [ ] Content suitable for children checked on a real device, including every coloring page and picture (playtest, ROADMAP 2027-01-31)
- [ ] Families policy declaration accepted in Play Console (**OWNER**)

Teacher Approved: there is no application. Google's reviewers choose apps from the Families program, so nothing to submit; meeting the Families policy and the learning-design advice in `UX_GUIDELINES.md` is all the app can do.

## Content rating (IARC questionnaire)

Play Console → Policy → App content → Content rating. Category: **"All Other App Types"** if offered for an education app, otherwise **"Game"** (OWNER: pick whatever matches the App/Game choice above; the answers are the same).

| Question | Answer | Why |
| --- | --- | --- |
| Violence (any, including cartoon or fantasy) | No | No fighting, weapons or harm. "Feed the monster" is a friendly character eating shapes. |
| Fear / scary content | No | |
| Sexuality, nudity | No | |
| Crude humour, bad language | No | |
| Controlled substances (drugs, alcohol, tobacco) | No | |
| Gambling, simulated gambling | No | Stars and stickers are earned, never bought or wagered; no random paid rewards. |
| Users can interact or exchange content | No | No chat, no accounts, no user-to-user features. |
| Shares the user's location with others | No | No location access. |
| Allows purchase of digital goods | No | No in-app purchases. |
| Unrestricted internet access (e.g. browser) | No | No web views, links or network access. |
| Contains ads | No | |

Expected rating: ESRB Everyone, PEGI 3, USK 0, ClassInd L (Livre) and the equivalent elsewhere.

## Data safety form

Play Console → Policy → App content → Data safety. Google defines "collected" as data sent off the device by the app, and "shared" as data transferred to a third party.

| Question | Answer | Why (from the code) |
| --- | --- | --- |
| Does your app collect or share any of the required user data types? | **No** | No network code, no `INTERNET` permission, no SDK that sends data (NFR-07, hard rule 1). Profiles, progress and artwork are stored only in the on-device drift database (`lib/core/db/`). |
| Is all of the user data collected by your app encrypted in transit? | Not asked when the answer above is No | |
| Do you provide a way for users to request that their data is deleted? | Not asked when the answer above is No | Data can be deleted in the Parent Zone (delete a profile), by clearing app data or by uninstalling; the privacy policy says so. |

After "No", the listing shows "No data collected" and "No data shared with third parties".

Points the owner should be aware of (OWNER, confirm the answer above still holds for you):

- **Backup, picture export and tracing-sheet PDFs** are files the parent chooses to make; the app hands them to Android's share sheet or save dialog and never uploads them. Google treats data the user sends at their own direction to a destination they choose as not collected by the app, so they are not declared.
- **Text-to-speech:** the app speaks letters, words and the child's nickname through the device's own speech engine (`flutter_tts`, `lib/core/audio/audio_service.dart`). The app does not request network voices or send text anywhere. A device whose owner set the engine to online voices is the engine provider's processing, not the app's.
- **Account creation:** none. **Login:** none. **Independent security review:** not needed.

## Still to do by the owner

- Fill `[DEVELOPER NAME]`, `[CONTACT EMAIL]` and `[EFFECTIVE DATE]` in `PRIVACY_POLICY.md`; set GitHub Pages Source to "GitHub Actions" (repo Settings → Pages) once so the `privacy-policy` workflow publishes it at `https://macdipu.github.io/kids_doodle/privacy-policy/`; paste that URL in the listing
- Back up the upload key (`android/app/kids_doodle.jks`, created 2026-12-11) and its passwords outside the repository (`RELEASE.md`)
- Upload `store/` images in Play Console (`store/README.md` checklist); optionally retake on a real device
- Fill the target audience, content rating and data safety forms in Play Console using the answers above
- Recruit at least 12 closed testers if the developer account is a personal one created after 13 Nov 2023 (`RELEASE.md`)
