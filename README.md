# DengueGuard – Dengue Symptom Tracker & Home Safety Checklist

HICT 31033 – Mobile App Individual Project  
Flutter + SQLite (offline, all data stays on the phone).

> DengueGuard gives advice only. It does **not** diagnose.

## Features
1. **Log** – daily temperature + symptoms (headache, body pain, rash, vomiting) and danger signs.
2. **Warning alert** – full-screen red warning + *Call Emergency* button when a danger sign is saved.
3. **Timeline** – fever-day counter, 7-day temperature chart, history list.
4. **Home checklist** – weekly mosquito-breeding-place checklist + weekly reminder.
5. **Tips** – rest, fluids, medicine to avoid, when to see a doctor.

## Project structure
```
lib/
  main.dart                 app + bottom navigation
  constants.dart            emergency number (1990), fever threshold (38.0 °C)
  models.dart               DailyLog, symptom and danger-sign definitions
  logic.dart                fever-day counting
  db.dart                   SQLite (daily_logs, checklist, settings)
  notification_service.dart weekly reminder
  screens/                  log, warning, timeline, checklist, tips
  widgets/temp_chart.dart   7-day line chart (CustomPainter)
test/logic_test.dart        unit tests
```

## How to run
1. Install Flutter (https://docs.flutter.dev/get-started/install) and run `flutter doctor`.
2. In this folder, generate the platform folders (first time only):
   ```
   flutter create . --project-name dengue_guard --platforms=android,ios
   ```
   (this will NOT overwrite `lib/` or `pubspec.yaml` contents you already have; if it asks, keep ours.)
3. **Android setup** (needed by the notification plugin):
   - `android/app/src/main/AndroidManifest.xml` – inside `<manifest>` add:
     ```xml
     <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
     <queries>
       <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
     </queries>
     ```
   - `android/app/build.gradle.kts` (or `build.gradle`):
     ```kotlin
     android { compileOptions { isCoreLibraryDesugaringEnabled = true } }
     dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
     ```
     (Groovy version: `coreLibraryDesugaringEnabled true` and `coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`.)
4. Run:
   ```
   flutter pub get
   flutter test
   flutter run
   ```

## Notes
- Emergency number is `1990` (Suwa Seriya, Sri Lanka). Change it in `lib/constants.dart`.
- Fever day = temperature ≥ 38.0 °C. Fever days up to 2 days apart count as one episode.
- Danger signs: severe stomach pain, vomiting again and again, bleeding, extreme tiredness/restlessness.
- Weekly reminder repeats every 7 days after it is switched on.

## Repository
GitHub: https://github.com/kkishanth52-crypto/dengue_guard
