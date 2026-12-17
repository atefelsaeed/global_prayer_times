import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';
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
  final correction =
      ummAlQuraCorrection(base, place, day, ramadan: inRamadan);
  return _calculate(
      place, day, _copy(dated, adjustments: _sum(own, correction)));
}

/// The library's times of [day].
///
/// The library rounds each time in the device's local time. On the night the
/// device's clock goes back, one hour happens twice and a time in its second
/// pass comes out an hour early, which a city chosen abroad can easily hit.
/// Around that night the day is calculated two weeks away from the change and
/// brought back, which gives the same instants. Those times are in UTC.
PrayerTimes _calculate(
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
