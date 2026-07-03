import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/family.dart';
import '../models/family_member.dart';
import '../models/member_role.dart';
import '../utils/geo_utils.dart';

class FamilyService extends ChangeNotifier {
  FamilyService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Family? _family;
  FamilyMember? _currentMember;

  Family? get family => _family;
  FamilyMember? get currentMember => _currentMember;
  String? get familyId => _family?.id;

  Future<void> loadForUser(String uid) async {
    final memberDoc = await _firestore.collection('members').doc(uid).get();

    if (!memberDoc.exists) {
      _family = null;
      _currentMember = null;
      notifyListeners();
      return;
    }

    _currentMember = FamilyMember.fromFirestore(memberDoc);

    final familyDoc =
        await _firestore.collection('families').doc(_currentMember!.familyId).get();
    _family = familyDoc.exists ? Family.fromFirestore(familyDoc) : null;
    notifyListeners();
  }

  Stream<List<FamilyMember>> watchMembers(String familyId) {
    return _firestore
        .collection('members')
        .where('familyId', isEqualTo: familyId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(FamilyMember.fromFirestore).toList());
  }

  Future<Family> createFamily({
    required String uid,
    required String displayName,
    required String email,
    required String familyName,
    String? photoUrl,
  }) async {
    final familyRef = _firestore.collection('families').doc();
    final inviteCode = GeoUtils.generateInviteCode();

    final family = Family(
      id: familyRef.id,
      name: familyName,
      inviteCode: inviteCode,
      createdBy: uid,
    );

    final member = FamilyMember(
      uid: uid,
      familyId: familyRef.id,
      displayName: displayName,
      email: email,
      role: MemberRole.parent,
      photoUrl: photoUrl,
    );

    await _firestore.runTransaction((transaction) async {
      transaction.set(familyRef, family.toFirestore());
      transaction.set(_firestore.collection('members').doc(uid), {
        ...member.toFirestore(),
        'uid': uid,
      });
    });

    _family = family;
    _currentMember = member;
    notifyListeners();
    return family;
  }

  Future<Family> joinFamily({
    required String uid,
    required String displayName,
    required String email,
    required String inviteCode,
    MemberRole role = MemberRole.child,
    String? photoUrl,
  }) async {
    final familyQuery = await _firestore
        .collection('families')
        .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
        .limit(1)
        .get();

    if (familyQuery.docs.isEmpty) {
      throw Exception('Invalid invite code');
    }

    final familyDoc = familyQuery.docs.first;
    final family = Family.fromFirestore(familyDoc);

    final member = FamilyMember(
      uid: uid,
      familyId: family.id,
      displayName: displayName,
      email: email,
      role: role,
      photoUrl: photoUrl,
    );

    await _firestore.collection('members').doc(uid).set({
      ...member.toFirestore(),
      'uid': uid,
    });

    _family = family;
    _currentMember = member;
    notifyListeners();
    return family;
  }

  Future<void> updateMemberRole(String memberId, MemberRole role) async {
    await _firestore.collection('members').doc(memberId).update({
      'role': role.name,
    });
  }
}
