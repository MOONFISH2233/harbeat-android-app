HARIBEAT Android build repo

This repository contains the app source (app_main.dart) and a GitHub Actions workflow that will create a Flutter app at build-time, inject the app code, and produce an Android APK artifact.

How it works:
- The workflow runs `flutter create harbeat_build` on the runner
- It copies `app_main.dart` into the generated project's `lib/main.dart`
- It replaces the generated `pubspec.yaml` with the included one
- It runs `flutter pub get` and `flutter build apk --debug`
- The produced APK (`app-debug.apk`) is uploaded as a workflow artifact

To get the APK:
1. Push changes to this repo (already done).
2. Visit Actions → run the latest workflow or wait for the workflow to run.
3. Download the APK from the workflow run artifacts.

Notes:
- This app is a V0.1 offline mock implementing the 3-page UI, persistence, and simulated device behaviour per product spec. It does not perform real Bluetooth or RK3588 control. To integrate with RK3588, extend the app to call the RK3588 control API (suggested endpoints documented in the repo issues).

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>