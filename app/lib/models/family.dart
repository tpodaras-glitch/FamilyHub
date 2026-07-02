import 'package:cloud_firestore/cloud_firestore.dart';

class Family {
  const Family({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.createdBy,
    this.createdAt,
    this.locationRetentionDays = 30,
  });

  final String id;
  final String name;
  final String inviteCode;
  final String createdBy;
  final DateTime? createdAt;
  final int locationRetentionDays;

  factory Family.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Family(
      id: doc.id,
      name: data['name'] as String,
      inviteCode: data['inviteCode'] as String,
      createdBy: data['createdBy'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      locationRetentionDays: data['locationRetentionDays'] as int? ?? 30,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'locationRetentionDays': locationRetentionDays,
    };
  }
}
