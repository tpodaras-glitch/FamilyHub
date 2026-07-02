import 'package:cloud_firestore/cloud_firestore.dart';

enum AlertType { arrival, departure, missedArrival, sos, checkIn }

class FamilyAlert {
  const FamilyAlert({
    required this.id,
    required this.familyId,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.message,
    required this.timestamp,
    this.placeId,
    this.placeName,
    this.read = false,
  });

  final String id;
  final String familyId;
  final String memberId;
  final String memberName;
  final AlertType type;
  final String message;
  final DateTime timestamp;
  final String? placeId;
  final String? placeName;
  final bool read;

  factory FamilyAlert.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FamilyAlert(
      id: doc.id,
      familyId: data['familyId'] as String,
      memberId: data['memberId'] as String,
      memberName: data['memberName'] as String? ?? 'Family Member',
      type: AlertType.values.firstWhere(
        (type) => type.name == data['type'],
        orElse: () => AlertType.arrival,
      ),
      message: data['message'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      placeId: data['placeId'] as String?,
      placeName: data['placeName'] as String?,
      read: data['read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'memberId': memberId,
      'memberName': memberName,
      'type': type.name,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
      'placeId': placeId,
      'placeName': placeName,
      'read': read,
    };
  }
}
