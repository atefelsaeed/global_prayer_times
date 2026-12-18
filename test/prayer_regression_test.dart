import 'dart:convert';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';
import 'package:test/test.dart';

import 'support/miqat_methods.dart';

// Ported from Miqat's test/features/prayer/prayer_regression_test.dart. The
// app read its settings from storage; here they are passed in directly. The
// tests of storing the user's minutes stay in the app.

final _cairo = Coordinates(30.04, 31.24);
final _istanbul = Coordinates(41.01, 28.98);
final _london = Coordinates(51.51, -0.13);
final _tromso = Coordinates(69.65, 18.96);

List<DateTime> _times(PrayerTimes t) =>
    [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];

List<DateTime> _on(Coordinates place, DateTime day, String country,
        {bool seventh = false, PrayerAdjustments? adjustments}) =>
    _times(prayerTimesFor(place, day,
        miqatParameters(country, seventh: seventh, adjustments: adjustments)));

/// "MM-DDTHH:MM" in UTC, as the fixtures record a time.
String _stamp(DateTime t) => t.toUtc().toIso8601String().substring(5, 16);

String _short(List<DateTime> times) => times.map(_stamp).join(',');

List<DateTime> get _year2027 =>
    [for (var i = 0; i < 365; i++) DateTime(2027, 1, 1 + i)];

void main() {
  // Times the app showed when the high latitude and polar rules were agreed.
  // A difference means a change reached a city it may not have meant to.
  test('the recorded winter and summer times have not moved', () {
    final rows = jsonDecode(
      File('test/fixtures/prayer_regression.json').readAsStringSync(),
    ) as List<dynamic>;
    final actual = <String>[];
    final expected = <String>[];

    for (final row in rows.cast<Map<String, dynamic>>()) {
      final place = Coordinates(
          (row['lat'] as num).toDouble(), (row['lng'] as num).toDouble());
      final shown = _on(place, DateTime.parse(_iso(row['date'] as String)),
              row['country'] as String)
          .map(_stamp);
      final label = '${row['city']} ${row['date']}';
      actual.add('$label ${shown.join(',')}');
      expected.add('$label ${(row['utc'] as List<dynamic>).join(',')}');
    }

    expect(actual, expected);
  });

  group('the seventh of the night', () {
    test('leaves places below 48 degrees alone', () {
      for (final place in [_cairo, _istanbul]) {
        expect(
            [for (final day in _year2027) _on(place, day, 'eg', seventh: true)],
            [for (final day in _year2027) _on(place, day, 'eg')]);
      }
    });

    test('moves Fajr and Isha in a London summer when chosen', () {
      final day = DateTime(2027, 6, 21);
      final angle = _on(_london, day, 'gb');
      final chosen = _on(_london, day, 'gb', seventh: true);

      expect(chosen[0].isAfter(angle[0]), isTrue);
      expect(chosen[5].isBefore(angle[5]), isTrue);
      expect(chosen.sublist(1, 5), angle.sublist(1, 5));
    });
  });

  test('methods with a fixed Isha interval work with the angle rule', () {
    for (final country in ['sa', 'qa']) {
      expect(
          () => _on(_london, DateTime(2027, 6, 21), country), returnsNormally);
    }
  });

  // Recorded before any high latitude work: none of it may reach these.
  test('Cairo, Makkah and Morocco match the whole year of the baseline', () {
    final base = jsonDecode(
      File('test/fixtures/prayer_baseline_2027.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    for (final entry in base.entries) {
      final city = entry.value as Map<String, dynamic>;
      final country = city['country'] as String;
      final place = Coordinates(
          (city['lat'] as num).toDouble(), (city['lng'] as num).toDouble());
      final recorded = city['days'] as Map<String, dynamic>;
      expect({
        for (final day in _year2027)
          '${day.month}-${day.day}': _short(_on(place, day, country)),
      }, recorded, reason: entry.key);
    }
  });

  group('near the poles', () {
    final longyearbyen = Coordinates(78.22, 15.65);
    final south = Coordinates(-72, 2.5);

    test('the times are those of latitude 45 on the same longitude', () {
      for (final place in [_tromso, longyearbyen, south]) {
        final reference =
            Coordinates(place.latitude.isNegative ? -45 : 45, place.longitude);
        for (final day in _year2027) {
          expect(_on(place, day, 'no'), _on(reference, day, 'no'),
              reason: '$day');
        }
      }
    });

    test('Dhuhr and Asr keep apart in the polar night', () {
      for (var day = DateTime(2027, 11);
          day.isBefore(DateTime(2028, 2));
          day = DateTime(day.year, day.month, day.day + 1)) {
        final times = _on(_tromso, day, 'no');
        expect(times[3].difference(times[2]).inMinutes, greaterThan(90),
            reason: '$day');
      }
    });

    test('every day has times that follow one another, up to the line', () {
      for (final country in ['no', 'eg', 'pk', 'sa']) {
        for (final latitude in [65.6, -65.6, 65.8, 78.22]) {
          for (final day in _year2027) {
            final times = _on(Coordinates(latitude, 25), day, country);
            for (var i = 1; i < times.length; i++) {
              expect(times[i].isAfter(times[i - 1]), isTrue,
                  reason: '$country $latitude $day #$i');
            }
          }
        }
      }
    });

    // The old approach swapped reckonings on some date and jumped two hours.
    test('no time jumps from one day to the next', () {
      for (final place in [_tromso, longyearbyen, _london]) {
        final days = [for (final day in _year2027) _on(place, day, 'no')];
        for (var d = 1; d < days.length; d++) {
          for (var i = 0; i < 6; i++) {
            final step =
                days[d][i].difference(days[d - 1][i]) - const Duration(days: 1);
            expect(step.inMinutes.abs(), lessThan(10),
                reason: '${place.latitude} ${_year2027[d]} #$i');
          }
        }
      }
    });

    test('are reported as estimates all year', () {
      TimesEstimate at(Coordinates place, DateTime day) =>
          estimateFor(place, day, miqatParameters('no'));

      for (final day in _year2027) {
        expect(at(_tromso, day), TimesEstimate.all);
        expect(at(_cairo, day), TimesEstimate.none);
      }
      expect(at(_london, DateTime(2027, 6, 21)), TimesEstimate.fajrAndIsha);
      expect(at(_london, DateTime(2027, 1, 15)), TimesEstimate.none);
    });
  });

  test('minutes by hand move only their prayer', () {
    final day = DateTime(2027, 4, 15);
    final calculated = _on(_cairo, day, 'eg');
    final shown = _on(_cairo, day, 'eg',
        adjustments: PrayerAdjustments(fajr: 3, maghrib: -2));

    expect(shown[0], calculated[0].add(const Duration(minutes: 3)));
    expect(shown[4], calculated[4].subtract(const Duration(minutes: 2)));
    expect([shown[1], shown[2], shown[3], shown[5]],
        [calculated[1], calculated[2], calculated[3], calculated[5]]);
  });
}

/// "2027-1-15" as DateTime.parse wants it.
String _iso(String date) =>
    date.split('-').map((p) => p.padLeft(2, '0')).join('-');
