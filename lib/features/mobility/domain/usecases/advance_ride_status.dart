import '../entities/ride_status.dart';
import '../repositories/mobility_repository.dart';

class AdvanceRideStatus {
  const AdvanceRideStatus(this._repository);

  final MobilityRepository _repository;

  Future<void> call({required String rideId, required RideStatus status}) {
    return _repository.updateRideStatus(rideId: rideId, status: status);
  }
}
