import 'package:cloud_firestore/cloud_firestore.dart';

import 'member_role.dart';

class FamilyMember {
  const FamilyMember({
    required this.uid,
    required this.familyId,
    required this.displayName,
    required this.email,
    required this.role,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.batteryLevel,
    this.lastSeen,
    this.currentPlaceId,
    this.currentPlaceName,
    this.isSharingLocation = true,
    this.sosActive = false,
    this.sosTriggeredAt,
  });

  final String uid;
  final String familyId;
  final String displayName;
  final String email;
  final MemberRole role;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final int? batteryLevel;
  final DateTime? lastSeen;
  final String? currentPlaceId;
  final String? currentPlaceName;
  final bool isSharingLocation;
  final bool sosActive;
  final DateTime? sosTriggeredAt;

  bool get hasLocation => latitude != null && longitude != null;

  factory FamilyMember.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FamilyMember(
      uid: doc.id,
      familyId: data['familyId'] as String,
      displayName: data['displayName'] as String? ?? 'Family Member',
      email: data['email'] as String? ?? '',
      role: MemberRole.fromString(data['role'] as String? ?? 'guest'),
      photoUrl: data['photoUrl'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      batteryLevel: data['batteryLevel'] as int?,
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      currentPlaceId: data['currentPlaceId'] as String?,
      currentPlaceName: data['currentPlaceName'] as String?,
      isSharingLocation: data['isSharingLocation'] as bool? ?? true,
      sosActive: data['sosActive'] as bool? ?? false,
      sosTriggeredAt: (data['sosTriggeredAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'displayName': displayName,
      'email': email,
      'role': role.name,
      'photoUrl': photoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'batteryLevel': batteryLevel,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : FieldValue.serverTimestamp(),
      'currentPlaceId': currentPlaceId,
      'currentPlaceName': currentPlaceName,
      'isSharingLocation': isSharingLocation,
    };
  }

  FamilyMember copyWith({
    String? displayName,
    MemberRole? role,
    double? latitude,
    double? longitude,
    int? batteryLevel,
    DateTime? lastSeen,
    String? currentPlaceId,
    String? currentPlaceName,
    bool? isSharingLocation,
  }) {
    return FamilyMember(
      uid: uid,
      familyId: familyId,
      displayName: displayName ?? this.displayName,
      email: email,
      role: role ?? this.role,
      photoUrl: photoUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      lastSeen: lastSeen ?? this.lastSeen,
      currentPlaceId: currentPlaceId ?? this.currentPlaceId,
      currentPlaceName: currentPlaceName ?? this.currentPlaceName,
      isSharingLocation: isSharingLocation ?? this.isSharingLocation,
    );
  }
}
