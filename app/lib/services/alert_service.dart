import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/family_alert.dart';
import '../models/place.dart';
import 'location_service.dart';

class AlertService extends ChangeNotifier {
  AlertService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const Duration sosCooldown = Duration(minutes: 5);
  static const _lastSosKey = 'last_sos_timestamp';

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

  Stream<List<FamilyAlert>> watchActiveSosAlerts(String familyId) {
    return watchAlerts(familyId).map(
      (alerts) => alerts
          .where((alert) => alert.type == AlertType.sos && !alert.read)
          .toList(),
    );
  }

  Future<void> markAsRead(String alertId) async {
    await _firestore.collection('alerts').doc(alertId).update({'read': true});
  }

  Future<void> resolveSosAlert({
    required String alertId,
    required String memberId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      transaction.update(_firestore.collection('alerts').doc(alertId), {
        'read': true,
      });
      transaction.update(_firestore.collection('members').doc(memberId), {
        'sosActive': false,
        'sosTriggeredAt': null,
      });
    });
  }

  Future<Duration?> sosCooldownRemaining() async {
    final prefs = await SharedPreferences.getInstance();
    final lastSosMs = prefs.getInt(_lastSosKey);
    if (lastSosMs == null) return null;

    final elapsed = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastSosMs),
    );
    if (elapsed >= sosCooldown) return null;
    return sosCooldown - elapsed;
  }

  Future<void> triggerSos({
    required String memberId,
    required String familyId,
    required String memberName,
    required LocationService locationService,
    required List<Place> places,
  }) async {
    final cooldown = await sosCooldownRemaining();
    if (cooldown != null) {
      final minutes = cooldown.inMinutes;
      final seconds = cooldown.inSeconds % 60;
      throw SosCooldownException(minutes, seconds);
    }

    final hasPermission = await locationService.requestPermissions();
    if (!hasPermission) {
      throw Exception('Location permission is required to send SOS');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    await locationService.uploadLocation(
      memberId: memberId,
      familyId: familyId,
      places: places,
      positionOverride: position,
    );

    final message = '$memberName sent an SOS — needs help now';

    await _firestore.runTransaction((transaction) async {
      final alertRef = _firestore.collection('alerts').doc();
      transaction.set(alertRef, {
        'familyId': familyId,
        'memberId': memberId,
        'memberName': memberName,
        'type': AlertType.sos.name,
        'message': message,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      transaction.set(
        _firestore.collection('members').doc(memberId),
        {
          'sosActive': true,
          'sosTriggeredAt': FieldValue.serverTimestamp(),
          'latitude': position.latitude,
          'longitude': position.longitude,
          'lastSeen': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSosKey, DateTime.now().millisecondsSinceEpoch);
    notifyListeners();
  }
}

class SosCooldownException implements Exception {
  SosCooldownException(this.minutes, this.seconds);

  final int minutes;
  final int seconds;

  @override
  String toString() =>
      'Please wait ${minutes}m ${seconds}s before sending another SOS';
}
