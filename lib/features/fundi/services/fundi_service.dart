import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_fundi/features/fundi/models/fundi_profile.dart';

class FundiService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createOrUpdateProfile(FundiProfile profile) async {
    await _firestore
        .collection('fundi_profiles')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  Future<FundiProfile?> getProfile(String uid) async {
    try {
      final doc = await _firestore.collection('fundi_profiles').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return FundiProfile.fromMap(doc.data()!, uid);
      }
    } catch (e) {
      debugPrint('Error fetching fundi profile: $e');
    }
    return null;
  }

  Future<List<FundiProfile>> getAllFundis() async {
    try {
      // TODO: Implement pagination and filtering
      final snapshot = await _firestore.collection('fundi_profiles').get();
      return snapshot.docs
          .map((doc) => FundiProfile.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Error fetching fundis: $e');
      return [];
    }
  }
}
