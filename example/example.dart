import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

/// Today's times in Cairo, Makkah and Tromsø, with the estimate flag.
///
/// The method is the caller's choice: this package does not say which method
/// any country officially uses.
void main() {
  final today = DateTime.now();
  final places = {
    'Cairo': (Coordinates(30.0444, 31.2357), CalculationMethod.egyptian),
    'Makkah': (Coordinates(21.4225, 39.8262), CalculationMethod.umm_al_qura),
    'Tromsø': (
      Coordinates(69.6492, 18.9553),
      CalculationMethod.muslim_world_league
    ),
  };

  for (final MapEntry(key: name, value: (place, method)) in places.entries) {
    final params = prayerParameters(
      method: method,
      madhab: Madhab.shafi,
      highLatitudeRule: HighLatitudeRule.twilight_angle,
    );
    final times = prayerTimesFor(place, today, params);
    final estimate = estimateFor(place, today, params);
    print('$name (${estimate.name}): '
        'Fajr ${times.fajr.toUtc()}, Dhuhr ${times.dhuhr.toUtc()}, '
        'Maghrib ${times.maghrib.toUtc()}, Isha ${times.isha.toUtc()} (UTC)');
  }
}
