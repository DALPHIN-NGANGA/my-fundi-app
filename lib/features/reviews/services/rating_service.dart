import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:my_fundi/features/reviews/models/review_model.dart';

class RatingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addReview(Review review) async {
    final fundiRef = _firestore
        .collection('fundi_profiles')
        .doc(review.fundiId);
    final reviewRef = fundiRef.collection('reviews').doc(review.id);

    return _firestore
        .runTransaction((transaction) async {
          final fundiDoc = await transaction.get(fundiRef);
          if (!fundiDoc.exists) {
            throw Exception("Fundi Profile does not exist!");
          }

          final data = fundiDoc.data()!;
          final currentRating = (data['rating'] as num?)?.toDouble() ?? 0.0;
          final currentCount = (data['reviewCount'] as num?)?.toInt() ?? 0;

          // Calculate new average
          final newCount = currentCount + 1;
          final newRating =
              ((currentRating * currentCount) + review.rating) / newCount;

          // Update Profile Stats
          transaction.update(fundiRef, {
            'rating': newRating,
            'reviewCount': newCount,
          });

          // Add Review
          transaction.set(reviewRef, review.toMap());
        })
        .catchError((e) {
          debugPrint('Error adding review: $e');
          throw e;
        });
  }

  Stream<List<Review>> getReviews(String fundiId) {
    return _firestore
        .collection('fundi_profiles')
        .doc(fundiId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Review.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
