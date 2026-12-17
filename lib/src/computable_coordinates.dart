import 'package:adhan/adhan.dart';

/// From here to the poles the sun stays up, or down, for part of the year. The
/// Muslim World League's Fiqh Council draws the line at 66 degrees; it is drawn
/// a little lower here because at 65.73 the sun already stays up all night.
const double polarLatitude = 65.7;

/// The latitude whose times are used beyond [polarLatitude].
const double polarReferenceLatitude = 45;

/// Where to calculate the times for [place]: the place itself, or, near the
/// poles, the same longitude at [polarReferenceLatitude].
///
/// This is the Council's ruling (9th session, 1406 AH, reaffirmed in the 19th):
/// all the times there are taken by the clock from those of latitude 45. It
/// holds the whole year, so no day jumps from one reckoning to the other.
Coordinates computableCoordinates(Coordinates place) {
  if (place.latitude.abs() < polarLatitude) return place;
  return Coordinates(
    place.latitude.isNegative
        ? -polarReferenceLatitude
        : polarReferenceLatitude,
    place.longitude,
  );
}
