import '../repositories/mobility_repository.dart';

class ManageBackgroundTracking {
  const ManageBackgroundTracking(this._repository);

  final MobilityRepository _repository;

  Future<void> start(String rideId) {
    return _repository.startBackgroundTracking(rideId);
  }

  Future<void> stop(String rideId) {
    return _repository.stopBackgroundTracking(rideId);
  }
}
