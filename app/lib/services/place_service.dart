import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/place.dart';

class PlaceService extends ChangeNotifier {
  PlaceService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<Place>> watchPlaces(String familyId) {
    return _firestore
        .collection('places')
        .where('familyId', isEqualTo: familyId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Place.fromFirestore).toList());
  }

  Future<void> addPlace(Place place) async {
    final ref = _firestore.collection('places').doc();
    await ref.set({
      ...place.toFirestore(),
      'familyId': place.familyId,
    });
  }

  Future<void> updatePlace(Place place) async {
    await _firestore.collection('places').doc(place.id).update({
      'name': place.name,
      'latitude': place.latitude,
      'longitude': place.longitude,
      'radius': place.radius,
      'type': place.type.name,
      'arrivalAlerts': place.arrivalAlerts,
      'departureAlerts': place.departureAlerts,
    });
  }

  Future<void> deletePlace(String placeId) async {
    await _firestore.collection('places').doc(placeId).delete();
  }
}
