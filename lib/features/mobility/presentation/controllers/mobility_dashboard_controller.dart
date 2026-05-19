import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/usecases/sign_in_demo_user.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_status.dart';
import '../../domain/usecases/advance_ride_status.dart';
import '../../domain/usecases/manage_background_tracking.dart';
import '../../domain/usecases/send_ride_notification.dart';
import '../../domain/usecases/update_driver_location.dart';
import '../../domain/usecases/watch_ride.dart';

class MobilityDashboardController extends ChangeNotifier {
  MobilityDashboardController({
    required SignInDemoUser signInDemoUser,
    required WatchRide watchRide,
    required UpdateDriverLocation updateDriverLocation,
    required AdvanceRideStatus advanceRideStatus,
    required ManageBackgroundTracking manageBackgroundTracking,
    required SendRideNotification sendRideNotification,
  })  : _signInDemoUser = signInDemoUser,
        _watchRide = watchRide,
        _updateDriverLocation = updateDriverLocation,
        _advanceRideStatus = advanceRideStatus,
        _manageBackgroundTracking = manageBackgroundTracking,
        _sendRideNotification = sendRideNotification;

  static const demoRideId = 'ride_demo_001';

  final SignInDemoUser _signInDemoUser;
  final WatchRide _watchRide;
  final UpdateDriverLocation _updateDriverLocation;
  final AdvanceRideStatus _advanceRideStatus;
  final ManageBackgroundTracking _manageBackgroundTracking;
  final SendRideNotification _sendRideNotification;

  StreamSubscription<Ride>? _rideSubscription;
  AppUser? _currentUser;
  Ride? _ride;
  bool _isTrackingInBackground = false;
  bool _isBusy = false;
  final List<String> _events = <String>[];

  AppUser? get currentUser => _currentUser;

  Ride? get ride => _ride;

  bool get isTrackingInBackground => _isTrackingInBackground;

  bool get isBusy => _isBusy;

  List<String> get events => List.unmodifiable(_events);

  Future<void> start() async {
    if (_rideSubscription != null) {
      return;
    }

    await switchRole(AppUserRole.driver);
    _rideSubscription = _watchRide(demoRideId).listen((ride) {
      _ride = ride;
      notifyListeners();
    });
    _log('Realtime Firestore stream connected for ride_demo_001.');
  }

  Future<void> switchRole(AppUserRole role) async {
    _currentUser = await _signInDemoUser(role);
    _log('Signed in as ${role.label} with Firebase Auth mock.');
    notifyListeners();
  }

  Future<void> toggleBackgroundTracking() async {
    if (_isTrackingInBackground) {
      await _manageBackgroundTracking.stop(demoRideId);
      _isTrackingInBackground = false;
      _log('Background location service stopped.');
    } else {
      await _manageBackgroundTracking.start(demoRideId);
      _isTrackingInBackground = true;
      _log('Background location service started.');
    }
    notifyListeners();
  }

  Future<void> advanceStatus() async {
    final ride = _ride;
    if (ride == null || _isBusy) {
      return;
    }

    final next = _nextStatus(ride.status);
    await _runBusyAction(() async {
      await _advanceRideStatus(rideId: ride.id, status: next);
      await _sendRideNotification(
        rideId: ride.id,
        title: 'Ride ${next.label}',
        body: next.description,
      );
      _log('Status changed to ${next.label}; push notification queued.');
    });
  }

  Future<void> moveDriverCloser() async {
    final ride = _ride;
    if (ride == null || _isBusy) {
      return;
    }

    final target = ride.status == RideStatus.inProgress
        ? ride.dropoff
        : ride.pickup;
    final nextLocation = ride.driver.position.lerpTo(target, 0.22);

    await _runBusyAction(() async {
      await _updateDriverLocation(rideId: ride.id, location: nextLocation);
      _log('Driver location pushed to Firestore mock.');
    });
  }

  @override
  void dispose() {
    _rideSubscription?.cancel();
    super.dispose();
  }

  Future<void> _runBusyAction(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    await action();
    _isBusy = false;
    notifyListeners();
  }

  RideStatus _nextStatus(RideStatus status) {
    return switch (status) {
      RideStatus.requested => RideStatus.accepted,
      RideStatus.accepted => RideStatus.driverArriving,
      RideStatus.driverArriving => RideStatus.inProgress,
      RideStatus.inProgress => RideStatus.completed,
      RideStatus.completed => RideStatus.requested,
      RideStatus.cancelled => RideStatus.requested,
    };
  }

  void _log(String message) {
    final timestamp = DateTime.now();
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final second = timestamp.second.toString().padLeft(2, '0');
    _events.insert(0, '$hour:$minute:$second  $message');
    if (_events.length > 8) {
      _events.removeLast();
    }
  }
}
