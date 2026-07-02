import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/family_alert.dart';
import '../theme/app_theme.dart';

class AlertTile extends StatelessWidget {
  const AlertTile({
    super.key,
    required this.alert,
    this.onTap,
    this.onResolve,
  });

  final FamilyAlert alert;
  final VoidCallback? onTap;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('MMM d');
    final isSos = alert.type == AlertType.sos;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: _colorForType(alert.type).withValues(alpha: 0.15),
        child: Icon(_iconForType(alert.type), color: _colorForType(alert.type)),
      ),
      title: Text(
        alert.message,
        style: TextStyle(
          fontWeight: alert.read ? FontWeight.normal : FontWeight.w600,
          color: isSos && !alert.read ? AppTheme.danger : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${timeFormat.format(alert.timestamp)} · ${dateFormat.format(alert.timestamp)}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          if (isSos && alert.hasLocation)
            Text(
              '${alert.latitude!.toStringAsFixed(5)}, ${alert.longitude!.toStringAsFixed(5)}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
        ],
      ),
      trailing: isSos && !alert.read && onResolve != null
          ? TextButton(
              onPressed: onResolve,
              child: const Text('Resolve'),
            )
          : alert.read
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
    );
  }

  IconData _iconForType(AlertType type) {
    switch (type) {
      case AlertType.arrival:
        return Icons.login;
      case AlertType.departure:
        return Icons.logout;
      case AlertType.missedArrival:
        return Icons.warning_amber_outlined;
      case AlertType.sos:
        return Icons.sos;
      case AlertType.checkIn:
        return Icons.check_circle_outline;
    }
  }

  Color _colorForType(AlertType type) {
    switch (type) {
      case AlertType.arrival:
        return AppTheme.success;
      case AlertType.departure:
        return AppTheme.secondary;
      case AlertType.missedArrival:
        return AppTheme.warning;
      case AlertType.sos:
        return AppTheme.danger;
      case AlertType.checkIn:
        return AppTheme.primary;
    }
  }
}

class SosBanner extends StatelessWidget {
  const SosBanner({
    super.key,
    required this.alerts,
    this.onTap,
  });

  final List<FamilyAlert> alerts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();

    final alert = alerts.first;
    return Material(
      color: AppTheme.danger,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.sos, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  alert.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
