import 'package:cloud_firestore/cloud_firestore.dart';

class BarberModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final List<String> specialties;
  final String experience;
  final double rating;
  final int totalBookings;
  final bool isAvailable;
  final String? profileImage;
  final String? bio;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BarberModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.specialties,
    required this.experience,
    this.rating = 0.0,
    this.totalBookings = 0,
    this.isAvailable = true,
    this.profileImage,
    this.bio,
    this.createdAt,
    this.updatedAt,
  });

  factory BarberModel.fromFirestore(Map<String, dynamic> data) {
    return BarberModel(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      specialties: List<String>.from(data['specialties'] ?? []),
      experience: data['experience'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalBookings: data['totalBookings'] ?? 0,
      isAvailable: data['isAvailable'] ?? true,
      profileImage: data['profileImage'],
      bio: data['bio'],
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'specialties': specialties,
      'experience': experience,
      'rating': rating,
      'totalBookings': totalBookings,
      'isAvailable': isAvailable,
      'profileImage': profileImage,
      'bio': bio,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  BarberModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    List<String>? specialties,
    String? experience,
    double? rating,
    int? totalBookings,
    bool? isAvailable,
    String? profileImage,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BarberModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialties: specialties ?? this.specialties,
      experience: experience ?? this.experience,
      rating: rating ?? this.rating,
      totalBookings: totalBookings ?? this.totalBookings,
      isAvailable: isAvailable ?? this.isAvailable,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'BarberModel(uid: $uid, name: $name, email: $email, rating: $rating, isAvailable: $isAvailable)';
  }
}
