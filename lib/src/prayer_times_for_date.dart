import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:global_prayer_times/src/asr_at_noon.dart';
import 'package:global_prayer_times/src/computable_coordinates.dart';
import 'package:global_prayer_times/src/umm_al_qura_times.dart';

/// Umm al-Qura puts Isha this long after Maghrib in Ramadan, not the usual 90.
const int _ummAlQuraRamadanIsha = 120;

/// A seventh of the night is a rule for high latitudes. Chosen or not, it is
/// left alone below this, where it would move ordinary summer times.
const double highLatitude = 48;

/// How far a day is moved to calculate it clear of the device's clock change.
const int _clearOfClockChange = 14;

/// The prayer times of [date]. Every calculation goes through here, so a rule
/// that depends on the date reaches the screens and the adhan alike.
///
/// [ramadan] says the day is in Ramadan when the caller knows better than the
/// calendar, as the imsakiya does after the user moves the first day.
PrayerTimes prayerTimesFor(
  Coordinates coordinates,
  DateTime date,
  CalculationParameters params, {
  bool? ramadan,
}) {
  final day = DateTime(date.year, date.month, date.day);
  final place = computableCoordinates(coordinates);
  if (params.highLatitudeRule == HighLatitudeRule.seventh_of_the_night &&
      place.latitude.abs() < highLatitude) {
    params = _copy(params, rule: HighLatitudeRule.twilight_angle);
  }
  if (params.method != CalculationMethod.umm_al_qura) {
    return _calculate(place, day, params);
  }

  final inRamadan = ramadan ?? HijriCalendar.fromDate(day).hMonth == 9;
  // The official table is compared without the user's own correction, which
  // is added back on top of it.
  final own = params.adjustments;
  final dated = _copy(params,
      ishaInterval: inRamadan ? _ummAlQuraRamadanIsha : null,
      adjustments: PrayerAdjustments());
  final base = _calculate(place, day, dated);
  final correction = ummAlQuraCorrection(base, place, day, ramadan: inRamadan);
  return _calculate(
      place, day, _copy(dated, adjustments: _sum(own, correction)));
}

/// The library's times of [day], with Asr taken from the noon shadow.
PrayerTimes _calculate(
  Coordinates place,
  DateTime day,
  CalculationParameters params,
) {
  final fix = _asrFix(place, day, params);
  if (fix == 0) return _library(place, day, params);
  return _library(
    place,
    day,
    _copy(params,
        adjustments: _sum(params.adjustments, PrayerAdjustments(asr: fix))),
  );
}

/// Asr has adhan's own rounding of the library's afternoon, so the
/// correction is a whole number of minutes.
const int _largestAsrFix = 15;

/// Minutes to add to the library's Asr so it is the time the shadow reaches
/// its Asr length, measured with the sun's declination at noon.
///
/// adhan 2.0.0+1 measures the noon shadow with the declination at 0h UTC.
/// The library's own hour-angle routine is reused, through Isha with a
/// negative angle (an altitude above the horizon after transit), so the
/// rest of the calculation is the library's.
int _asrFix(Coordinates place, DateTime day, CalculationParameters params) {
  CalculationParameters probe(double ishaAngle) => CalculationParameters(
        method: CalculationMethod.other,
        fajrAngle: 18,
        ishaAngle: ishaAngle,
        ishaInterval: 0,
        madhab: params.madhab,
        // Keeps the library's night rules away from the afternoon.
        highLatitudeRule: HighLatitudeRule.middle_of_the_night,
        adjustments: PrayerAdjustments(),
        methodAdjustments: PrayerAdjustments(),
      );

  final library = _library(place, day, probe(18));
  final shadow = params.madhab == Madhab.hanafi ? 2 : 1;
  final altitude = asrAltitude(
      place.latitude, solarDeclination(library.dhuhr.toUtc()), shadow);
  final noon = _library(place, day, probe(-altitude)).isha;
  if (!noon.isAfter(library.dhuhr) || !noon.isBefore(library.maghrib)) {
    return 0;
  }
  final fix = noon.difference(library.asr).inMinutes;
  return fix.abs() > _largestAsrFix ? 0 : fix;
}

/// The library's times of [day].
///
/// The library rounds each time in the device's local time. On the night the
/// device's clock goes back, one hour happens twice and a time in its second
/// pass comes out an hour early, which a city chosen abroad can easily hit.
/// Around that night the day is calculated two weeks away from the change and
/// brought back, which gives the same instants. Those times are in UTC.
PrayerTimes _library(
  Coordinates place,
  DateTime day,
  CalculationParameters params,
) {
  final components = DateComponents.from(day);
  if (!_deviceClockGoesBackNear(day)) {
    return PrayerTimes(place, components, params);
  }

  const shift = Duration(days: _clearOfClockChange);
  final m = shift.inMinutes;
  return PrayerTimes.utcOffset(
    place,
    components,
    _copy(
      params,
      adjustments: _sum(
        params.adjustments,
        PrayerAdjustments(
            fajr: m, sunrise: m, dhuhr: m, asr: m, maghrib: m, isha: m),
      ),
    ),
    -shift,
  );
}

/// Whether the device's clock goes back within the days a time of [day] can
/// fall on, wherever on earth it is calculated.
bool _deviceClockGoesBackNear(DateTime day) =>
    DateTime(day.year, day.month, day.day - 3).timeZoneOffset >
    DateTime(day.year, day.month, day.day + 4).timeZoneOffset;

PrayerAdjustments _sum(PrayerAdjustments a, PrayerAdjustments? b) =>
    PrayerAdjustments(
      fajr: a.fajr + (b?.fajr ?? 0),
      sunrise: a.sunrise + (b?.sunrise ?? 0),
      dhuhr: a.dhuhr + (b?.dhuhr ?? 0),
      asr: a.asr + (b?.asr ?? 0),
      maghrib: a.maghrib + (b?.maghrib ?? 0),
      isha: a.isha + (b?.isha ?? 0),
    );

/// A copy, so the caller's parameters stay good for the other days.
CalculationParameters _copy(
  CalculationParameters p, {
  int? ishaInterval,
  PrayerAdjustments? adjustments,
  HighLatitudeRule? rule,
}) =>
    CalculationParameters(
      method: p.method,
      fajrAngle: p.fajrAngle,
      maghribAngle: p.maghribAngle,
      ishaAngle: p.ishaAngle,
      ishaInterval: ishaInterval ?? p.ishaInterval,
      madhab: p.madhab,
      highLatitudeRule: rule ?? p.highLatitudeRule,
      adjustments: adjustments ?? p.adjustments,
      methodAdjustments: p.methodAdjustments,
    );
