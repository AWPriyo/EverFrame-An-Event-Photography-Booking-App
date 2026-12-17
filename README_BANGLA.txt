EVERFRAME — MASTER PROJECT

1. flutter/ : Flutter source, assets, English recommendation chatbot. Existing UI prototype.
2. figma/ : Event V2 editable 43-screen plugin (import manifest.json in Figma Desktop).
3. database/ : Firestore sample catalog, seed script, starter rules.
4. design/ : Original .fig backup (before Event V2 updates).
5. preview/ : illustrative preview using actual event image assets; not emulator screenshot.

OFFLINE DEMO (Android Studio terminal)
Back up your existing working project. Copy flutter/lib, flutter/assets and pubspec.yaml into your existing Flutter project; preserve Android/Web platform folders and any additional dependencies.
If starting from this source-only folder, run `flutter create --platforms=android,web .` inside flutter/ first (back up source files and check pubspec/assets afterwards).
flutter pub get
flutter analyze
flutter run -d chrome
Open demo login, then center sparkle icon. Demo credentials/OTP in existing UI are not real authentication.
Example: My budget is BDT 15,000 and I need 6 hours.

FIREBASE
Create project at https://console.firebase.google.com/ and Firestore database in production mode. Publish database/firestore.rules.
See database/README.txt for seed.py usage. Keep service account JSON outside project/Git. Never share it.
Install Node.js LTS, then npm install -g firebase-tools; firebase login.
In Flutter project terminal:
flutter pub add firebase_core cloud_firestore firebase_auth
dart pub global activate flutterfire_cli
flutterfire configure (select own project, Android and Web)
If not on PATH: dart pub global run flutterfire_cli:flutterfire configure
Copy flutter/firebase_templates/main_firebase.dart.template to lib/main_firebase.dart (remove .template).
Copy flutter/firebase_templates/firebase_check.dart.template to lib/firebase_check.dart (remove .template).
flutter run -d chrome -t lib/firebase_check.dart
flutter run -d chrome -t lib/main_firebase.dart
Live entrypoint fetches active package documents from Firestore server on each chatbot request; reports failure rather than silently switching to sample prices.
Main.dart still uses local UI data for package cards, bookings, admin and authentication; these are not live Firebase integrations. Do not deploy as production. The chatbot is rule-based, not LLM. No private keys included. Flutter SDK unavailable in build environment; compile/runtime not tested. Figma plugin is the previous Event V2 design; chatbot response logic is new in Dart, not a new Figma prototype flow.
