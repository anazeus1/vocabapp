# vocabapp

A Flutter app for learning German vocabulary (English to German), organised the way a German course is: by level, then by lesson.

https://github.com/anazeus1/vocabapp/assets/57845371/cc3c8364-e2d9-4309-b0b3-1fe1795fe0bc

## Features

- Levels (A1.1 and up), each with colour-coded lessons such as greetings, jobs, family and furniture
- Word lists with the German article, plural and word type (noun, verb, other)
- Self-test mode: translate a word and get instant feedback
- A "wrong words" list so you can repeat what you missed
- Sign up, login and password reset with Supabase

## Project structure

```
lib/
  main.dart          app entry point and Supabase setup
  model/             Word, Lesson, Level and Test classes
  page/              screens (login, levels, lessons, word list, tests)
  helpers/utils.dart the built-in vocabulary data
assets/
  texts/             source word lists and learning tips
  texts/words.py     helper script that prints translated noun and verb lists
```

## Getting started

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).

The checked-in `pubspec.lock` requires Flutter 3.24+ and Dart 3.5+, but
`pubspec.yaml` still declares Dart `<3.0.0`. The SDK constraints need to be
aligned before the commands below can reproduce the checked-in dependency set.

```
git clone https://github.com/anazeus1/vocabapp.git
cd vocabapp
flutter pub get
flutter run
```

The app starts Supabase before rendering its first screen. On `main`,
`Supabase.initialize` in `lib/main.dart` has no project settings. For a local
run, supply your project's URL and client-side anon key there. Do not use a
service-role key in the app.

## Run the tests

```
flutter test
```

The Python vocabulary helper has a separate offline test suite. From the
repository root, run:

```sh
python3 -B -m unittest discover -s tests -v
```

These tests use a fake translator, so they do not need Flutter, a Supabase
project, or a connection to a translation service.

## Roadmap

- Fix text encoding problems in some German words (umlauts and ß)
- Unit tests for the word and lesson models
- Move the vocabulary out of Dart code into a data file
- Clean up lint warnings
