import 'package:cloud_firestore/cloud_firestore.dart';

import 'place_type.dart';

class Place {
  const Place({
    required this.id,
    required this.familyId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.type,
    this.arrivalAlerts = true,
    this.departureAlerts = true,
    this.createdAt,
  });

  final String id;
  final String familyId;
  final String name;
  final double latitude;
  final double longitude;
  final double radius;
  final PlaceType type;
  final bool arrivalAlerts;
  final bool departureAlerts;
  final DateTime? createdAt;

  factory Place.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Place(
      id: doc.id,
      familyId: data['familyId'] as String,
      name: data['name'] as String,
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      radius: (data['radius'] as num).toDouble(),
      type: PlaceType.fromString(data['type'] as String? ?? 'other'),
      arrivalAlerts: data['arrivalAlerts'] as bool? ?? true,
      departureAlerts: data['departureAlerts'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'type': type.name,
      'arrivalAlerts': arrivalAlerts,
      'departureAlerts': departureAlerts,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  Place copyWith({
    String? name,
    double? latitude,
    double? longitude,
    double? radius,
    PlaceType? type,
    bool? arrivalAlerts,
    bool? departureAlerts,
  }) {
    return Place(
      id: id,
      familyId: familyId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      type: type ?? this.type,
      arrivalAlerts: arrivalAlerts ?? this.arrivalAlerts,
      departureAlerts: departureAlerts ?? this.departureAlerts,
      createdAt: createdAt,
    );
  }
}
