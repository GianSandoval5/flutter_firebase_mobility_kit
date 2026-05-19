import '../entities/geo_point.dart';
import '../repositories/mobility_repository.dart';

class UpdateDriverLocation {
  const UpdateDriverLocation(this._repository);

  final MobilityRepository _repository;

  Future<void> call({required String rideId, required GeoPoint location}) {
    return _repository.updateDriverLocation(rideId: rideId, location: location);
  }
}
