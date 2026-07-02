import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/location_point.dart';
import '../models/place.dart';
import '../utils/geo_utils.dart';

class LocationService extends ChangeNotifier {
  LocationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final Battery _battery = Battery();

  StreamSubscription<Position>? _positionSubscription;
  Timer? _uploadTimer;
  Position? _lastPosition;
  int? _batteryLevel;

  static const Duration uploadInterval = Duration(minutes: 3);

  Position? get lastPosition => _lastPosition;
  int? get batteryLevel => _batteryLevel;

  Future<bool> requestPermissions() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> startTracking({
    required String memberId,
    required String familyId,
    required List<Place> places,
  }) async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      throw Exception('Location permission denied');
    }

    await stopTracking();

    _batteryLevel = await _battery.batteryLevel;

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 25,
      ),
    ).listen((position) {
      _lastPosition = position;
      notifyListeners();
    });

    _uploadTimer = Timer.periodic(uploadInterval, (_) async {
      if (_lastPosition == null) return;
      await uploadLocation(
        memberId: memberId,
        familyId: familyId,
        places: places,
      );
    });

    _lastPosition ??= await Geolocator.getCurrentPosition();
    await uploadLocation(
      memberId: memberId,
      familyId: familyId,
      places: places,
    );
  }

  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _uploadTimer?.cancel();
    _uploadTimer = null;
  }

  Future<void> uploadLocation({
    required String memberId,
    required String familyId,
    required List<Place> places,
    Position? positionOverride,
  }) async {
    final position =
        positionOverride ?? _lastPosition ?? await Geolocator.getCurrentPosition();
    _lastPosition = position;
    _batteryLevel = await _battery.batteryLevel;

    final containingPlace = GeoUtils.findContainingPlace(
      position.latitude,
      position.longitude,
      places,
    );

    final memberRef = _firestore.collection('members').doc(memberId);
    final historyRef = _firestore.collection('locationHistory').doc();

    final locationPoint = LocationPoint(
      id: historyRef.id,
      memberId: memberId,
      familyId: familyId,
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: DateTime.now(),
      placeId: containingPlace?.id,
      placeName: containingPlace?.name,
      batteryLevel: _batteryLevel,
    );

    await _firestore.runTransaction((transaction) async {
      transaction.set(memberRef, {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'batteryLevel': _batteryLevel,
        'lastSeen': FieldValue.serverTimestamp(),
        'currentPlaceId': containingPlace?.id,
        'currentPlaceName': containingPlace?.name,
      }, SetOptions(merge: true));

      transaction.set(historyRef, locationPoint.toFirestore());
    });

    notifyListeners();
  }

  Stream<List<LocationPoint>> watchHistory({
    required String familyId,
    required String memberId,
    Duration lookback = const Duration(hours: 48),
  }) {
    final since = DateTime.now().subtract(lookback);
    return _firestore
        .collection('locationHistory')
        .where('familyId', isEqualTo: familyId)
        .where('memberId', isEqualTo: memberId)
        .where('timestamp', isGreaterThan: Timestamp.fromDate(since))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(LocationPoint.fromFirestore).toList());
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
