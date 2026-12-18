import 'dart:math';

/// The sun's declination, in degrees, at [utc] (Meeus, "Astronomical
/// Algorithms", low-accuracy solar position; within about 0.01°).
double solarDeclination(DateTime utc) {
  final jd = utc.millisecondsSinceEpoch / 86400000 + 2440587.5;
  final t = (jd - 2451545.0) / 36525;
  final l0 = 280.46646 + t * (36000.76983 + 0.0003032 * t);
  final m = _rad(357.52911 + t * (35999.05029 - 0.0001537 * t));
  final c = (1.914602 - t * (0.004817 + 0.000014 * t)) * sin(m) +
      (0.019993 - 0.000101 * t) * sin(2 * m) +
      0.000289 * sin(3 * m);
  final omega = _rad(125.04 - 1934.136 * t);
  final lambda = _rad(l0 + c - 0.00569 - 0.00478 * sin(omega));
  final epsilon0 = 23 +
      (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  final epsilon = _rad(epsilon0 + 0.00256 * cos(omega));
  return _deg(asin(sin(epsilon) * sin(lambda)));
}

/// The sun's altitude, in degrees, when the shadow of an object is
/// [shadowLength] times its length plus its shadow at noon: the Asr altitude.
///
/// [declination] must be the sun's declination at noon (solar transit), as
/// the definition of Asr is about the noon shadow. adhan 2.0.0+1 passes the
/// declination at 0h UTC instead, which moves Asr by 2 to 5 minutes from
/// about 53° in winter.
double asrAltitude(double latitude, double declination, int shadowLength) {
  final noonShadow = tan(_rad((latitude - declination).abs()));
  return _deg(atan(1 / (shadowLength + noonShadow)));
}

double _rad(double degrees) => degrees * pi / 180;
double _deg(double radians) => radians * 180 / pi;
