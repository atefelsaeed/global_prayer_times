import 'package:adhan/adhan.dart';
import 'package:test/test.dart';
import 'package:global_prayer_times/global_prayer_times.dart';

void main() {
  final makkah = Coordinates(21.4225, 39.8262);

  int ishaGap(CalculationMethod method, DateTime date, {bool? ramadan}) {
    final t =
        prayerTimesFor(makkah, date, method.getParameters(), ramadan: ramadan);
    return t.isha.difference(t.maghrib).inMinutes;
  }

  test('Umm al-Qura waits two hours for Isha in Ramadan only', () {
    const method = CalculationMethod.umm_al_qura;
    expect(ishaGap(method, DateTime(2027, 2, 7)), 90);
    expect(ishaGap(method, DateTime(2027, 2, 8)), 120);
    expect(ishaGap(method, DateTime(2027, 3, 8)), 120);
    expect(ishaGap(method, DateTime(2027, 3, 10)), 90);
  });

  // AlAdhan, method 4, Makkah: Maghrib 18:16 and Isha 20:16 (UTC+3).
  test('matches the published Makkah times', () {
    final t = prayerTimesFor(makkah, DateTime(2027, 2, 10),
        CalculationMethod.umm_al_qura.getParameters());
    DateTime riyadh(DateTime d) => d.toUtc().add(const Duration(hours: 3));
    expect(riyadh(t.maghrib).hour * 60 + riyadh(t.maghrib).minute,
        closeTo(18 * 60 + 16, 2));
    expect(riyadh(t.isha).hour * 60 + riyadh(t.isha).minute,
        closeTo(20 * 60 + 16, 2));
  });

  test('the caller can say a day is in Ramadan', () {
    const method = CalculationMethod.umm_al_qura;
    expect(ishaGap(method, DateTime(2027, 2, 7), ramadan: true), 120);
  });

  test('other methods are left alone', () {
    final params = CalculationMethod.egyptian.getParameters();
    final date = DateTime(2027, 2, 10);
    expect(
      prayerTimesFor(makkah, date, params).isha,
      PrayerTimes(makkah, DateComponents.from(date), params).isha,
    );
  });

  test("the caller's parameters are not changed", () {
    final params = CalculationMethod.umm_al_qura.getParameters();
    prayerTimesFor(makkah, DateTime(2027, 2, 10), params);
    expect(params.ishaInterval, 90);
  });
}
