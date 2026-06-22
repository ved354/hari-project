import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/review_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/rating_bar.dart';

class AdminReviewsScreen extends StatelessWidget {
  const AdminReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: StreamBuilder<List<ReviewModel>>(
        stream: firestoreService.streamAllReviews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final reviews = snapshot.data ?? [];
          if (reviews.isEmpty) return const Center(child: Text('No reviews yet'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Row(children: [
                    Expanded(child: Text(review.userName.isNotEmpty ? review.userName : 'Anonymous')),
                    RatingBar(rating: review.rating.toDouble(), starSize: 14),
                  ]),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (review.comment.isNotEmpty) Text(review.comment, maxLines: 3),
                      const SizedBox(height: 4),
                      Text(DateFormat('dd MMM yyyy').format(review.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                    ],
                  ),
                  trailing: Switch(
                    value: review.visible,
                    activeColor: AppColors.success,
                    onChanged: (val) {
                      firestoreService.toggleReviewVisibility(review.id, val);
                      if (review.productId.isNotEmpty) {
                        firestoreService.updateProductRating(review.productId);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
