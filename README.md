# medbot

A Flutter medical chatbot app with Firebase authentication and role-based home screens.

## What it does

medbot signs users in with Firebase Auth and stores user data in Cloud Firestore. After sign-in, it routes users by the `role` field on their Firestore user document: `Doctor` goes to the doctor home page, `Patient` goes to the patient home page. Unauthenticated users see the splash screen first.

The app includes a chat page, a symptoms form, a mental-health checkup, a mood tracker, news, reminders, and a social feed.

## Features

- Login, sign-up, and reset password
- Role-based home screens for Doctor and Patient
- Chat page
- Symptoms form
- Mental-health checkup, with PHQ-9, GAD-7, and DASS-21 models
- Mood tracker
- News
- Reminders
- Settings
- Social feed

## Tech stack

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

- Flutter, Dart SDK `^3.5.4`
- `firebase_core 3.6.0`, `firebase_auth 5.3.1`, `cloud_firestore 5.4.4`
- `provider`
- `http`
- `flutter_markdown`, `emoji_picker_flutter`
- `flutter_local_notifications`, `image_picker`, `lottie`, `flutter_html`, `curved_navigation_bar`
- Poppins font

## How to run

```bash
flutter pub get
flutter run
```

Firebase config is required. `firebase_options.dart` is present in the repo.

## Screenshots

Screenshots to be added.

## Known limitations

- The app title is still the template value `Flutter Demo`.
- The Cohere service (`cohere_service.dart`) is present by filename only; its implementation was not reviewed here, so this README does not describe what it does.
- The only test in the repo is `widget_test.dart`; its contents were not reviewed.
