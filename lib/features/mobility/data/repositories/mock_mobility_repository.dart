import 'dart:async';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_status.dart';
import '../../domain/entities/tracked_actor.dart';
import '../../domain/repositories/mobility_repository.dart';

class MockMobilityRepository implements MobilityRepository {
  MockMobilityRepository() {
    _ride = _seedRide();
  }

  final StreamController<Ride> _rideController =
      StreamController<Ride>.broadcast();
  final List<String> notificationLog = <String>[];

  late Ride _ride;
  Timer? _trackingTimer;
  double _progress = 0.08;

  @override
  Stream<Ride> watchRide(String rideId) async* {
    yield _ride;
    yield* _rideController.stream;
  }

  @override
  Future<void> updateDriverLocation({
    required String rideId,
    required GeoPoint location,
  }) async {
    _ride = _ride.copyWith(
      driver: _ride.driver.copyWith(
        position: location,
        speedKmh: _ride.status == RideStatus.completed ? 0 : 34,
        updatedAt: DateTime.now(),
      ),
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> updateRideStatus({
    required String rideId,
    required RideStatus status,
  }) async {
    if (status == RideStatus.completed || status == RideStatus.cancelled) {
      await stopBackgroundTracking(rideId);
    }

    _ride = _ride.copyWith(
      status: status,
      etaMinutes: status == RideStatus.completed ? 0 : _ride.etaMinutes,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> startBackgroundTracking(String rideId) async {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _tickDriverLocation();
    });
  }

  @override
  Future<void> stopBackgroundTracking(String rideId) async {
    _trackingTimer?.cancel();
    _trackingTimer = null;
  }

  @override
  Future<void> sendRideNotification({
    required String rideId,
    required String title,
    required String body,
  }) async {
    notificationLog.insert(0, '$title - $body');
  }

  void dispose() {
    _trackingTimer?.cancel();
    _rideController.close();
  }

  void _tickDriverLocation() {
    if (_ride.status == RideStatus.completed ||
        _ride.status == RideStatus.cancelled) {
      return;
    }

    final target = _ride.status == RideStatus.inProgress
        ? _ride.dropoff
        : _ride.pickup;
    _progress = (_progress + 0.055).clamp(0.0, 1.0);
    final nextLocation = _ride.driver.position.lerpTo(target, _progress);
    final nextEta = (_ride.etaMinutes - 1).clamp(0, 99);
    final nextDistance = (_ride.distanceKm - 0.28).clamp(0, 99).toDouble();

    _ride = _ride.copyWith(
      driver: _ride.driver.copyWith(
        position: nextLocation,
        headingDegrees: 82,
        speedKmh: 32 + (_progress * 12),
        updatedAt: DateTime.now(),
      ),
      etaMinutes: nextEta,
      distanceKm: nextDistance,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  void _emit() {
    if (!_rideController.isClosed) {
      _rideController.add(_ride);
    }
  }

  Ride _seedRide() {
    final now = DateTime.now();
    const pickup = GeoPoint(latitude: -12.0464, longitude: -77.0428);
    const dropoff = GeoPoint(latitude: -12.0891, longitude: -77.0503);

    return Ride(
      id: 'ride_demo_001',
      passengerName: 'Mia Rider',
      driverName: 'Alex Driver',
      pickupLabel: 'Centro Historico de Lima',
      dropoffLabel: 'Miraflores, Lima',
      pickup: pickup,
      dropoff: dropoff,
      driver: TrackedActor(
        id: 'driver_001',
        name: 'Alex Driver',
        position: const GeoPoint(latitude: -12.0357, longitude: -77.0552),
        headingDegrees: 70,
        speedKmh: 0,
        updatedAt: now,
      ),
      passenger: TrackedActor(
        id: 'passenger_001',
        name: 'Mia Rider',
        position: pickup,
        headingDegrees: 0,
        speedKmh: 0,
        updatedAt: now,
      ),
      status: RideStatus.requested,
      distanceKm: 7.8,
      etaMinutes: 12,
      updatedAt: now,
    );
  }
}
