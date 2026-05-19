import 'package:flutter/material.dart';

import '../../domain/entities/ride_status.dart';
import 'dashboard_section.dart';

class RideStatusTimeline extends StatelessWidget {
  const RideStatusTimeline({super.key, required this.activeStatus});

  final RideStatus activeStatus;

  @override
  Widget build(BuildContext context) {
    final statuses = RideStatus.values
        .where((status) => status != RideStatus.cancelled)
        .toList();
    final activeIndex = statuses.indexOf(activeStatus);

    return DashboardSection(
      title: 'Ride state machine',
      child: Column(
        children: [
          for (var index = 0; index < statuses.length; index++)
            _TimelineRow(
              status: statuses[index],
              isActive: statuses[index] == activeStatus,
              isDone: activeIndex >= 0 && index < activeIndex,
              isLast: index == statuses.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.status,
    required this.isActive,
    required this.isDone,
    required this.isLast,
  });

  final RideStatus status;
  final bool isActive;
  final bool isDone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final markerColor = isActive || isDone
        ? colorScheme.primary
        : const Color(0xFFCBD5E1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: markerColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDone ? Icons.check : Icons.circle,
                size: isDone ? 18 : 8,
                color: Colors.white,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 34,
                color: markerColor.withValues(alpha: 0.5),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  status.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
