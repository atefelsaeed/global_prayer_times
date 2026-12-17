import 'dart:convert';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';
import 'package:test/test.dart';

import 'support/miqat_methods.dart';

/// Cross-check against a second calculator: praytime.js 3.2.0 (MIT), whose
/// times are in test/fixtures/praytimes_reference.json and are made by
/// tool/praytimes_reference/generate.mjs.
///
/// This is not an official table and not independent evidence that a method
/// is right. Both calculators use the same textbook formulas. It catches a
/// broken calculation core, a wrong method value, or a wrong day.
///
/// Every time must agree to within [tolerance] minutes, except the Asr gaps
/// listed in [knownAsrGaps], which must stay exactly as recorded.
const tolerance = 1;

/// adhan 2.0.0+1 computes the Asr shadow with the sun's declination at 0h UTC
/// (`SolarTime.afternoon` uses `_solar.declination`), not at noon. praytime.js
/// and the NOAA formulas use the noon value. Where the sun stays low and moves
/// slowly, as from about 53° in winter, the gap reaches 2 to 5 minutes. In
/// September the declination falls, so the sign flips. With the declination at
/// 0h, the NOAA formulas give the package's own times (Reykjavik 14:23Z,
/// Oslo 12:37Z on 2027-01-15). Recorded here so a change is seen, not hidden.
const knownAsrGaps = {
  'Dublin 2027-01-15': 2,
  'Dublin 2027-09-23': -2,
  'Copenhagen 2027-03-20': 2,
  'Stockholm 2027-01-15': 2,
  'Oslo 2027-01-15': 2,
  'Oslo 2027-03-20': 2,
  'Helsinki 2027-01-15': 2,
  'Reykjavik 2027-01-15': 5,
  'Reykjavik 2027-03-20': 2,
  'Reykjavik 2027-09-23': -2,
};

void main() {
  final doc = jsonDecode(
    File('test/fixtures/praytimes_reference.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final cases = (doc['cases'] as List).cast<Map<String, dynamic>>();
  final prayers = (doc['prayers'] as List).cast<String>();

  test('the fixture comes from praytime.js 3.2.0', () {
    expect(doc['praytime']['version'], '3.2.0');
    expect(doc['praytime']['license'], 'MIT');
    expect(doc['settings']['highLats'], 'AngleBased');
    expect(doc['settings']['maghrib'], '0 min');
    expect(cases, hasLength(210));
  });

  test('praytime.js was given the same method values as the presets', () {
    final methods = doc['methods'] as Map<String, dynamic>;
    for (final MapEntry(key: name, value: m) in methods.entries) {
      final preset = CalculationMethod.values.byName(name).getParameters();
      expect(m['fajr'], preset.fajrAngle, reason: name);
      if (m['ishaInterval'] != null) {
        expect(m['ishaInterval'], preset.ishaInterval, reason: name);
      } else {
        expect(m['isha'], preset.ishaAngle, reason: name);
      }
      final minutes = (m['minutes'] as Map).cast<String, int>();
      final a = preset.methodAdjustments;
      expect(
        [a.fajr, a.sunrise, a.dhuhr, a.asr, a.maghrib, a.isha],
        prayers.map((p) => minutes[p] ?? 0).toList(),
        reason: name,
      );
    }
  });

  test('every time agrees with praytime.js 3.2.0', () {
    final wrong = <String>[];
    final seenKnown = <String>{};
    for (final c in cases) {
      final date = (c['date'] as String).split('-').map(int.parse).toList();
      final country = c['country'] as String;
      var params = miqatParameters(country);
      expect(params.method.name, c['method'], reason: c['city']);
      if (params.method == CalculationMethod.umm_al_qura) {
        // The base calculation only. The official-calendar correction and the
        // Ramadan rule are the package's own; their tests are elsewhere.
        params = CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 18.5,
          ishaAngle: 18.5,
          ishaInterval: 90,
        )
          ..madhab = Madhab.shafi
          ..highLatitudeRule = HighLatitudeRule.twilight_angle;
      }
      final t = prayerTimesFor(
        Coordinates((c['lat'] as num).toDouble(), (c['lng'] as num).toDouble()),
        DateTime(date[0], date[1], date[2]),
        params,
      );
      final ours = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      final key = '${c['city']} ${c['date']}';
      for (var i = 0; i < prayers.length; i++) {
        final reference =
            DateTime.parse((c['utc'][i] as String).replaceFirst('Z', ':00Z'));
        final gap = ours[i].toUtc().difference(reference).inMinutes;
        final known = prayers[i] == 'asr' ? knownAsrGaps[key] : null;
        if (known != null) {
          seenKnown.add(key);
          if (gap != known) {
            wrong.add('$key asr: $gap minutes, recorded $known');
          }
        } else if (gap.abs() > tolerance) {
          wrong.add('$key ${prayers[i]}: $gap minutes');
        }
      }
    }
    expect(wrong, isEmpty);
    expect(seenKnown, knownAsrGaps.keys.toSet(),
        reason: 'every recorded gap must still exist in the fixture');
  });
}
