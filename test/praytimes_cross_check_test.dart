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
/// Every time must agree to within [tolerance] minutes, Asr included.
///
/// Until 0.1.1, Asr was taken from adhan 2.0.0+1, which measures the noon
/// shadow with the sun's declination at 0h UTC; from about 53° in winter it
/// differed from praytime.js by 2 to 5 minutes (Reykjavik 5 on 2027-01-15).
/// The package now measures it at noon, and those gaps are within 1 minute.
const tolerance = 1;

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
        if (gap.abs() > tolerance) {
          wrong.add('$key ${prayers[i]}: $gap minutes');
        }
      }
    }
    expect(wrong, isEmpty);
  });
}
