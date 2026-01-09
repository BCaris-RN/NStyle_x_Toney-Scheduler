# NStyle by Toney

A local-first salon scheduling app with Admin and Client modes. Built for Windows desktop first, and compatible with other Flutter platforms.

## Run

```bash
cd nstyle_by_toney
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

## Structure

- `lib/app`: app shell, routing, and theme
- `lib/features/scheduling`: models, repository, scheduling logic
- `lib/features/admin`: admin screens (schedule, services, availability, insights)
- `lib/features/client`: client screens (book, appointments, profile)

## Local-first storage

Data is stored in `shared_preferences` JSON keys:
- `services_json`
- `appointments_json`
- `availability_json`

Client profile details use:
- `client_name`
- `client_phone`

## Future Firebase integration (optional)

- Replace `LocalSchedulingRepository` with a Firebase-backed implementation.
- Keep the `SchedulingRepository` interface and swap the implementation in `main.dart`.
- Migrate `shared_preferences` JSON into Firestore collections once connected.
