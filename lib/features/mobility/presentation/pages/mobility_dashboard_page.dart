import 'package:flutter/material.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_status.dart';
import '../controllers/mobility_dashboard_controller.dart';
import '../widgets/dashboard_section.dart';
import '../widgets/ride_map_preview.dart';
import '../widgets/ride_status_timeline.dart';
import '../widgets/status_chip.dart';

class MobilityDashboardPage extends StatefulWidget {
  const MobilityDashboardPage({super.key, required this.controller});

  final MobilityDashboardController controller;

  @override
  State<MobilityDashboardPage> createState() => _MobilityDashboardPageState();
}

class _MobilityDashboardPageState extends State<MobilityDashboardPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ride = widget.controller.ride;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Realtime Mobility Kit'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: StatusChip(
                    label: widget.controller.currentUser?.role.label ?? 'Guest',
                    icon: Icons.account_circle_outlined,
                  ),
                ),
              ),
            ],
          ),
          body: ride == null
              ? const Center(child: CircularProgressIndicator())
              : _DashboardBody(controller: widget.controller, ride: ride),
        );
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.controller, required this.ride});

  final MobilityDashboardController controller;
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 920;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _MainColumn(controller: controller, ride: ride),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _OperationsColumn(
                          controller: controller,
                          ride: ride,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MainColumn(controller: controller, ride: ride),
                      const SizedBox(height: 16),
                      _OperationsColumn(controller: controller, ride: ride),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _MainColumn extends StatelessWidget {
  const _MainColumn({required this.controller, required this.ride});

  final MobilityDashboardController controller;
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RideHeader(ride: ride),
        const SizedBox(height: 16),
        RideMapPreview(ride: ride),
        const SizedBox(height: 16),
        RideStatusTimeline(activeStatus: ride.status),
      ],
    );
  }
}

class _OperationsColumn extends StatelessWidget {
  const _OperationsColumn({required this.controller, required this.ride});

  final MobilityDashboardController controller;
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardSection(
          title: 'Demo roles',
          child: SegmentedButton<AppUserRole>(
            segments: const [
              ButtonSegment(
                value: AppUserRole.driver,
                icon: Icon(Icons.local_taxi_outlined),
                label: Text('Driver'),
              ),
              ButtonSegment(
                value: AppUserRole.passenger,
                icon: Icon(Icons.person_pin_circle_outlined),
                label: Text('Passenger'),
              ),
            ],
            selected: {controller.currentUser?.role ?? AppUserRole.driver},
            onSelectionChanged: (selection) {
              controller.switchRole(selection.first);
            },
          ),
        ),
        const SizedBox(height: 16),
        DashboardSection(
          title: 'Ride controls',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: controller.isBusy ? null : controller.advanceStatus,
                icon: controller.isBusy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.route_outlined),
                label: const Text('Advance ride status'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: controller.isBusy ? null : controller.moveDriverCloser,
                icon: const Icon(Icons.my_location_outlined),
                label: const Text('Push driver location'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: controller.toggleBackgroundTracking,
                icon: Icon(
                  controller.isTrackingInBackground
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                ),
                label: Text(
                  controller.isTrackingInBackground
                      ? 'Stop background tracking'
                      : 'Start background tracking',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        DashboardSection(
          title: 'Realtime event log',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: controller.events
                .map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      event,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _RideHeader extends StatelessWidget {
  const _RideHeader({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DashboardSection(
      title: 'Active ride',
      trailing: StatusChip(label: ride.status.label),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${ride.pickupLabel} to ${ride.dropoffLabel}',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MetricTile(
                label: 'ETA',
                value: '${ride.etaMinutes} min',
                icon: Icons.timer_outlined,
              ),
              _MetricTile(
                label: 'Distance',
                value: '${ride.distanceKm.toStringAsFixed(1)} km',
                icon: Icons.social_distance_outlined,
              ),
              _MetricTile(
                label: 'Driver speed',
                value: '${ride.driver.speedKmh.toStringAsFixed(0)} km/h',
                icon: Icons.speed_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4EAF0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(
                  value,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
