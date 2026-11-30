# Users

Users directory app (Flutter). Browses users from a REST API (`jsonplaceholder.typicode.com`) and keeps working
offline thanks to a local cache. Practice 14 "Ship It": the app is signed, versioned, has its own icon and splash
and a release APK.

## Run / build
```
flutter run                                                        # defaults (local)
flutter run --dart-define=USE_FAKES=true                           # no network, fake users
flutter run --dart-define-from-file=env/local.json                 # local environment
flutter build apk --release --dart-define-from-file=env/prod.json  # production
```
Full release build with symbols:
```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Try it on your phone
Download the APK from the [v1.0.1 release](https://github.com/Aiganym007/flutter-2026-aiganym/releases/tag/v1.0.1)
and install `app-arm64-v8a-release.apk`.

## Quality
```
flutter analyze
dart format .
flutter test
bash tool/check_layers.sh
```

## Pre-release checklist
- [x] 1. applicationId is mine (`kz.aiganym.users`), not com.example. Proof: `android/app/build.gradle.kts`
- [x] 2. minSdk / targetSdk / versionCode / versionName come from `flutter.*`. Proof: `build.gradle.kts`
- [x] 3. Version bumped in pubspec (1.0.1+2). Proof: About screen shows `1.0.1 (2)`
- [x] 4. Secrets are ignored (`*.jks`, `key.properties`). Proof: `.gitignore`, `git check-ignore -v`
- [x] 5. Upload key is outside the repo and backed up. Proof: NOTES.md, `C:\Users\Admin\upload-keystore.jks`
- [x] 6. Release is signed with my key, not debug. Proof: `keytool -printcert` in NOTES.md
- [x] 7. Minify is enabled in release. Proof: `isMinifyEnabled = true`
- [x] 8. No secret was ever committed. Proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] 9. Environment comes from `--dart-define`; only `env.dart` reads it. Proof: `Select-String fromEnvironment` finds only `lib/core/env.dart`
- [x] 10. Release is built with the prod host. Proof: About shows `release · prod`, `env/prod.json`
- [x] 11. The developer host switch exists only behind `kDebugMode`. Proof: `settings_screen.dart`
- [x] 12. INTERNET is declared in the main manifest. Proof: `android/app/src/main/AndroidManifest.xml`
- [x] 13. Icon (adaptive), splash (Android 12 included) and app name "Users". Proof: `assets/icon/`, generated `res/` files
- [x] 14. Built with `--obfuscate --split-debug-info`, symbols archived, installed from the file on a real phone over
          mobile data. Proof: `releases/1.0.1+2/`, `screenshot_about_release.png`, `screenshot_release_page.png`