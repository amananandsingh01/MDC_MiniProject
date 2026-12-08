# BloodConnect (MVP)

Flutter app implementing the Phase 1 MVP from the roadmap, running on in-memory
synthetic data (no backend needed).

## Run
1. Install Flutter (https://docs.flutter.dev/get-started/install) and Android Studio.
2. Unzip, open a terminal in this folder, then generate the Android platform files:
       flutter create --platforms=android --project-name bloodconnect .
   (this keeps lib/ and pubspec.yaml; if it asks, keep your existing files)
3. Connect a phone / start an emulator, then:
       flutter pub get
       flutter run
4. Build an installable APK:
       flutter build apk --release
   Output: build/app/outputs/flutter-apk/app-release.apk

## Screens included
Login/Register, Home dashboard, Find Donors (blood group / available / verified
filters, approximate distance only), Requests (create, details, accept with
consent / decline, mark fulfilled / cancel), Notifications, Profile
(blood group, availability, visibility, logout, delete account).

## Next steps (from roadmap)
- Replace lib/store.dart methods with Firebase Auth, Firestore and Cloud Functions
  (authorization and validation server-side), plus Firebase Cloud Messaging.
- Add admin moderation (React web dashboard), Maps, hospital verification.
- Pilot only with an authorized blood bank; use synthetic data until then.
