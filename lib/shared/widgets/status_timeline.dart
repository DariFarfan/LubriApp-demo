import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/models/status_history.dart';
import '../../core/theme/app_theme.dart';

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({
    super.key,
    required this.history,
    required this.currentStatus,
    required this.allSteps,
  });

  final List<StatusHistory> history;
  final String currentStatus;

  // Ordered list of all possible status steps shown to the client
  final List<({String status, String label})> allSteps;

  static const _clientSteps = [
    (status: 'synced', label: 'Recibido'),
    (status: 'in_sap', label: 'En preparación'),
    (status: 'dispatched', label: 'En camino'),
    (status: 'delivered', label: 'Entregado'),
  ];

  @override
  Widget build(BuildContext context) {
    final steps = allSteps.isEmpty ? _clientSteps : allSteps;
    final completedStatuses = history.map((h) => h.status).toSet();
    final formatter = DateFormat("d MMM · HH:mm", 'es_PE');

    // Find timestamp for each step from history
    StatusHistory? historyFor(String status) {
      try {
        return history.firstWhere((h) => h.status == status);
      } catch (_) {
        return null;
      }
    }

    return Column(
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          _TimelineStep(
            label: steps[i].label,
            timestamp: historyFor(steps[i].status) != null
                ? formatter.format(historyFor(steps[i].status)!.timestamp)
                : null,
            state: _stepState(steps[i].status, completedStatuses, currentStatus),
            isLast: i == steps.length - 1,
          ),
        ],
      ],
    );
  }

  _StepState _stepState(
    String stepStatus,
    Set<String> completedStatuses,
    String current,
  ) {
    if (stepStatus == current) return _StepState.current;
    if (completedStatuses.contains(stepStatus)) return _StepState.completed;
    return _StepState.pending;
  }
}

enum _StepState { completed, current, pending }

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.timestamp,
    required this.state,
    required this.isLast,
  });

  final String label;
  final String? timestamp;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _StepState.completed => AppColors.statusDelivered,
      _StepState.current => AppColors.primary,
      _StepState.pending => AppColors.border,
    };

    final icon = switch (state) {
      _StepState.completed => Icons.check_circle,
      _StepState.current => Icons.radio_button_checked,
      _StepState.pending => Icons.radio_button_unchecked,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + vertical line
          Column(
            children: [
              Icon(icon, color: color, size: 22),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: state == _StepState.pending
                        ? AppColors.border
                        : AppColors.statusDelivered.withValues(alpha: 0.4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: state == _StepState.current
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: state == _StepState.pending
                              ? AppColors.textDisabled
                              : AppColors.textPrimary,
                        ),
                  ),
                  if (timestamp != null)
                    Text(
                      timestamp!,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
