import '../entities/geo_point.dart';
import '../entities/ride.dart';
import '../entities/ride_status.dart';

abstract interface class MobilityRepository {
  Stream<Ride> watchRide(String rideId);

  Future<void> updateDriverLocation({
    required String rideId,
    required GeoPoint location,
  });

  Future<void> updateRideStatus({
    required String rideId,
    required RideStatus status,
  });

  Future<void> startBackgroundTracking(String rideId);

  Future<void> stopBackgroundTracking(String rideId);

  Future<void> sendRideNotification({
    required String rideId,
    required String title,
    required String body,
  });
}
