# Personal Expense Tracker

A beginner-friendly Flutter Android expense tracker based on the supplied KHIT Guntur Flutter Project 01 reference guide.

## Features
- Dashboard with current-month expense total and recent expenses
- Add expense with title, positive amount, category, date and optional note
- Transaction list with loading, error/retry, empty and data states
- Expense detail screen and delete confirmation
- Category-wise spending summary
- Local persistence using SharedPreferences
- Provider + ChangeNotifier state management

## Technology
- Flutter (Dart null safety)
- Provider 6.1.2
- SharedPreferences 2.3.2
- Material 3

## Requirements
- Flutter stable 3.35 or newer (as specified by the project guide)
- Dart SDK compatible with the installed Flutter version
- Android Studio and Android SDK
- JDK 17

## Run in Android Studio
1. Extract this ZIP.
2. Open Android Studio.
3. Choose **Open** and select the extracted `expense_tracker_project` folder (the folder containing `pubspec.yaml`).
4. Wait for Flutter/Dart project indexing to finish.
5. Open Terminal at the project root and run:

```bash
flutter doctor -v
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

Start an Android emulator from Device Manager, or connect a physical Android phone with USB debugging enabled. If multiple devices are connected, run `flutter devices` and then `flutter run -d DEVICE_ID`.

## Build release APK

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`.

Install and test the APK on a physical Android phone before submission.

## Important scope note
This reference implementation records expenses manually. It does not automatically read PhonePe, Google Pay, Paytm or bank notifications. Automatic UPI notification monitoring is not part of the supplied source code.

## Before submission
- Customize the app meaningfully for your team; a colour/name change alone is not enough.
- Confirm permission to reuse the shared starter source.
- Add at least three real screenshots.
- Update team member names and actual contributions.
- Complete the defect log and test on a physical device.
- Create a public GitHub repository and commit work using each member's own account.
