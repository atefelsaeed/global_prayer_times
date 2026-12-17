// Writes test/fixtures/praytimes_reference.json: prayer times calculated by
// praytime.js 3.2.0 (MIT, https://github.com/zarrabi/praytime), pinned in
// package.json and package-lock.json. Run: npm ci && npm run generate
//
// What the file is: a cross-check between two calculators. It is not an
// official table, and not independent evidence that any method is right
// (Decision 27 of global_prayer_times_design).
import { readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { PrayTime } = require('praytime');
const pkg = JSON.parse(readFileSync(new URL('./node_modules/praytime/package.json', import.meta.url)));
const lock = JSON.parse(readFileSync(new URL('./package-lock.json', import.meta.url)));
if (pkg.version !== '3.2.0') throw new Error(`praytime ${pkg.version} installed, 3.2.0 expected`);

// The method definitions the package's tests use (adhan 2.0.0+1 presets).
// praytime.js is given exactly these values; the Dart test checks that they
// still equal the presets, so a copy error here fails the test.
const methods = {
  muslim_world_league: { fajr: 18, isha: 17, minutes: { dhuhr: 1 } },
  egyptian: { fajr: 19.5, isha: 17.5, minutes: { dhuhr: 1 } },
  karachi: { fajr: 18, isha: 18, minutes: { dhuhr: 1 } },
  umm_al_qura: { fajr: 18.5, ishaInterval: 90, minutes: {} },
  dubai: { fajr: 18.2, isha: 18.2, minutes: { sunrise: -3, dhuhr: 3, asr: 3, maghrib: 3 } },
  north_america: { fajr: 15, isha: 15, minutes: { dhuhr: 1 } },
  kuwait: { fajr: 18, isha: 17.5, minutes: {} },
  qatar: { fajr: 18, ishaInterval: 90, minutes: {} },
  singapore: { fajr: 20, isha: 18, minutes: { dhuhr: 1 } },
  turkey: { fajr: 18, isha: 17, minutes: { sunrise: -7, dhuhr: 5, asr: 4, maghrib: 7 } },
};

// The method Miqat 1.4.2 chose per country (test/support/miqat_methods.dart).
const methodFor = (country) => ({
  eg: 'egyptian', sd: 'egyptian', sa: 'umm_al_qura', ae: 'dubai', kw: 'kuwait',
  qa: 'qatar', tr: 'turkey', pk: 'karachi', in: 'karachi', bd: 'karachi',
  af: 'karachi', us: 'north_america', ca: 'north_america', sg: 'singapore',
  my: 'singapore', id: 'singapore', bn: 'singapore',
})[country] ?? 'muslim_world_league';

// Coordinates are public facts, chosen for this file. Nothing here comes from
// AlAdhan or from Miqat's old AlAdhan recordings. Places beyond 65.7° are left
// out: there the package uses its own polar rule, which praytime.js does not
// have, and its own tests cover it.
const places = [
  ['Casablanca', 'ma', 33.57, -7.59], ['Tangier', 'ma', 35.76, -5.83],
  ['London', 'gb', 51.51, -0.13], ['Edinburgh', 'gb', 55.95, -3.19],
  ['Dublin', 'ie', 53.35, -6.26], ['Paris', 'fr', 48.86, 2.35],
  ['Brussels', 'be', 50.85, 4.35], ['Amsterdam', 'nl', 52.37, 4.9],
  ['Berlin', 'de', 52.52, 13.4], ['Vienna', 'at', 48.21, 16.37],
  ['Madrid', 'es', 40.42, -3.7], ['Rome', 'it', 41.9, 12.5],
  ['Athens', 'gr', 37.98, 23.73], ['Copenhagen', 'dk', 55.68, 12.57],
  ['Stockholm', 'se', 59.33, 18.07], ['Oslo', 'no', 59.91, 10.75],
  ['Helsinki', 'fi', 60.17, 24.94], ['Reykjavik', 'is', 64.15, -21.94],
  ['Istanbul', 'tr', 41.01, 28.98], ['Ankara', 'tr', 39.93, 32.86],
  ['Sarajevo', 'ba', 43.86, 18.41], ['Cairo', 'eg', 30.04, 31.24],
  ['Aswan', 'eg', 24.09, 32.9], ['Khartoum', 'sd', 15.5, 32.56],
  ['Makkah', 'sa', 21.42, 39.83], ['Riyadh', 'sa', 24.71, 46.68],
  ['Kuwait City', 'kw', 29.38, 47.99], ['Doha', 'qa', 25.29, 51.53],
  ['Dubai', 'ae', 25.2, 55.27], ['Amman', 'jo', 31.95, 35.93],
  ['Baghdad', 'iq', 33.31, 44.37], ['Algiers', 'dz', 36.75, 3.06],
  ['Tunis', 'tn', 36.81, 10.18], ['Karachi', 'pk', 24.86, 67.0],
  ['Dhaka', 'bd', 23.81, 90.41], ['Kuala Lumpur', 'my', 3.14, 101.69],
  ['Jakarta', 'id', -6.2, 106.85], ['Singapore', 'sg', 1.35, 103.82],
  ['New York', 'us', 40.71, -74.01], ['Toronto', 'ca', 43.65, -79.38],
  ['Sydney', 'au', -33.87, 151.21], ['Cape Town', 'za', -33.92, 18.42],
];

// Out of Ramadan 1448 (about 8 Feb to 9 Mar 2027), across the seasons.
const dates = [[2027, 1, 15], [2027, 3, 20], [2027, 6, 21], [2027, 9, 23], [2027, 12, 21]];

// Settings given to praytime.js on top of the method's values. Its defaults
// differ from the package's: Maghrib 1 minute after sunset, and the middle of
// the night for high latitudes.
const settings = { maghrib: '0 min', asr: 'Standard', highLats: 'AngleBased', midnight: 'Standard', rounding: 'nearest', format: 'x' };

const prayers = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
const cases = [];
for (const [city, country, lat, lng] of places) {
  const method = methodFor(country);
  const m = methods[method];
  for (const date of dates) {
    const pt = new PrayTime();
    pt.adjust({ ...settings, fajr: m.fajr, isha: m.ishaInterval ? `${m.ishaInterval} min` : m.isha })
      .tune(m.minutes).location([lat, lng]).utcOffset(0);
    const t = pt.times(date);
    cases.push({
      city, country, lat, lng, method,
      date: date.map((n, i) => String(n).padStart(i ? 2 : 4, '0')).join('-'),
      utc: prayers.map((p) => new Date(t[p]).toISOString().slice(0, 16) + 'Z'),
    });
  }
}

const out = {
  about: 'Prayer times calculated by praytime.js 3.2.0, for a cross-check between calculators. Not an official table and not independent evidence: praytime.js uses the same textbook formulas, and AlAdhan is built on it.',
  generator: 'tool/praytimes_reference/generate.mjs',
  praytime: {
    version: pkg.version,
    license: pkg.license,
    npm_integrity: lock.packages['node_modules/praytime'].integrity,
    git_tag: 'v3.2.0',
    git_commit: 'c4634a42bf2b97580dda360c12ef17e4bd79c3d6',
    iterations: new PrayTime().settings.iterations,
  },
  settings,
  methods,
  prayers,
  cases,
};
writeFileSync(new URL('../../test/fixtures/praytimes_reference.json', import.meta.url), JSON.stringify(out, null, 1) + '\n');
console.log(`${cases.length} cases written`);
