import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/family_member.dart';
import '../../models/location_point.dart';
import '../../services/family_service.dart';
import '../../services/location_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String? _selectedMemberId;

  @override
  Widget build(BuildContext context) {
    final familyService = context.watch<FamilyService>();
    final familyId = familyService.familyId!;
    final currentMemberId = familyService.currentMember?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Location History')),
      body: StreamBuilder<List<FamilyMember>>(
        stream: context.read<FamilyService>().watchMembers(familyId),
        builder: (context, memberSnapshot) {
          final members = memberSnapshot.data ?? [];
          final memberId = _selectedMemberId ??
              currentMemberId ??
              (members.isNotEmpty ? members.first.uid : null);

          if (memberId == null) {
            return const Center(child: Text('No members yet'));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: members.map((member) {
                    final selected = member.uid == memberId;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(member.displayName),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedMemberId = member.uid),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<LocationPoint>>(
                  stream: context.read<LocationService>().watchHistory(
                        familyId: familyId,
                        memberId: memberId,
                      ),
                  builder: (context, historySnapshot) {
                    final points = historySnapshot.data ?? [];
                    if (points.isEmpty) {
                      return const Center(
                        child: Text('No location history in the last 48 hours'),
                      );
                    }

                    final timeFormat = DateFormat('HH:mm');
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: points.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final point = points[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${index + 1}'),
                          ),
                          title: Text(point.placeName ?? 'On the move'),
                          subtitle: Text(
                            '${timeFormat.format(point.timestamp)} · '
                            '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
                          ),
                          trailing: point.batteryLevel != null
                              ? Text('${point.batteryLevel}%')
                              : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
