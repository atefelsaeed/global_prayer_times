import 'package:adhan/adhan.dart';

/// The calculation parameters of [method], set up the way every time in the
/// engine expects them.
///
/// [adjustments] are the user's own corrections; left out, the method's
/// calculated times are used as they are.
CalculationParameters prayerParameters({
  required CalculationMethod method,
  required Madhab madhab,
  required HighLatitudeRule highLatitudeRule,
  PrayerAdjustments? adjustments,
}) {
  final params = method.getParameters();
  params.madhab = madhab;
  params.highLatitudeRule = highLatitudeRule;
  // The angle rule reads both angles, and the methods that put Isha a fixed
  // time after Maghrib have none for it. Their Isha does not use this one.
  params.ishaAngle ??= params.fajrAngle;
  if (adjustments != null) params.adjustments = adjustments;
  return params;
}
