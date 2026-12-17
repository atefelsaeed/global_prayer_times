# praytimes_reference

Generates `test/fixtures/praytimes_reference.json`. The file holds prayer
times calculated by **praytime.js 3.2.0** for 42 places on 5 dates of 2027.

```sh
npm ci            # installs exactly praytime 3.2.0 (package-lock.json pins it by integrity hash)
npm run generate  # rewrites the fixture; the output is the same on every run
```

## What the file is, and what it is not

- It is a **cross-check between two calculators**:
  `test/praytimes_cross_check_test.dart` compares the package with it.
- It is **not an official table**, and not evidence that any method is right
  for any country.
- It is **not independent** of the package's method:
  - Both calculators use the same textbook formulas.
  - AlAdhan is built on praytime.js, so AlAdhan does not count as a third
    opinion either.
- Nothing in it comes from AlAdhan or from Miqat's old AlAdhan recordings. The
  coordinates are public facts written in `generate.mjs`.

## Settings

praytime.js is given each method's values from the adhan 2.0.0+1 presets. The
test checks that those values still match the presets.

On top of them, `generate.mjs` sets:

- **Maghrib `0 min`.** The library default is 1 minute after sunset.
- **High latitudes `AngleBased`.** The library default is `NightMiddle`; the
  package's rule here is adhan's `twilight_angle`.
- **Standard Asr** and rounding to the nearest minute.
- **`iterations`** stays at the library default, 1.

Two parts of the package are not compared, because they are the package's own
rules and have their own tests:

- **Places beyond 65.7°.** The package uses its polar rule there.
- **Umm al-Qura's correction and Ramadan rule.** Only the base 18.5° / 90 min
  is compared.

## Licence

praytime.js is MIT, Copyright (c) 2007-2025 Hamid Zarrabi-Zadeh
(https://github.com/zarrabi/praytime, tag v3.2.0, commit c4634a42).

Its code is not copied into this repository: `node_modules/` is not committed.
Anyone who copies the code must keep its MIT notice. The generated times are
outputs of running it.
