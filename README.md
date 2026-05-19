# Flutter Firebase Realtime Mobility Kit

A Flutter + Firebase starter kit for realtime mobility apps including live tracking, ride states, authentication, background services and push notifications.

This repository is intentionally built from scratch with fictional demo data. It does not reuse private code, assets, credentials, or business logic from Tuki Drive or any production app.

## What It Includes

- Clean Architecture structure by feature.
- Mock Firebase Auth sign-in for driver and passenger roles.
- Realtime ride tracking stream shaped like a Firestore document listener.
- Driver/passenger demo flow with pickup, dropoff, ETA, distance and speed.
- Ride state machine: requested, accepted, driver arriving, in progress, completed and cancelled.
- Background tracking boundary ready for a platform service implementation.
- Push notification boundary ready for FCM.
- Google Maps adapter slot with a custom map preview so the demo works before API keys are configured.
- Fictional Lima-based route data for safe public demos.

## Architecture

```text
lib/
  core/
    theme/
  features/
    auth/
      data/
      domain/
    mobility/
      data/
      domain/
      presentation/
```

The UI depends on controllers and use cases. Use cases depend on repository contracts. Firebase, Google Maps, geolocation, background services and FCM should live behind the repository contracts instead of being imported directly by pages.

## Firebase Integration Points

The current app ships with mocks so the starter opens without a Firebase project. Replace the mock repositories with concrete adapters when connecting a real app:

- `AuthRepository` -> Firebase Auth.
- `MobilityRepository.watchRide` -> Firestore snapshots.
- `MobilityRepository.updateDriverLocation` -> Firestore or Realtime Database writes.
- `MobilityRepository.startBackgroundTracking` -> background location service.
- `MobilityRepository.sendRideNotification` -> FCM or callable Cloud Function.
- `RideMapPreview` -> `google_maps_flutter` widget and route polylines.

Suggested packages for a production integration:

```yaml
firebase_core: ^4.0.0
firebase_auth: ^6.0.0
cloud_firestore: ^6.0.0
firebase_messaging: ^16.0.0
google_maps_flutter: ^3.0.0
geolocator: ^14.0.0
flutter_background_service: ^5.0.0
```

Check the latest package versions before installing them.

## Demo Flow

1. Start as the driver or passenger.
2. Advance the ride status.
3. Push a driver location update.
4. Start background tracking to simulate realtime movement.
5. Watch the dashboard update ETA, distance, speed and event logs.

## Why This Repo Exists

Mobility apps are not just UI. They require realtime state, location accuracy, background behavior, push delivery, user roles, operational state machines and clean boundaries around platform services. This kit demonstrates those concerns in a small, reusable project that can become a delivery, rideshare, fleet, courier, school transport or live tracking app.

## Author

Gian Sandoval

- Website: https://giansandoval.com
- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval

## License

This project is released under the MIT License. See [LICENSE](LICENSE) for details.
