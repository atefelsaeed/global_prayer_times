import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/src/computable_coordinates.dart';
import 'package:global_prayer_times/src/prayer_times_for_date.dart';
import 'package:global_prayer_times/src/times_estimate.dart';

/// Which of the times of [date] at [place] are an estimate.
TimesEstimate estimateFor(
  Coordinates place,
  DateTime date,
  CalculationParameters params,
) {
  if (!identical(computableCoordinates(place), place)) {
    return TimesEstimate.all;
  }

  // The library does not say when its high latitude rule stepped in. It did if
  // the loosest rule, half of the night and the library's default, gives
  // another Fajr or Isha.
  final shown = prayerTimesFor(place, date, params);
  final loose = prayerTimesFor(
    place,
    date,
    CalculationParameters(
      method: params.method,
      fajrAngle: params.fajrAngle,
      maghribAngle: params.maghribAngle,
      ishaAngle: params.ishaAngle,
      ishaInterval: params.ishaInterval,
      madhab: params.madhab,
      adjustments: params.adjustments,
      methodAdjustments: params.methodAdjustments,
    ),
  );
  return shown.fajr == loose.fajr && shown.isha == loose.isha
      ? TimesEstimate.none
      : TimesEstimate.fajrAndIsha;
}

/// The strongest estimate among [days] days from [start].
TimesEstimate worstEstimate(
  Coordinates place,
  DateTime start,
  int days,
  CalculationParameters params,
) {
  var worst = TimesEstimate.none;
  for (var i = 0; i < days && worst != TimesEstimate.all; i++) {
    final day = DateTime(start.year, start.month, start.day + i);
    final estimate = estimateFor(place, day, params);
    if (estimate.index > worst.index) worst = estimate;
  }
  return worst;
}
