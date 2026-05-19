enum RideStatus {
  requested,
  accepted,
  driverArriving,
  inProgress,
  completed,
  cancelled,
}

extension RideStatusLabel on RideStatus {
  String get label {
    return switch (this) {
      RideStatus.requested => 'Requested',
      RideStatus.accepted => 'Accepted',
      RideStatus.driverArriving => 'Driver arriving',
      RideStatus.inProgress => 'In progress',
      RideStatus.completed => 'Completed',
      RideStatus.cancelled => 'Cancelled',
    };
  }

  String get description {
    return switch (this) {
      RideStatus.requested => 'Passenger created a new ride request.',
      RideStatus.accepted => 'Driver accepted and is preparing pickup.',
      RideStatus.driverArriving => 'Realtime tracking is active to pickup.',
      RideStatus.inProgress => 'Trip is moving toward the destination.',
      RideStatus.completed => 'Ride finished and receipt can be generated.',
      RideStatus.cancelled => 'Ride stopped before completion.',
    };
  }
}
