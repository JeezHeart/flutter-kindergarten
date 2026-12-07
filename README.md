# SmartKids Learn (thesis_se)

A Flutter learning app for kids (alphabet, numbers, colors, shapes, songs, mini-games)
with an optional connection to the `tracksz` PHP/MySQL backend for student tracking.

## Run it (VS Code only, no Android Studio needed)

1. Install the **Flutter SDK** (3.9+) and add `bin` to PATH.
2. In VS Code, install the **Flutter** + **Dart** extensions.
3. Get packages and check setup:
   ```bash
   flutter pub get
   flutter doctor
   ```
4. Run — pick one:
   - Web (easiest, no SDK needed): `flutter run -d chrome`
   - Windows desktop: `flutter run -d windows`
   - Physical Android phone (USB debugging on): `flutter run`
   - Emulator: use `10.0.2.2` as the host (already the default below)

## Backend (optional)

The app works offline. To show real student data, run the `tracksz` backend:

1. Install XAMPP, copy `tracksz/` to `C:/xampp/htdocs/tracksz`.
2. Import `tracksz/database/setup.sql` in phpMyAdmin.
3. Copy `tracksz/config/config.example.php` to `tracksz/config/config.php`.
4. Point this app at it in `lib/config/api_config.dart`:
   - Android emulator: `http://10.0.2.2/tracksz/api` (default)
   - Physical device: `http://<your-pc-ip>/tracksz/api`
   - The DEV-ONLY API key must match the `api_keys` table in your DB.
5. Verify the backend first: `http://localhost/tracksz/test_api.html`

Note: login in this app is currently local-only (name + age stored on device
via SharedPreferences). Backend-backed auth is a planned enhancement.

## Project structure

- `lib/screens/` — UI screens (learn, play, achievements, tracking, …)
- `lib/services/` — API services (`student_api_service.dart`, `activities_api_service.dart`), auth, gamification, audio
- `lib/config/api_config.dart` — backend base URL + endpoints (edit this for your machine)
- `lib/models/`, `lib/widgets/`, `lib/utils/` — data models, shared UI, test helpers

## Before pushing to GitHub

- `lib/config/api_config.dart` contains only a DEV-ONLY key and a local URL — fine to commit, rotate the key for any shared use.
- Never commit real IPs, passwords, or production keys.

---

## License & Notices
- **SmartKids Learn (Flutter Kindergarten)** is licensed under the **[MIT License](LICENSE)**.
- Third-party attributions and non-affiliation notices are listed in **[docs/THIRD_PARTY_NOTICES.md](docs/THIRD_PARTY_NOTICES.md)**.
- Security reporting, contribution guidelines, and code of conduct live in **[.github/SECURITY.md](.github/SECURITY.md)**, **[.github/CONTRIBUTING.md](.github/CONTRIBUTING.md)**, and **[.github/CODE_OF_CONDUCT.md](.github/CODE_OF_CONDUCT.md)**. See **[CHANGELOG.md](CHANGELOG.md)** for release history.
