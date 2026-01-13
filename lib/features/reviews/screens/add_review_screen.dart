import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/features/reviews/models/review_model.dart';
import 'package:my_fundi/features/reviews/services/rating_service.dart';
import 'package:my_fundi/shared/utils/ui_helpers.dart';

class AddReviewScreen extends StatefulWidget {
  final String fundiId;
  const AddReviewScreen({super.key, required this.fundiId});

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _commentController = TextEditingController();
  final _ratingService = RatingService();
  double _rating = 3.0;
  bool _isLoading = false;

  Future<void> _submitReview() async {
    final user = context.read<AuthProvider>().user;
    final userModel = context.read<AuthProvider>().userModel;
    
    if (user == null || userModel == null) return;

    if (_commentController.text.trim().isEmpty) {
      UIHelpers.showError(context, 'Please add a comment');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final review = Review(
        id: const Uuid().v4(),
        fundiId: widget.fundiId,
        reviewerId: user.uid,
        reviewerName: userModel.name,
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _ratingService.addReview(review);

      if (mounted) {
        UIHelpers.showSuccess(context, 'Review added!');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        UIHelpers.showError(context, 'Failed to add review: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Write a Review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Rate your experience',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                setState(() => _rating = rating);
              },
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Share details of your own experience with this professional...',
                border: OutlineInputBorder(),
                labelText: 'Comment',
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SUBMIT REVIEW'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
