import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/family_service.dart';
import '../../services/place_service.dart';
import '../../widgets/place_card.dart';
import 'add_place_screen.dart';

class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final familyId = context.watch<FamilyService>().familyId;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Places')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPlaceScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add place'),
      ),
      body: StreamBuilder(
        stream: context.read<PlaceService>().watchPlaces(familyId!),
        builder: (context, snapshot) {
          final places = snapshot.data ?? [];
          if (places.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Add Home, School, and other important places to get arrival and departure alerts.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: places.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final place = places[index];
              return PlaceCard(
                place: place,
                onDelete: () =>
                    context.read<PlaceService>().deletePlace(place.id),
              );
            },
          );
        },
      ),
    );
  }
}
