# Rembo (Flutter app)

The mobile app of the project: import a recording or a transcript, get a summary, decisions and tasks with owners, and share a PDF report. See the [main README](../README.md) for the whole project.

```bash
flutter pub get
flutter run                    # demo mode: no server needed, tap "Or try with sample meetings"
flutter test                   # unit and widget tests
dart run build_runner build    # only after changing lib/data/database.dart
```

To use the real backend, start it (see the main README), then in the app tap + and Connect: `http://10.0.2.2:8000` on the Android emulator, or `http://<computer-ip>:8000` on a phone on the same Wi-Fi.

`flutter build web --release --no-web-resources-cdn` builds a phone-sized web version. In the browser the app keeps meetings in memory and starts with the sample meetings; the phone apps use the Drift (SQLite) database.
