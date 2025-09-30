import 'package:cloud_firestore/cloud_firestore.dart';

enum WaitingListStatus {
  waiting,
  offered,
  accepted,
  declined,
  expired,
}

class WaitingListModel {
  final String id;
  final String userId;
  final String barberId;
  final String serviceId;
  final String date; // YYYY-MM-DD format
  final String preferredStartTime; // HH:mm format (optional)
  final String preferredEndTime; // HH:mm format (optional)
  final WaitingListStatus status;
  final String? offeredTimeSlotId; // When barber offers a slot
  final String? offeredStartTime; // HH:mm format
  final String? offeredEndTime; // HH:mm format
  final DateTime? offeredAt;
  final DateTime? respondedAt;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WaitingListModel({
    required this.id,
    required this.userId,
    required this.barberId,
    required this.serviceId,
    required this.date,
    this.preferredStartTime = '',
    this.preferredEndTime = '',
    this.status = WaitingListStatus.waiting,
    this.offeredTimeSlotId,
    this.offeredStartTime,
    this.offeredEndTime,
    this.offeredAt,
    this.respondedAt,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory WaitingListModel.fromFirestore(Map<String, dynamic> data) {
    return WaitingListModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      barberId: data['barberId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      date: data['date'] ?? '',
      preferredStartTime: data['preferredStartTime'] ?? '',
      preferredEndTime: data['preferredEndTime'] ?? '',
      status: _parseStatus(data['status']),
      offeredTimeSlotId: data['offeredTimeSlotId'],
      offeredStartTime: data['offeredStartTime'],
      offeredEndTime: data['offeredEndTime'],
      offeredAt: data['offeredAt']?.toDate(),
      respondedAt: data['respondedAt']?.toDate(),
      notes: data['notes'],
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  static WaitingListStatus _parseStatus(String? status) {
    switch (status) {
      case 'offered':
        return WaitingListStatus.offered;
      case 'accepted':
        return WaitingListStatus.accepted;
      case 'declined':
        return WaitingListStatus.declined;
      case 'expired':
        return WaitingListStatus.expired;
      default:
        return WaitingListStatus.waiting;
    }
  }

  String get statusString {
    switch (status) {
      case WaitingListStatus.waiting:
        return 'waiting';
      case WaitingListStatus.offered:
        return 'offered';
      case WaitingListStatus.accepted:
        return 'accepted';
      case WaitingListStatus.declined:
        return 'declined';
      case WaitingListStatus.expired:
        return 'expired';
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'barberId': barberId,
      'serviceId': serviceId,
      'date': date,
      'preferredStartTime': preferredStartTime,
      'preferredEndTime': preferredEndTime,
      'status': statusString,
      'offeredTimeSlotId': offeredTimeSlotId,
      'offeredStartTime': offeredStartTime,
      'offeredEndTime': offeredEndTime,
      'offeredAt': offeredAt != null ? Timestamp.fromDate(offeredAt!) : null,
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
      'notes': notes,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  WaitingListModel copyWith({
    String? id,
    String? userId,
    String? barberId,
    String? serviceId,
    String? date,
    String? preferredStartTime,
    String? preferredEndTime,
    WaitingListStatus? status,
    String? offeredTimeSlotId,
    String? offeredStartTime,
    String? offeredEndTime,
    DateTime? offeredAt,
    DateTime? respondedAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WaitingListModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      barberId: barberId ?? this.barberId,
      serviceId: serviceId ?? this.serviceId,
      date: date ?? this.date,
      preferredStartTime: preferredStartTime ?? this.preferredStartTime,
      preferredEndTime: preferredEndTime ?? this.preferredEndTime,
      status: status ?? this.status,
      offeredTimeSlotId: offeredTimeSlotId ?? this.offeredTimeSlotId,
      offeredStartTime: offeredStartTime ?? this.offeredStartTime,
      offeredEndTime: offeredEndTime ?? this.offeredEndTime,
      offeredAt: offeredAt ?? this.offeredAt,
      respondedAt: respondedAt ?? this.respondedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'WaitingListModel(id: $id, date: $date, status: $status, userId: $userId)';
  }
}
