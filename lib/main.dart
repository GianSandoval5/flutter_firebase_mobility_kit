import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/mock_auth_repository.dart';
import 'features/auth/domain/usecases/sign_in_demo_user.dart';
import 'features/mobility/data/repositories/mock_mobility_repository.dart';
import 'features/mobility/domain/usecases/advance_ride_status.dart';
import 'features/mobility/domain/usecases/manage_background_tracking.dart';
import 'features/mobility/domain/usecases/send_ride_notification.dart';
import 'features/mobility/domain/usecases/update_driver_location.dart';
import 'features/mobility/domain/usecases/watch_ride.dart';
import 'features/mobility/presentation/controllers/mobility_dashboard_controller.dart';
import 'features/mobility/presentation/pages/mobility_dashboard_page.dart';

void main() {
  final authRepository = MockAuthRepository();
  final mobilityRepository = MockMobilityRepository();

  runApp(
    MobilityKitApp(
      controller: MobilityDashboardController(
        signInDemoUser: SignInDemoUser(authRepository),
        watchRide: WatchRide(mobilityRepository),
        updateDriverLocation: UpdateDriverLocation(mobilityRepository),
        advanceRideStatus: AdvanceRideStatus(mobilityRepository),
        manageBackgroundTracking: ManageBackgroundTracking(mobilityRepository),
        sendRideNotification: SendRideNotification(mobilityRepository),
      ),
    ),
  );
}

class MobilityKitApp extends StatelessWidget {
  const MobilityKitApp({super.key, required this.controller});

  final MobilityDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Firebase Mobility Kit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: MobilityDashboardPage(controller: controller),
    );
  }
}
