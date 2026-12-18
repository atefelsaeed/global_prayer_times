import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/src/third_party/umm_al_qura/umm_al_qura.dart'
    as official;

/// Saudi Arabia keeps one clock, three hours ahead of UTC.
const int _saudiOffset = 3;

/// Larger differences would mean something is wrong, not a rounding gap.
const int _largestCorrection = 5;

/// Moves [base] onto the times the official Umm al-Qura calendar shows, which
/// differ from the library's by a minute here and there.
///
/// Returns null when there is nothing to move: another method, or a place
/// outside the box around Saudi Arabia.
PrayerAdjustments? ummAlQuraCorrection(
  PrayerTimes base,
  Coordinates coordinates,
  DateTime day, {
  required bool ramadan,
}) {
  final params = base.calculationParameters;
  final lat = coordinates.latitude;
  final lng = coordinates.longitude;
  if (params.method != CalculationMethod.umm_al_qura ||
      lat < 16 ||
      lat > 33 ||
      lng < 34.5 ||
      lng > 56) {
    return null;
  }

  final times = official.UmmAlQura.prayerTimes(
    '${day.year}-${day.month}-${day.day}',
    official.UmmAlQura.siteCoordinate(lat),
    official.UmmAlQura.siteCoordinate(lng),
    ramadan: ramadan,
  );
  if (times == null) return null;

  int minutes(String clock, DateTime from) {
    final parts = clock.split(':');
    final at = DateTime.utc(day.year, day.month, day.day,
        int.parse(parts[0]) - _saudiOffset, int.parse(parts[1]));
    final difference = at.difference(from.toUtc()).inMinutes;
    return difference.abs() > _largestCorrection ? 0 : difference;
  }

  return PrayerAdjustments(
    fajr: minutes(times.fajr, base.fajr),
    sunrise: minutes(times.sunrise, base.sunrise),
    dhuhr: minutes(times.dhuhr, base.dhuhr),
    // The official calendar has no Hanafi Asr.
    asr: params.madhab == Madhab.shafi ? minutes(times.asr, base.asr) : 0,
    maghrib: minutes(times.maghrib, base.maghrib),
    isha: minutes(times.isha, base.isha),
  );
}
