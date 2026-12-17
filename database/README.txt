EverFrame Firestore starter kit. Sample data only, not verified commercial offers.
Create Firestore Standard database. Publish firestore.rules in Rules tab.
Install Python and run: py -m pip install firebase-admin
Create service account private key in Firebase Console > Project settings > Service accounts. Keep outside project and Git.
Run: py seed.py --project YOUR_PROJECT_ID --key "C:\\secure\\serviceAccountKey.json"
This merges sample documents; rerunning overwrites sample fields. Do not run against production data.
In existing Flutter project: flutter pub add firebase_core cloud_firestore firebase_auth
firebase login; dart pub global activate flutterfire_cli; flutterfire configure (select Android and Web).
Copy firebase_check.dart to lib. Run flutter run -d chrome -t lib/firebase_check.dart.
The check is a standalone entrypoint; existing main.dart stays unchanged. Actual app integration, real authentication and admin custom claims need further work.
Public catalog rules are intentional for guest browsing; never put private information in catalog. Booking rules are starter rules, not production-audited. Admin SDK bypasses rules. No admin account or password is seeded.
