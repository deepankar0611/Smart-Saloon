import 'package:cloud_firestore/cloud_firestore.dart';

class TimeSlotModel {
  final String id;
  final String barberId;
  final String date; // YYYY-MM-DD format
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final int maxBookings;
  final int currentBookings;
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TimeSlotModel({
    required this.id,
    required this.barberId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.maxBookings,
    this.currentBookings = 0,
    this.isAvailable = true,
    this.createdAt,
    this.updatedAt,
  });

  factory TimeSlotModel.fromFirestore(Map<String, dynamic> data) {
    return TimeSlotModel(
      id: data['id'] ?? '',
      barberId: data['barberId'] ?? '',
      date: data['date'] ?? '',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
      maxBookings: data['maxBookings'] ?? 1,
      currentBookings: data['currentBookings'] ?? 0,
      isAvailable: data['isAvailable'] ?? true,
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'barberId': barberId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'maxBookings': maxBookings,
      'currentBookings': currentBookings,
      'isAvailable': isAvailable,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  TimeSlotModel copyWith({
    String? id,
    String? barberId,
    String? date,
    String? startTime,
    String? endTime,
    int? maxBookings,
    int? currentBookings,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimeSlotModel(
      id: id ?? this.id,
      barberId: barberId ?? this.barberId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      maxBookings: maxBookings ?? this.maxBookings,
      currentBookings: currentBookings ?? this.currentBookings,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isFullyBooked => currentBookings >= maxBookings;
  bool get hasAvailableSlots => currentBookings < maxBookings;

  @override
  String toString() {
    return 'TimeSlotModel(id: $id, date: $date, startTime: $startTime, currentBookings: $currentBookings/$maxBookings)';
  }
}
