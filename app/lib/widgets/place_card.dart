import 'package:flutter/material.dart';

import '../models/place.dart';
import '../models/place_type.dart';
import '../theme/app_theme.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    this.onTap,
    this.onDelete,
  });

  final Place place;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppTheme.secondary.withValues(alpha: 0.15),
          child: Icon(_iconForType(place.type), color: AppTheme.secondary),
        ),
        title: Text(
          place.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${place.type.label} · ${place.radius.toInt()}m radius',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                onPressed: onDelete,
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }

  IconData _iconForType(PlaceType type) {
    switch (type) {
      case PlaceType.home:
        return Icons.home_outlined;
      case PlaceType.school:
        return Icons.school_outlined;
      case PlaceType.activities:
        return Icons.sports_soccer_outlined;
      case PlaceType.friends:
        return Icons.people_outline;
      case PlaceType.emergency:
        return Icons.local_hospital_outlined;
      case PlaceType.other:
        return Icons.place_outlined;
    }
  }
}
