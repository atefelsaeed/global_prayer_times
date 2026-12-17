# global_prayer_times

Miqat's prayer-time engine, moved out of the app unchanged. It runs on top of
[`adhan`](https://pub.dev/packages/adhan) and does not copy it.

**Status:** 0.1.0, private repository, not on pub.dev (`publish_to: none`).
Version 0.1 is an engine only: the app chooses the calculation method. It makes
no claim about which method any country officially uses, and no country setting
in it is verified. Licence: MIT (see `LICENSE`).

## What it adds to `adhan`

- **Polar rule:** from 65.7° the times are those of latitude 45° on the same
  longitude (`computableCoordinates`). This is still waiting for religious
  review.
- **Seventh of the night** only applies from 48°. Below that it is ignored.
- **Device clock change:** around the night the clocks go back, the day is
  calculated two weeks away so no time comes out an hour early.
- **Umm al-Qura:** Isha is 120 minutes after Maghrib in Ramadan. Inside the box
  around Saudi Arabia, the times are corrected onto the official calendar using
  an unofficial MIT reconstruction (`lib/src/third_party/umm_al_qura`).
- **Estimated flag:** `estimateFor` / `worstEstimate` say when Fajr and Isha,
  or every time, come from a rule and not the sun.

## Use

```dart
final params = prayerParameters(
  method: CalculationMethod.egyptian,
  madhab: Madhab.shafi,
  highLatitudeRule: HighLatitudeRule.twilight_angle,
);
final times = prayerTimesFor(Coordinates(30.04, 31.24), DateTime(2027, 1, 15), params);
```

Settings (method, madhab, the user's minutes) belong to the app, which passes
them in. Time zones stay in the app for now.

## Tests

```sh
dart test                              # all tests
TZ=America/Los_Angeles dart test       # the clock-change test needs a zone with daylight saving
```

The regression tests replay times recorded from Miqat 1.4.2: the whole of 2027
for Cairo, Makkah, Casablanca and Tangier, winter and summer days for 30 cities,
the polar cases and the seventh of the night. `test/support/miqat_methods.dart`
holds the country→method choice Miqat made, only to replay those recordings.

Not here yet: the check against the official Umm al-Qura website outputs and
the world-cities check against AlAdhan. Their data comes from third parties
whose terms have not been reviewed, so it stays in Miqat for now.
