# Privacy and store compliance

> Draft for planning. The policy itself is `PRIVACY_POLICY.md` (shown in the Parent Zone, ADR-067); Play form answers are in `STORE_LISTING.md`. Have the final privacy policy reviewed before release; this is not legal advice.

## Data practices

- **No backend, no accounts.** The app never sends data to any server.
- **Stored on device only:** child nickname, avatar choice, age band, progress, stars, artwork, settings, screen-time totals.
- **No analytics, crash-reporting, advertising or attribution SDKs.**
- **No ads** of any kind.
- **No location, camera, contacts or microphone** in v1.0. (v1.x "trace my name" uses the microphone only when a parent records, behind the gate; recordings stay on device.)
- **Backup** is a file the parent exports and controls; the app does not upload it.
- **Web:** data is in the browser's own storage on that device; the static host serves files only.

## Child-facing safety

- Every external link, share, export and purchase is behind the parent gate
- No chat, no user-generated content shared with others
- Nickname only — never ask for a real full name

## Google Play — Families / Teacher Approved

- [ ] Target audience set to ages 5 & under (and 6–8 if included)
- [ ] Data safety form: "No data collected", "No data shared"
- [ ] Only Families-certified SDKs (we use none that collect data)
- [ ] Privacy policy URL: `https://macdipu.github.io/kids_doodle/privacy-policy/` (GitHub Pages, `.github/workflows/privacy-policy.yml`); text in `PRIVACY_POLICY.md`
- [ ] Content rating questionnaire completed
- [ ] Teacher Approved: no application exists; Google picks from Families apps

## Apple — Kids Category

- [ ] Age band 5 & under
- [ ] No third-party analytics or advertising
- [ ] Parental gate before links, purchases and requests for permission
- [ ] App Privacy labels: "Data Not Collected"

## Laws to keep in mind

- COPPA (US) and GDPR / GDPR-K (EU/UK) if released there
- Bangladesh: follow local data protection rules as they apply

## Privacy policy outline

1. Who we are and how to contact us
2. What the app stores (on device only) and why
3. What we do not collect
4. Backups and how parents delete data (delete profile / uninstall / clear site data)
5. Children's privacy statement
6. Changes to this policy
