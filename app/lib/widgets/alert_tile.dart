import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/family_alert.dart';
import '../theme/app_theme.dart';

class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert, this.onTap});

  final FamilyAlert alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm · MMM d');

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
        ),
      ),
      subtitle: Text(
        timeFormat.format(alert.timestamp),
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
      ),
      trailing: alert.read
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
