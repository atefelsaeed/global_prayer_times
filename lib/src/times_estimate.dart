/// How far a day's prayer times can be taken as calculated from the sun.
enum TimesEstimate {
  /// All of them are.
  none,

  /// The twilight of Fajr or Isha does not end or begin here as the method
  /// asks, so the high latitude rule set them.
  fajrAndIsha,

  /// The sun does not rise or set here: every time is borrowed from a lower
  /// latitude.
  all,
}
