/// How far a day's prayer times can be taken as calculated from the sun.
enum TimesEstimate {
  /// All of them are.
  none,

  /// The twilight of Fajr or Isha does not end or begin here as the method
  /// asks, so the high latitude rule set them.
  fajrAndIsha,

  /// The sun does not rise or set here: every time is borrowed from a lower
  /// latitude.
  all;

  /// The key of the sentence that tells the user, or null when there is
  /// nothing to tell.
  ///
  /// These are Miqat's translation keys and mean nothing to other apps; switch
  /// on the value instead. It will be removed in 0.2.0.
  @Deprecated('Switch on the TimesEstimate value; removed in 0.2.0.')
  String? get messageKey => switch (this) {
        TimesEstimate.none => null,
        TimesEstimate.fajrAndIsha => 'estimatedFajrIsha',
        TimesEstimate.all => 'estimatedAll',
      };
}
