import 'package:flutter/material.dart';
import 'package:flutter_firebase_mobility_kit/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:flutter_firebase_mobility_kit/features/auth/domain/usecases/sign_in_demo_user.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/data/repositories/mock_mobility_repository.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/domain/usecases/advance_ride_status.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/domain/usecases/manage_background_tracking.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/domain/usecases/send_ride_notification.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/domain/usecases/update_driver_location.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/domain/usecases/watch_ride.dart';
import 'package:flutter_firebase_mobility_kit/features/mobility/presentation/controllers/mobility_dashboard_controller.dart';
import 'package:flutter_firebase_mobility_kit/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders mobility kit dashboard', (tester) async {
    final authRepository = MockAuthRepository();
    final mobilityRepository = MockMobilityRepository();
    final controller = MobilityDashboardController(
      signInDemoUser: SignInDemoUser(authRepository),
      watchRide: WatchRide(mobilityRepository),
      updateDriverLocation: UpdateDriverLocation(mobilityRepository),
      advanceRideStatus: AdvanceRideStatus(mobilityRepository),
      manageBackgroundTracking: ManageBackgroundTracking(mobilityRepository),
      sendRideNotification: SendRideNotification(mobilityRepository),
    );

    await tester.pumpWidget(MobilityKitApp(controller: controller));
    await tester.pump();

    expect(find.text('Realtime Mobility Kit'), findsOneWidget);
    expect(find.text('Active ride'), findsOneWidget);
    expect(find.text('Advance ride status'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.route_outlined));
    await tester.pump();

    expect(find.text('Accepted'), findsWidgets);

    controller.dispose();
    mobilityRepository.dispose();
    authRepository.dispose();
  });
}
