# Localisation and multi-script design

English ships in v1.0. Bangla, Hindi and other Asian languages arrive as content packs. The model below exists from v1.0 so adding a language later needs only assets.

## Two settings per profile

- `voiceLocale` — language of instructions and praise (e.g. `bn`)
- `alphabetPacks` — scripts being learned (e.g. `[latin, bengali]`); each adds its own world island
- `nativeDigits` — show native digit cards (০–৯, ०–९) linked to Western digits by `numericValue`

A Bangla-speaking child can learn English ABC with Bangla instructions.

## Rollout order

| Order | Language | Script | Effort |
| --- | --- | --- | --- |
| 1 | English | Latin | Base |
| 2 | Bangla | Bengali + digits ০–৯ | Medium |
| 3 | Hindi | Devanagari + digits ०–९ (reuse for Nepali, Marathi) | Medium |
| 4 | Urdu | Arabic script, RTL | High |
| 5 | Tamil, Sinhala, Thai | Own scripts | Medium–high |
| 6 | Indonesian, Malay, Vietnamese, Filipino | Latin | Low (voice only first) |
| 7 | Japanese, Korean, Chinese | Kana, Hangul, Han | High |

## Pack per language

- Native voice recordings
- Local picture words (আ = আম / mango, not apple)
- Noto font for the script, bundled
- Stroke data reviewed by a native-speaking teacher
- ARB file for Parent Zone strings

## Card ids

`latin_A`, `bengali_অ`, `devanagari_अ`, `bengali_digit_3`. Progress keys on card id — no schema change per language.

## Pack delivery (no backend)

| Platform | Mechanism |
| --- | --- |
| Android | Play Asset Delivery (install-time for en/bn, on-demand for others) |
| iOS | On-Demand Resources |
| Web | Static files on same host, lazy-loaded, cached by service worker |

`PackManager`: `available()`, `installed()`, `install(id)`, `remove(id)`, `verify(id)`. Table `installed_packs`.

## Script rules

| Script | Tracing | Layout |
| --- | --- | --- |
| Bengali, Devanagari | Headline bar last stroke; vowel signs as separate cards on dotted consonant | Noto fonts; shaping by Flutter |
| Arabic (Urdu) | Isolated forms first, then positional forms; right-to-left | `Directionality.rtl`; mirror rails |
| Tamil, Sinhala, Thai | 3 px resample, +1% tolerance | Noto fonts |
| Hangul, Kana, Han | Strict order and start point | Han ~50 basic characters |
| Vietnamese | Base letter + diacritic stroke | Latin pack |

## Rules

- Parent Zone fully translated via ARB; child screens have no text
- Fonts bundled, never downloaded at runtime
- TTS fallback only if the language voice exists on device; otherwise clips are mandatory
- Golden test renders one card per script
