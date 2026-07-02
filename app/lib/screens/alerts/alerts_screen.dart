import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/family_alert.dart';
import '../../models/member_role.dart';
import '../../services/alert_service.dart';
import '../../services/family_service.dart';
import '../../widgets/alert_tile.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final familyId = context.watch<FamilyService>().familyId!;
    final currentMember = context.watch<FamilyService>().currentMember;
    final isParent = currentMember?.role == MemberRole.parent;

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: StreamBuilder(
        stream: context.read<AlertService>().watchAlerts(familyId),
        builder: (context, snapshot) {
          final alerts = snapshot.data ?? [];
          if (alerts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Arrival, departure, and SOS alerts will appear here.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final alert = alerts[index];
              final isSos = alert.type == AlertType.sos && !alert.read;

              return AlertTile(
                alert: alert,
                onTap: () {
                  if (!alert.read) {
                    context.read<AlertService>().markAsRead(alert.id);
                  }
                },
                onResolve: isSos && isParent
                    ? () => context.read<AlertService>().resolveSosAlert(
                          alertId: alert.id,
                          memberId: alert.memberId,
                        )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
