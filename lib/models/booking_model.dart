import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  pending,
  confirmed,
  completed,
  cancelled,
}

class BookingModel {
  final String id;
  final String userId;
  final String barberId;
  final String serviceId;
  final String timeSlotId;
  final String date; // YYYY-MM-DD format
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final BookingStatus status;
  final double totalPrice;
  final String? notes;
  final bool canReview;
  final bool hasReview;
  final bool? reassignmentRequested;
  final String? reassignmentReason;
  final DateTime? reassignmentRequestedAt;
  final bool? reassignmentApproved;
  final String? reassignedTo;
  final DateTime? rescheduledAt;
  final String? rescheduledBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.barberId,
    required this.serviceId,
    required this.timeSlotId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.status = BookingStatus.pending,
    required this.totalPrice,
    this.notes,
    this.canReview = false,
    this.hasReview = false,
    this.reassignmentRequested = false,
    this.reassignmentReason,
    this.reassignmentRequestedAt,
    this.reassignmentApproved = false,
    this.reassignedTo,
    this.rescheduledAt,
    this.rescheduledBy,
    this.createdAt,
    this.updatedAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
  });

  factory BookingModel.fromFirestore(Map<String, dynamic> data) {
    return BookingModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      barberId: data['barberId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      timeSlotId: data['timeSlotId'] ?? '',
      date: data['date'] ?? '',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
      status: _parseStatus(data['status']),
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      notes: data['notes'],
      canReview: data['canReview'] ?? false,
      hasReview: data['hasReview'] ?? false,
      reassignmentRequested: data['reassignmentRequested'] ?? false,
      reassignmentReason: data['reassignmentReason'],
      reassignmentRequestedAt: data['reassignmentRequestedAt']?.toDate(),
      reassignmentApproved: data['reassignmentApproved'] ?? false,
      reassignedTo: data['reassignedTo'],
      rescheduledAt: data['rescheduledAt']?.toDate(),
      rescheduledBy: data['rescheduledBy'],
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
      confirmedAt: data['confirmedAt']?.toDate(),
      completedAt: data['completedAt']?.toDate(),
      cancelledAt: data['cancelledAt']?.toDate(),
    );
  }

  static BookingStatus _parseStatus(String? status) {
    switch (status) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.confirmed:
        return 'confirmed';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'barberId': barberId,
      'serviceId': serviceId,
      'timeSlotId': timeSlotId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'status': statusString,
      'totalPrice': totalPrice,
      'notes': notes,
      'canReview': canReview,
      'hasReview': hasReview,
      'reassignmentRequested': reassignmentRequested,
      'reassignmentReason': reassignmentReason,
      'reassignmentRequestedAt': reassignmentRequestedAt != null ? Timestamp.fromDate(reassignmentRequestedAt!) : null,
      'reassignmentApproved': reassignmentApproved,
      'reassignedTo': reassignedTo,
      'rescheduledAt': rescheduledAt != null ? Timestamp.fromDate(rescheduledAt!) : null,
      'rescheduledBy': rescheduledBy,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancelledAt': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
    };
  }

  BookingModel copyWith({
    String? id,
    String? userId,
    String? barberId,
    String? serviceId,
    String? timeSlotId,
    String? date,
    String? startTime,
    String? endTime,
    BookingStatus? status,
    double? totalPrice,
    String? notes,
    bool? canReview,
    bool? hasReview,
    bool? reassignmentRequested,
    String? reassignmentReason,
    DateTime? reassignmentRequestedAt,
    bool? reassignmentApproved,
    String? reassignedTo,
    DateTime? rescheduledAt,
    String? rescheduledBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      barberId: barberId ?? this.barberId,
      serviceId: serviceId ?? this.serviceId,
      timeSlotId: timeSlotId ?? this.timeSlotId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      totalPrice: totalPrice ?? this.totalPrice,
      notes: notes ?? this.notes,
      canReview: canReview ?? this.canReview,
      hasReview: hasReview ?? this.hasReview,
      reassignmentRequested: reassignmentRequested ?? this.reassignmentRequested,
      reassignmentReason: reassignmentReason ?? this.reassignmentReason,
      reassignmentRequestedAt: reassignmentRequestedAt ?? this.reassignmentRequestedAt,
      reassignmentApproved: reassignmentApproved ?? this.reassignmentApproved,
      reassignedTo: reassignedTo ?? this.reassignedTo,
      rescheduledAt: rescheduledAt ?? this.rescheduledAt,
      rescheduledBy: rescheduledBy ?? this.rescheduledBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  @override
  String toString() {
    return 'BookingModel(id: $id, date: $date, startTime: $startTime, status: $status, totalPrice: $totalPrice)';
  }
}
