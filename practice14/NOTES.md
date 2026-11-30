# Practice 14 — Ship It: Notes

## Level 1: Identity and version
- `applicationId` and `namespace` are `kz.aiganym.users` (reverse-domain, lower case, not `com.example`).
  `MainActivity.kt` lives in `android/app/src/main/kotlin/kz/aiganym/users/` with `package kz.aiganym.users`.
- In `android/app/build.gradle.kts`: `minSdk`, `targetSdk`, `versionCode`, `versionName` are read from
  `flutter.*`, never typed there.
- `pubspec.yaml`: `name: users`, a real description, `version: 1.0.1+2`.
- `AboutScreen` (Settings → About) shows `Version ${info.version} (${info.buildNumber})`, the build mode
  (release / profile / debug), `Env.name`, `Env.host`, and a tile that opens `showLicensePage`.
  In debug it shows `1.0.1 (2) · debug · local · jsonplaceholder.typicode.com`.

### What each half of `1.0.0+1` means
- `1.0.0` = versionName. It is read by **people** (About screen, store page). It is free text, bumped by meaning.
- `+1` = versionCode / build number. It is read by **the store**. It must be a bigger integer than every earlier
  upload, so the **`+N` half must change on every upload**. The name part may stay the same.
- Both are set only in `pubspec.yaml`. If Gradle hard-coded `versionCode`, the About screen and the store would
  ignore pubspec and the store would reject the next upload ("version code already used").

## Level 2: A key I never commit
- `.gitignore` covers `*.jks`, `*.keystore`, `key.properties`, `env/*.local.json` and `releases/`.
  `git check-ignore -v` confirms both `android/key.properties` and `*.jks` are ignored.
- The upload key was created outside the project: `C:\Users\Admin\upload-keystore.jks`
  (`keytool -genkey -v -keystore ... -keyalg RSA -keysize 2048 -validity 10000 -alias upload`).
- Backup location of the key (not only this laptop): <<FILL: e.g. USB flash drive and Google Drive>>.
  The passwords are not written here and are not in the repository.
- `android/key.properties` holds `storePassword`, `keyPassword`, `keyAlias=upload`, `storeFile`.
  `build.gradle.kts` loads it into `keystoreProperties`, defines `signingConfigs { create("release") }`, and the
  release build type uses `signingConfigs.getByName("release")` (not "debug") with `isMinifyEnabled = true`.

### Signing proof: `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`
```

Owner: CN=Aiganym Marat, OU=KBTU, O=KBTU, L=Almaty, ST=Almaty, C=KZ
and must not say "Android Debug">>
```

### If I had committed the key and the applicationId
- With the `.jks` and `key.properties` a classmate could sign any APK as me. Android accepts it as an update of
  my app (same applicationId and same signature), so they could ship a malicious update to everyone who
  installed it, or publish apps under my identity.
- With only the applicationId they could build a lookalike, but Android treats it as a different app that cannot
  update mine, because the signature does not match.
- Play App Signing: Google keeps the real app-signing key and mine is only an upload key. If the upload key leaks or
  is lost, I can ask Google to reset it and users' installs keep working. Without Play App Signing, a lost key
  means I can never update the app.
- Scrubbing a file from git history (and then rotating the key and passwords anyway, because a leak cannot be undone):
    1. `git filter-repo --path android/key.properties --path upload-keystore.jks --invert-paths`
    2. `git push --force --all`

## Level 3: One codebase, three environments
- `lib/core/env.dart` is the only file with `fromEnvironment`
  (`Get-ChildItem lib -Recurse -Filter *.dart | Select-String fromEnvironment` prints only `env.dart`).
- `main.dart` chooses the repository with `Env.useFakes`; `ApiClient` takes its host from `Env.host`
  (through `DevHost.resolve()`, which returns `Env.host` in release).
- `env/local.json`, `env/staging.json`, `env/prod.json` exist; the four run/build commands are in `README.md`.
- `flutter run --dart-define=USE_FAKES=true` runs with no network and shows the fake users.
- `flutter test` is green (including `test/env_test.dart`: Env defaults and the About screen).

### Why the developer host switch cannot use `fromEnvironment`
`String.fromEnvironment` is a compile-time constant: the value is baked into the binary at build time and cannot
change while the app runs. A tester wants to point the app at another server without rebuilding, so the value
has to be stored at runtime (`shared_preferences`) and read before `runApp`.

### Why it must never be visible in a release build
A user could redirect the app to any server, and the token and user data would be sent there (phishing,
interception, leaking internal hosts). The tile is wrapped in `if (kDebugMode)`, and `kDebugMode` is a
compile-time `false` in release, so the tile and the code behind it are removed from the release binary.

## Level 4: Icon, splash and name
- Own icon `assets/icon/icon.png` (1024x1024, no alpha) and an adaptive foreground layer; a splash image and an
  Android 12 image (1152x1152, the icon inside a 768 circle). Generated with `flutter_launcher_icons` and
  `flutter_native_splash` (`dart run flutter_launcher_icons`, `dart run flutter_native_splash:create`); the
  generated platform files are committed.
- The display name is "Users" (`android:label` in `AndroidManifest.xml`, `CFBundleDisplayName` in `Info.plist`).
- `INTERNET` is declared in the main `AndroidManifest.xml`. The debug manifest declares it automatically, the release
  one does not, so without this line a release build would show the Offline view forever.

## Level 5: The release
- Command: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json`
  Three APKs appear; `app-arm64-v8a-release.apk` is the one for a modern phone.

| Build | Size |
|---|---|
| `flutter build apk --release` (universal, all ABIs) | 50.8 MB |
| `flutter build apk --debug` | <<17.3 MB MB>> |
| `app-arm64-v8a-release.apk` | <<17.3 MB MB>> |

- Archive: `releases/1.0.1+2/` holds the arm64 APK and the `symbols/` folder (gitignored; symbols are per build).
- The APK was installed from the file on a real phone over mobile data (not from the IDE). First launch works;
  airplane-mode launch shows the offline list from Practice 12; Take photo with a denied permission is handled;
  rotation works; About shows `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`
  (`screenshot_about_release.png`).
- `flutter build appbundle --release --dart-define-from-file=env/prod.json` was built once. The `.aab` cannot be
  installed on a phone: it is a publishing format and Google Play builds per-device APKs from it.
- GitHub Release `v1.0.1` ("Users 1.0.1 (2) - Try it on your phone") has the arm64 APK attached
  (`screenshot_release_page.png`).

### What a crash log looks like without symbols
Without `build/symbols` a release crash looks like
`#00 abs 000000749c3e1a2b virt 00000000004a1a2b _kDartIsolateSnapshotInstructions+0x4a1a2b`, and with
`--obfuscate` class and method names are scrambled too, so it points to no file or line.
With the symbols it is turned back into file names and line numbers:
`flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`

## Three things I cannot fix after someone installed the app
1. The applicationId (it is the identity of the app; changing it makes the store see a new app).
2. The signing key (if lost, the app can never be updated; so it is backed up and Play App Signing is used).
3. A build number that did not go up (the store refuses the upload).
   Everything else (a wrong host, a missing permission, an ugly icon) is just a new build away.