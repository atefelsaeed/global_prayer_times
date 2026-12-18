import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';
import 'package:global_prayer_times/src/asr_at_noon.dart';
import 'package:test/test.dart';

void main() {
  // Same values as the NOAA formulas (global_prayer_times_data, tools/noaa_sun.py).
  test('the declination matches the NOAA formulas', () {
    expect(solarDeclination(DateTime.utc(2027, 6, 21, 12)),
        closeTo(23.4375, 0.001));
    expect(solarDeclination(DateTime.utc(2027, 12, 22, 12)),
        closeTo(-23.4365, 0.001));
    expect(solarDeclination(DateTime.utc(2027, 3, 20, 15)),
        closeTo(-0.0892, 0.001));
  });

  test('a longer shadow is a lower sun', () {
    expect(asrAltitude(30, 0, 2), lessThan(asrAltitude(30, 0, 1)));
    // At the equator on the equinox the noon shadow is nil: atan(1/1) = 45.
    expect(asrAltitude(0, 0, 1), closeTo(45, 1e-9));
  });

  // NOAA and praytime.js both give 14:18Z; adhan 2.0.0+1 alone gives 14:23Z.
  test('Reykjavik in January takes Asr from the noon shadow', () {
    final params = CalculationMethod.muslim_world_league.getParameters()
      ..madhab = Madhab.shafi;
    final t = prayerTimesFor(
        Coordinates(64.15, -21.94), DateTime(2027, 1, 15), params);
    final asr = t.asr.toUtc();
    expect(asr.hour * 60 + asr.minute, closeTo(14 * 60 + 18, 1));
  });

  test('the Asr minutes by hand still add on top', () {
    final day = DateTime(2027, 1, 15);
    final place = Coordinates(64.15, -21.94);
    final params = CalculationMethod.muslim_world_league.getParameters();
    final plain = prayerTimesFor(place, day, params).asr;
    final moved = prayerTimesFor(
            place, day, params..adjustments = PrayerAdjustments(asr: 3))
        .asr;
    expect(moved.difference(plain).inMinutes, 3);
  });
}
