import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/family_member.dart';
import '../theme/app_theme.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.member,
    this.onTap,
    this.isSelected = false,
  });

  final FamilyMember member;
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final lastSeenText = member.lastSeen != null
        ? 'Last seen ${timeFormat.format(member.lastSeen!)}'
        : 'No location yet';

    return Card(
      color: member.sosActive
          ? AppTheme.danger.withValues(alpha: 0.08)
          : isSelected
              ? AppTheme.primary.withValues(alpha: 0.08)
              : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                backgroundImage:
                    member.photoUrl != null ? NetworkImage(member.photoUrl!) : null,
                child: member.photoUrl == null
                    ? Text(
                        member.displayName.isNotEmpty
                            ? member.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            member.displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (member.sosActive) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.danger,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'SOS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.sosActive
                          ? 'Emergency — needs help'
                          : member.currentPlaceName ?? lastSeenText,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (member.batteryLevel != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _batteryIcon(member.batteryLevel!),
                      size: 18,
                      color: _batteryColor(member.batteryLevel!),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${member.batteryLevel}%',
                      style: TextStyle(
                        color: _batteryColor(member.batteryLevel!),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _batteryIcon(int level) {
    if (level >= 80) return Icons.battery_full;
    if (level >= 50) return Icons.battery_5_bar;
    if (level >= 20) return Icons.battery_3_bar;
    return Icons.battery_alert;
  }

  Color _batteryColor(int level) {
    if (level >= 20) return AppTheme.textSecondary;
    return AppTheme.danger;
  }
}
