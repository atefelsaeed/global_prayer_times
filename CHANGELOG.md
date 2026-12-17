# Changelog

## 0.1.0 (2026-12-17)

- First version: Miqat's prayer-time engine, moved out of the app unchanged
  (Miqat commit `dd1f716`, after 1.4.2). Runs on top of `adhan` 2.0.0+1.
- Polar rule, seventh of the night from 48°, device clock change, Umm al-Qura
  correction (vendored MIT reconstruction), estimated-time flag.
- Tests moved from Miqat: regression (2027 baseline, 30 recorded cities, polar,
  seventh of the night), clock change, hour offset, Umm al-Qura Ramadan Isha.
  The Umm al-Qura website and AlAdhan checks stay in Miqat (third-party data).
- Example in `example/example.dart`. No country setting is verified.
