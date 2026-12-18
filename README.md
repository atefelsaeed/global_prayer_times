# global_prayer_times

Miqat's prayer-time engine, moved out of the app unchanged. It runs on top of
[`adhan`](https://pub.dev/packages/adhan) and does not copy it.

**Status:** 0.1.1. Version 0.1 is an engine only: the app chooses the
calculation method. It makes no claim about which method any country officially
uses, and no country setting in it is verified. Licence: MIT (see `LICENSE`).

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

## Install

```sh
dart pub add global_prayer_times adhan
```

`adhan` is added too because the settings (`CalculationMethod`, `Madhab`,
`Coordinates`…) are its types.

## Use

```dart
import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

final params = prayerParameters(
  method: CalculationMethod.egyptian,
  madhab: Madhab.shafi,
  highLatitudeRule: HighLatitudeRule.twilight_angle,
);
final cairo = Coordinates(30.04, 31.24);
final day = DateTime(2027, 1, 15);
final times = prayerTimesFor(cairo, day, params);   // adhan's PrayerTimes
final estimate = estimateFor(cairo, day, params);   // none, fajrAndIsha or all
```

A full run is in `example/example.dart`. Switch on the `TimesEstimate` value to
tell the user; `messageKey` (Miqat's translation keys) is deprecated.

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

`test/praytimes_cross_check_test.dart` compares 42 places on 5 dates with
praytime.js 3.2.0 (MIT), a second calculator
(`tool/praytimes_reference/README.md`). It is a cross-check, not an official
table. Every time agrees within 1 minute, Asr included.

Asr is not adhan's own: adhan 2.0.0+1 measures the noon shadow with the sun's
declination at 0h UTC, which moved Asr by 2 to 5 minutes from about 53° in
winter. The package measures it with the declination at noon
(`lib/src/asr_at_noon.dart`) and reuses adhan's own routine for the time.
At lower latitudes this moves Asr by at most a minute, on some days.

Not here yet: the check against the official Umm al-Qura website outputs. Its
data comes from a third party whose terms have not been reviewed, so it stays in Miqat for now. The old world-cities
check recorded from AlAdhan is not used here: AlAdhan gives no licence for its
outputs.
