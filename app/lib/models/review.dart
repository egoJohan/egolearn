import 'package:cloud_firestore/cloud_firestore.dart';

/// Review model representing a course rating and review.
class Review {
  final String id;
  final String userId;
  final int rating;
  final String? text;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Review({
    required this.id,
    required this.userId,
    required this.rating,
    this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a Review from a Firestore document.
  factory Review.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Review(
      id: doc.id,
      userId: data['userId'] as String,
      rating: data['rating'] as int,
      text: data['text'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Converts this Review to a Firestore document map.
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'rating': rating,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Creates a new Review.
  factory Review.create({
    required String userId,
    required int rating,
    String? text,
  }) {
    final now = DateTime.now();
    return Review(
      id: '', // Will be set by Firestore
      userId: userId,
      rating: rating,
      text: text,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Creates a copy with optional field updates.
  Review copyWith({
    int? rating,
    String? text,
  }) {
    return Review(
      id: id,
      userId: userId,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
