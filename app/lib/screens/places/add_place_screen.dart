import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/place.dart';
import '../../models/place_type.dart';
import '../../services/family_service.dart';
import '../../services/place_service.dart';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _nameController = TextEditingController();
  PlaceType _type = PlaceType.home;
  double _radius = 150;
  double? _latitude;
  double? _longitude;
  bool _arrivalAlerts = true;
  bool _departureAlerts = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty ||
        _latitude == null ||
        _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and wait for location')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final familyId = context.read<FamilyService>().familyId!;
      final place = Place(
        id: const Uuid().v4(),
        familyId: familyId,
        name: _nameController.text.trim(),
        latitude: _latitude!,
        longitude: _longitude!,
        radius: _radius,
        type: _type,
        arrivalAlerts: _arrivalAlerts,
        departureAlerts: _departureAlerts,
      );

      await context.read<PlaceService>().addPlace(place);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Place')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Place name'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PlaceType>(
            value: _type,
            decoration: const InputDecoration(labelText: 'Category'),
            items: PlaceType.values
                .map((type) => DropdownMenuItem(value: type, child: Text(type.label)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _type = value);
            },
          ),
          const SizedBox(height: 16),
          Text('Radius: ${_radius.toInt()}m'),
          Slider(
            value: _radius,
            min: 50,
            max: 1000,
            divisions: 19,
            label: '${_radius.toInt()}m',
            onChanged: (value) => setState(() => _radius = value),
          ),
          SwitchListTile(
            title: const Text('Arrival alerts'),
            value: _arrivalAlerts,
            onChanged: (value) => setState(() => _arrivalAlerts = value),
          ),
          SwitchListTile(
            title: const Text('Departure alerts'),
            value: _departureAlerts,
            onChanged: (value) => setState(() => _departureAlerts = value),
          ),
          if (_latitude != null && _longitude != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Location: ${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save place'),
          ),
        ],
      ),
    );
  }
}
