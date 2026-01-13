import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:my_fundi/features/reviews/models/review_model.dart';
import 'package:my_fundi/features/reviews/services/rating_service.dart';
import 'package:intl/intl.dart';

class ReviewListWidget extends StatelessWidget {
  final String fundiId;
  const ReviewListWidget({super.key, required this.fundiId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Review>>(
      stream: RatingService().getReviews(fundiId),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final reviews = snapshot.data!;
        if (reviews.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'No reviews yet. Be the first!',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reviews.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final review = reviews[index];
            return ListTile(
              title: Text(
                review.reviewerName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  RatingBarIndicator(
                    rating: review.rating,
                    itemBuilder: (context, index) =>
                        const Icon(Icons.star, color: Colors.amber),
                    itemCount: 5,
                    itemSize: 14.0,
                    direction: Axis.horizontal,
                  ),
                  const SizedBox(height: 4),
                  Text(review.comment),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.yMMMd().format(review.createdAt),
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
