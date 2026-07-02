import 'package:cloud_firestore/cloud_firestore.dart';

class LocationPoint {
  const LocationPoint({
    required this.id,
    required this.memberId,
    required this.familyId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.placeId,
    this.placeName,
    this.batteryLevel,
  });

  final String id;
  final String memberId;
  final String familyId;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? placeId;
  final String? placeName;
  final int? batteryLevel;

  factory LocationPoint.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return LocationPoint(
      id: doc.id,
      memberId: data['memberId'] as String,
      familyId: data['familyId'] as String,
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      placeId: data['placeId'] as String?,
      placeName: data['placeName'] as String?,
      batteryLevel: data['batteryLevel'] as int?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'memberId': memberId,
      'familyId': familyId,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': Timestamp.fromDate(timestamp),
      'placeId': placeId,
      'placeName': placeName,
      'batteryLevel': batteryLevel,
    };
  }
}
