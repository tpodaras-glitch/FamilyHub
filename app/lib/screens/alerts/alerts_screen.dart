import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/alert_service.dart';
import '../../services/family_service.dart';
import '../../widgets/alert_tile.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final familyId = context.watch<FamilyService>().familyId!;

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
                  'Arrival and departure alerts will appear here when family members enter or leave saved places.',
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
              return AlertTile(
                alert: alert,
                onTap: () => context.read<AlertService>().markAsRead(alert.id),
              );
            },
          );
        },
      ),
    );
  }
}
