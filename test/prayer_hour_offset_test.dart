import 'package:adhan/adhan.dart';
import 'package:test/test.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

void main() {
  // The hand correction must survive the Umm al-Qura table alignment.
  for (final (name, method, lat, lng) in [
    ('Umm al-Qura in Makkah', CalculationMethod.umm_al_qura, 21.4225, 39.8262),
    ('another method', CalculationMethod.muslim_world_league, 33.57, -7.59),
  ]) {
    test('an hour less moves every time by an hour: $name', () {
      final at = Coordinates(lat, lng);
      final day = DateTime(2026, 12, 14);
      final plain = prayerTimesFor(at, day, method.getParameters());
      final params = method.getParameters()
        ..adjustments = PrayerAdjustments(
          fajr: -60,
          sunrise: -60,
          dhuhr: -60,
          asr: -60,
          maghrib: -60,
          isha: -60,
        );
      final moved = prayerTimesFor(at, day, params);

      const hour = Duration(hours: 1);
      expect(plain.fajr.difference(moved.fajr), hour);
      expect(plain.sunrise.difference(moved.sunrise), hour);
      expect(plain.dhuhr.difference(moved.dhuhr), hour);
      expect(plain.asr.difference(moved.asr), hour);
      expect(plain.maghrib.difference(moved.maghrib), hour);
      expect(plain.isha.difference(moved.isha), hour);
    });
  }
}
