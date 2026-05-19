import '../repositories/mobility_repository.dart';

class SendRideNotification {
  const SendRideNotification(this._repository);

  final MobilityRepository _repository;

  Future<void> call({
    required String rideId,
    required String title,
    required String body,
  }) {
    return _repository.sendRideNotification(
      rideId: rideId,
      title: title,
      body: body,
    );
  }
}
