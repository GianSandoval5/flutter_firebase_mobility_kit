import 'geo_point.dart';
import 'ride_status.dart';
import 'tracked_actor.dart';

class Ride {
  const Ride({
    required this.id,
    required this.passengerName,
    required this.driverName,
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.pickup,
    required this.dropoff,
    required this.driver,
    required this.passenger,
    required this.status,
    required this.distanceKm,
    required this.etaMinutes,
    required this.updatedAt,
  });

  final String id;
  final String passengerName;
  final String driverName;
  final String pickupLabel;
  final String dropoffLabel;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final TrackedActor driver;
  final TrackedActor passenger;
  final RideStatus status;
  final double distanceKm;
  final int etaMinutes;
  final DateTime updatedAt;

  Ride copyWith({
    TrackedActor? driver,
    TrackedActor? passenger,
    RideStatus? status,
    double? distanceKm,
    int? etaMinutes,
    DateTime? updatedAt,
  }) {
    return Ride(
      id: id,
      passengerName: passengerName,
      driverName: driverName,
      pickupLabel: pickupLabel,
      dropoffLabel: dropoffLabel,
      pickup: pickup,
      dropoff: dropoff,
      driver: driver ?? this.driver,
      passenger: passenger ?? this.passenger,
      status: status ?? this.status,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
