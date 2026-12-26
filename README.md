# Shura system (mobile)

Flutter client for Shura: workspaces, folders and pages, page discussions and replies, mentions, activity, bookmarks and recent files.

## Requirements
- Flutter 3.50 (stable) / Dart 3.14
- Android Studio or Xcode for device builds

## Run
```bash
flutter pub get
flutter run
```
The app talks to `https://shurasystem.com/v8/server/web/index.php` by default.
To use another server, either build with
`--dart-define=SHURA_API=http://<host>:8080/v8/server/web/index.php`
or tap **Server** on the sign-in screen and type the address.

## Mock server
`shura_mock_server/` answers the same routes with the same JSON shapes as the real server, with demo data (Arabic and English workspaces).
```bash
cd shura_mock_server
dart pub get
dart run bin/server.dart --port 8080 --public http://<your-pc-ip>:8080
```
Then in the app set the server to `http://<your-pc-ip>:8080/v8/server/web/index.php` and sign in with
`mohammad@shura.demo` / `Shura@2026`.

## Project layout
```
lib/
  app/        app shell: DI (get_it), session + settings cubits, deep links
  core/       config, network (ShuraApi), storage, theme, motion, l10n, shared widgets
  data/       models and repositories (same API contract as before)
  features/   one folder per screen: login, shell, dashboard, files, page_viewer,
              discussions, replies, activity, saved, profile, feedback
shura_mock_server/   Dart shelf stand-in for the real server
test/                unit + API contract tests (against the mock server, in-process)
test_screenshots/    renders every screen to PNG: flutter test test_screenshots --update-goldens
```

## Tests
```bash
flutter analyze
flutter test
(cd shura_mock_server && dart test)
```

## Release signing (Android)
Unchanged: put `android/key.properties` (keyAlias, keyPassword, storeFile, storePassword) next to the existing keystore.
