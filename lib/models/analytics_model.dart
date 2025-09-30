import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsModel {
  final String id;
  final String date; // YYYY-MM-DD format
  final int totalBookings;
  final double totalRevenue;
  final int totalUsers;
  final int totalBarbers;
  final double averageRating;
  final DateTime? createdAt;

  AnalyticsModel({
    required this.id,
    required this.date,
    this.totalBookings = 0,
    this.totalRevenue = 0.0,
    this.totalUsers = 0,
    this.totalBarbers = 0,
    this.averageRating = 0.0,
    this.createdAt,
  });

  factory AnalyticsModel.fromFirestore(Map<String, dynamic> data) {
    return AnalyticsModel(
      id: data['id'] ?? '',
      date: data['date'] ?? '',
      totalBookings: data['totalBookings'] ?? 0,
      totalRevenue: (data['totalRevenue'] ?? 0.0).toDouble(),
      totalUsers: data['totalUsers'] ?? 0,
      totalBarbers: data['totalBarbers'] ?? 0,
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      createdAt: data['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'date': date,
      'totalBookings': totalBookings,
      'totalRevenue': totalRevenue,
      'totalUsers': totalUsers,
      'totalBarbers': totalBarbers,
      'averageRating': averageRating,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  AnalyticsModel copyWith({
    String? id,
    String? date,
    int? totalBookings,
    double? totalRevenue,
    int? totalUsers,
    int? totalBarbers,
    double? averageRating,
    DateTime? createdAt,
  }) {
    return AnalyticsModel(
      id: id ?? this.id,
      date: date ?? this.date,
      totalBookings: totalBookings ?? this.totalBookings,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalUsers: totalUsers ?? this.totalUsers,
      totalBarbers: totalBarbers ?? this.totalBarbers,
      averageRating: averageRating ?? this.averageRating,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'AnalyticsModel(date: $date, totalBookings: $totalBookings, totalRevenue: $totalRevenue)';
  }
}
