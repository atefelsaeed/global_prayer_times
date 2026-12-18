# Umm al-Qura formula (vendored)

`umm_al_qura.dart` is copied from
<https://github.com/tswq-dev/ontime-prayer> (`ports/dart`), commit
`70dce4046bebbd381e7c4a47ebed7f95991fe7a7`, MIT licence (see `LICENSE`).

It is an unofficial reconstruction of the calculation behind the official
Umm al-Qura calendar website. Miqat's `umm_al_qura_test.dart` checks it
against a sample of the site outputs that project published; that check is
not in this package yet (see the main README).

Since 0.1.1 it is run through `dart format`; only whitespace changed (checked by
comparing the file with all whitespace removed). Do not edit it otherwise:
copy a newer version over it, format it, and run the tests.
