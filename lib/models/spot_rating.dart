import 'package:cloud_firestore/cloud_firestore.dart';

class SpotRating {
  final String id;
  final String userId;
  final String userEmail;
  final int stars;
  final String comment;
  final String imageUrl;
  final DateTime createdAt;

  SpotRating({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.stars,
    required this.comment,
    required this.imageUrl,
    required this.createdAt,
  });

  factory SpotRating.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SpotRating(
      id: doc.id,
      userId: data['userId'] as String,
      userEmail: (data['userEmail'] as String?) ?? '',
      stars: (data['stars'] as num).toInt(),
      comment: (data['comment'] as String?) ?? '',
      imageUrl: data['imageUrl'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
