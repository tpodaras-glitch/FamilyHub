import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/family_alert.dart';

class AlertService extends ChangeNotifier {
  AlertService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<FamilyAlert>> watchAlerts(String familyId) {
    return _firestore
        .collection('alerts')
        .where('familyId', isEqualTo: familyId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(FamilyAlert.fromFirestore).toList());
  }

  Future<void> markAsRead(String alertId) async {
    await _firestore.collection('alerts').doc(alertId).update({'read': true});
  }
}
