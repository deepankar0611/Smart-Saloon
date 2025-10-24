import 'package:cloud_firestore/cloud_firestore.dart';

enum TimeSlotRequestStatus {
  pending,
  approved,
  rejected,
  expired,
}

class TimeSlotRequestModel {
  final String id;
  final String userId;
  final String barberId;
  final String serviceId;
  final String requestedTimeSlotId;
  final String date; // YYYY-MM-DD format
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final String reason; // Why user needs this time slot
  final TimeSlotRequestStatus status;
  final String? barberNotes; // Barber's response notes
  final DateTime? respondedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TimeSlotRequestModel({
    required this.id,
    required this.userId,
    required this.barberId,
    required this.serviceId,
    required this.requestedTimeSlotId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.reason,
    this.status = TimeSlotRequestStatus.pending,
    this.barberNotes,
    this.respondedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory TimeSlotRequestModel.fromFirestore(Map<String, dynamic> data) {
    return TimeSlotRequestModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      barberId: data['barberId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      requestedTimeSlotId: data['requestedTimeSlotId'] ?? '',
      date: data['date'] ?? '',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
      reason: data['reason'] ?? '',
      status: _parseStatus(data['status']),
      barberNotes: data['barberNotes'],
      respondedAt: data['respondedAt']?.toDate(),
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  static TimeSlotRequestStatus _parseStatus(String? status) {
    switch (status) {
      case 'approved':
        return TimeSlotRequestStatus.approved;
      case 'rejected':
        return TimeSlotRequestStatus.rejected;
      case 'expired':
        return TimeSlotRequestStatus.expired;
      default:
        return TimeSlotRequestStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case TimeSlotRequestStatus.pending:
        return 'pending';
      case TimeSlotRequestStatus.approved:
        return 'approved';
      case TimeSlotRequestStatus.rejected:
        return 'rejected';
      case TimeSlotRequestStatus.expired:
        return 'expired';
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'barberId': barberId,
      'serviceId': serviceId,
      'requestedTimeSlotId': requestedTimeSlotId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'reason': reason,
      'status': statusString,
      'barberNotes': barberNotes,
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  TimeSlotRequestModel copyWith({
    String? id,
    String? userId,
    String? barberId,
    String? serviceId,
    String? requestedTimeSlotId,
    String? date,
    String? startTime,
    String? endTime,
    String? reason,
    TimeSlotRequestStatus? status,
    String? barberNotes,
    DateTime? respondedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimeSlotRequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      barberId: barberId ?? this.barberId,
      serviceId: serviceId ?? this.serviceId,
      requestedTimeSlotId: requestedTimeSlotId ?? this.requestedTimeSlotId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      barberNotes: barberNotes ?? this.barberNotes,
      respondedAt: respondedAt ?? this.respondedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'TimeSlotRequestModel(id: $id, date: $date, startTime: $startTime, status: $status)';
  }
}
