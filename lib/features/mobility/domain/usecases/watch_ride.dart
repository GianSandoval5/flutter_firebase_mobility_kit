import '../entities/ride.dart';
import '../repositories/mobility_repository.dart';

class WatchRide {
  const WatchRide(this._repository);

  final MobilityRepository _repository;

  Stream<Ride> call(String rideId) {
    return _repository.watchRide(rideId);
  }
}
