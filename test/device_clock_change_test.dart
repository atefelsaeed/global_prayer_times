import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:test/test.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

/// The night in 2027 on which this machine's clock goes back, if it has one.
DateTime? _fallBack() {
  var before = DateTime.utc(2027).toLocal().timeZoneOffset;
  for (var hour = 1; hour < 24 * 365; hour++) {
    final at = DateTime.utc(2027, 1, 1, hour);
    final offset = at.toLocal().timeZoneOffset;
    if (offset < before) return at;
    before = offset;
  }
  return null;
}

void main() {
  // The adhan library rounds each time in the machine's local time, where the
  // repeated hour is ambiguous, so a time there came out an hour wrong. It
  // shows with a city chosen in another country.
  //
  // The sun passes a degree of longitude every four minutes, so sweeping the
  // world puts every time inside the repeated hour somewhere, and each step
  // must still be about four minutes. Run with TZ=America/Los_Angeles,
  // Europe/London or Africa/Cairo; a zone without daylight saving skips it.
  test('no time slips an hour on the night the device clock goes back', () {
    final night = _fallBack();
    if (night == null) {
      markTestSkipped(
          'no daylight saving on this machine: ${Platform.environment['TZ']}');
      return;
    }
    final params = CalculationMethod.muslim_world_league.getParameters();
    final slips = <String>[];

    for (var shift = -2; shift <= 2; shift++) {
      final day = DateTime(night.year, night.month, night.day + shift);
      List<DateTime> at(int longitude) {
        final t = prayerTimesFor(
            Coordinates(30, longitude.toDouble()), day, params);
        return [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      }

      var west = at(-180);
      for (var longitude = -179; longitude <= 180; longitude++) {
        final east = at(longitude);
        for (var i = 0; i < 6; i++) {
          // Around the date line the library moves to the neighbouring date,
          // so whole days are taken off.
          final step =
              (west[i].difference(east[i]).inMinutes + 720) % 1440 - 720;
          if (step < 2 || step > 6) {
            slips.add('${day.month}-${day.day} $longitude° #$i: $step min');
          }
        }
        west = east;
      }
    }

    expect(slips, isEmpty);
  });
}
