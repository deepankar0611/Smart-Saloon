import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String userId;
  final String barberId;
  final String bookingId;
  final String serviceId;
  final int rating; // 1-5
  final String comment;
  final bool isAnonymous;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.barberId,
    required this.bookingId,
    required this.serviceId,
    required this.rating,
    required this.comment,
    this.isAnonymous = false,
    this.createdAt,
    this.updatedAt,
  });

  factory ReviewModel.fromFirestore(Map<String, dynamic> data) {
    return ReviewModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      barberId: data['barberId'] ?? '',
      bookingId: data['bookingId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      rating: data['rating'] ?? 0,
      comment: data['comment'] ?? '',
      isAnonymous: data['isAnonymous'] ?? false,
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'barberId': barberId,
      'bookingId': bookingId,
      'serviceId': serviceId,
      'rating': rating,
      'comment': comment,
      'isAnonymous': isAnonymous,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ReviewModel copyWith({
    String? id,
    String? userId,
    String? barberId,
    String? bookingId,
    String? serviceId,
    int? rating,
    String? comment,
    bool? isAnonymous,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      barberId: barberId ?? this.barberId,
      bookingId: bookingId ?? this.bookingId,
      serviceId: serviceId ?? this.serviceId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ReviewModel(id: $id, rating: $rating, comment: $comment)';
  }
}
