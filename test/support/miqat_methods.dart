import 'package:adhan/adhan.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

/// The method Miqat 1.4.2 picks for a country (`PrayerMethod.forCountry`),
/// copied here so the regression fixtures recorded from the app can be
/// replayed. It is a record of what the app did, not a claim about which
/// method a country officially uses.
CalculationMethod miqatMethodFor(String country) => switch (country) {
      'eg' || 'sd' => CalculationMethod.egyptian,
      'sa' => CalculationMethod.umm_al_qura,
      'ae' => CalculationMethod.dubai,
      'kw' => CalculationMethod.kuwait,
      'qa' => CalculationMethod.qatar,
      'tr' => CalculationMethod.turkey,
      'pk' || 'in' || 'bd' || 'af' => CalculationMethod.karachi,
      'us' || 'ca' => CalculationMethod.north_america,
      'sg' || 'my' || 'id' || 'bn' => CalculationMethod.singapore,
      _ => CalculationMethod.muslim_world_league,
    };

/// Miqat's defaults: Shafi'i Asr, the angle rule unless the seventh of the
/// night is chosen, and no corrections by hand unless given.
CalculationParameters miqatParameters(String country,
        {bool seventh = false, PrayerAdjustments? adjustments}) =>
    prayerParameters(
      method: miqatMethodFor(country),
      madhab: Madhab.shafi,
      highLatitudeRule: seventh
          ? HighLatitudeRule.seventh_of_the_night
          : HighLatitudeRule.twilight_angle,
      adjustments: adjustments,
    );
