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
  texts/words.py     helper script that turns a word list into Dart code
```

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 2.17 or newer).

```
git clone https://github.com/anazeus1/vocabapp.git
cd vocabapp
flutter pub get
flutter run
```

## Supabase setup

The app stores the vocabulary and each user's progress (wrong words, test results) in Supabase, protected by row level security.

1. Create a Supabase project.
2. In the SQL editor, run `supabase/migrations/20261126160000_init_vocab_schema.sql`, then `supabase/seed.sql` (it is generated from the old hardcoded data with `python3 tools/generate_seed.py`).
3. Run the app with your project URL and anon key:

```
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

The anon key is meant to be public. Never put the service role key in the app.

## Run the tests

```
flutter test
```

## Roadmap

- Fix text encoding problems in some German words (umlauts and ß)
- Unit tests for the word and lesson models
- Move the vocabulary out of Dart code into a data file
- Clean up lint warnings
