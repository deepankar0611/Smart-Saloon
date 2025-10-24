import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/barber_model.dart';
import '../models/service_model.dart';
import '../models/time_slot_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/analytics_model.dart';
import '../models/user_model.dart';
import '../models/waiting_list_model.dart';
import '../models/time_slot_request_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== BARBER OPERATIONS ====================

  // Create barber profile
  Future<void> createBarber(BarberModel barber) async {
    try {
      await _firestore.collection('barbers').doc(barber.uid).set(barber.toFirestore());
    } catch (e) {
      throw 'Error creating barber profile: $e';
    }
  }

  // Create barber profile with default values
  Future<void> createBarberWithDefaults({
    required String uid,
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final barber = BarberModel(
        uid: uid,
        name: name,
        email: email,
        phone: phone,
        specialties: ['Haircut', 'Beard Trim'],
        experience: 'Professional Barber',
        rating: 0.0,
        totalBookings: 0,
        isAvailable: true,
        bio: 'Professional barber ready to serve you!',
      );
      await _firestore.collection('barbers').doc(uid).set(barber.toFirestore());
    } catch (e) {
      throw 'Error creating barber profile: $e';
    }
  }

  // Get all barbers (for customers - only available barbers)
  Future<List<BarberModel>> getAllBarbers() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('barbers')
          .where('isAvailable', isEqualTo: true)
          .orderBy('rating', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BarberModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching barbers: $e';
    }
  }

  // Get all barbers for admin purposes (including unavailable ones)
  Future<List<BarberModel>> getAllBarbersForAdmin() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('barbers')
          .orderBy('rating', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BarberModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching barbers: $e';
    }
  }

  // Get barber by ID
  Future<BarberModel?> getBarberById(String barberId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('barbers').doc(barberId).get();
      if (doc.exists) {
        return BarberModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error fetching barber: $e';
    }
  }

  // Update barber
  Future<void> updateBarber(String barberId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('barbers').doc(barberId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error updating barber: $e';
    }
  }

  // ==================== SERVICE OPERATIONS ====================

  // Create service
  Future<void> createService(ServiceModel service) async {
    try {
      await _firestore.collection('services').doc(service.id).set(service.toFirestore());
    } catch (e) {
      throw 'Error creating service: $e';
    }
  }

  // Get services by barber
  Future<List<ServiceModel>> getServicesByBarber(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('services')
          .where('createdBy', isEqualTo: barberId)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      return snapshot.docs
          .map((doc) => ServiceModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching services: $e';
    }
  }

  // Get all services
  Future<List<ServiceModel>> getAllServices() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('services')
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      return snapshot.docs
          .map((doc) => ServiceModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching services: $e';
    }
  }

  // Get service by ID
  Future<ServiceModel?> getServiceById(String serviceId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('services').doc(serviceId).get();
      if (doc.exists) {
        return ServiceModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error fetching service: $e';
    }
  }

  // Update service
  Future<void> updateService(String serviceId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('services').doc(serviceId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error updating service: $e';
    }
  }

  // Delete service
  Future<void> deleteService(String serviceId) async {
    try {
      await _firestore.collection('services').doc(serviceId).delete();
    } catch (e) {
      throw 'Error deleting service: $e';
    }
  }

  // ==================== TIME SLOT OPERATIONS ====================

  // Create time slot
  Future<void> createTimeSlot(TimeSlotModel timeSlot) async {
    try {
      await _firestore.collection('timeSlots').doc(timeSlot.id).set(timeSlot.toFirestore());
    } catch (e) {
      throw 'Error creating time slot: $e';
    }
  }

  // Get time slots by barber and date
  Future<List<TimeSlotModel>> getTimeSlotsByBarberAndDate(String barberId, String date) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlots')
          .where('barberId', isEqualTo: barberId)
          .where('date', isEqualTo: date)
          .where('isAvailable', isEqualTo: true)
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching time slots: $e';
    }
  }

  // Get available time slots by barber and date
  Future<List<TimeSlotModel>> getAvailableTimeSlots(String barberId, String date) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlots')
          .where('barberId', isEqualTo: barberId)
          .where('date', isEqualTo: date)
          .where('isAvailable', isEqualTo: true)
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .where((slot) => slot.hasAvailableSlots)
          .toList();
    } catch (e) {
      throw 'Error fetching available time slots: $e';
    }
  }

  // Update time slot
  Future<void> updateTimeSlot(String timeSlotId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('timeSlots').doc(timeSlotId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error updating time slot: $e';
    }
  }

  // ==================== BOOKING OPERATIONS ====================

  // Create booking
  Future<void> createBooking(BookingModel booking) async {
    try {
      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Add booking
      DocumentReference bookingRef = _firestore.collection('bookings').doc(booking.id);
      batch.set(bookingRef, booking.toFirestore());

      // Update time slot current bookings
      DocumentReference timeSlotRef = _firestore.collection('timeSlots').doc(booking.timeSlotId);
      batch.update(timeSlotRef, {
        'currentBookings': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Add to user's booking history
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(booking.userId)
          .collection('bookings')
          .doc(booking.id);
      batch.set(userBookingRef, booking.toFirestore());

      // Add to barber's booking list
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(booking.barberId)
          .collection('bookings')
          .doc(booking.id);
      batch.set(barberBookingRef, booking.toFirestore());

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error creating booking: $e';
    }
  }

  // Get user bookings
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching user bookings: $e';
    }
  }

  // Get barber bookings
  Future<List<BookingModel>> getBarberBookings(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('barbers')
          .doc(barberId)
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching barber bookings: $e';
    }
  }

  // Get all bookings (for admin)
  Future<List<BookingModel>> getAllBookings() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching all bookings: $e';
    }
  }

  // Update booking status
  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    try {
      // Get booking details first to get userId and barberId
      DocumentSnapshot bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw 'Booking not found';
      }

      BookingModel booking = BookingModel.fromFirestore(bookingDoc.data() as Map<String, dynamic>);

      Map<String, dynamic> updateData = {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add specific timestamp and review flags based on status
      switch (status) {
        case BookingStatus.confirmed:
          updateData['confirmedAt'] = FieldValue.serverTimestamp();
          break;
        case BookingStatus.completed:
          updateData['completedAt'] = FieldValue.serverTimestamp();
          updateData['canReview'] = true; // User can now review
          break;
        case BookingStatus.cancelled:
          updateData['cancelledAt'] = FieldValue.serverTimestamp();
          break;
        default:
          break;
      }

      // Start a batch write to update all collections
      WriteBatch batch = _firestore.batch();

      // Update main bookings collection
      DocumentReference mainBookingRef = _firestore.collection('bookings').doc(bookingId);
      batch.update(mainBookingRef, updateData);

      // Update user's booking subcollection
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(booking.userId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(userBookingRef, updateData);

      // Update barber's booking subcollection
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(booking.barberId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(barberBookingRef, updateData);

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error updating booking status: $e';
    }
  }

  // Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      // Get booking details first
      DocumentSnapshot bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw 'Booking not found';
      }

      BookingModel booking = BookingModel.fromFirestore(bookingDoc.data() as Map<String, dynamic>);

      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Update booking status
      DocumentReference bookingRef = _firestore.collection('bookings').doc(bookingId);
      batch.update(bookingRef, {
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Decrease time slot current bookings
      DocumentReference timeSlotRef = _firestore.collection('timeSlots').doc(booking.timeSlotId);
      batch.update(timeSlotRef, {
        'currentBookings': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error cancelling booking: $e';
    }
  }

  // ==================== REVIEW OPERATIONS ====================

  // Create review
  Future<void> createReview(ReviewModel review) async {
    try {
      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Add review to main reviews collection
      DocumentReference reviewRef = _firestore.collection('reviews').doc(review.id);
      batch.set(reviewRef, review.toFirestore());

      // Update booking to mark as reviewed
      DocumentReference bookingRef = _firestore.collection('bookings').doc(review.bookingId);
      batch.update(bookingRef, {
        'hasReview': true,
        'canReview': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update user's booking subcollection
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(review.userId)
          .collection('bookings')
          .doc(review.bookingId);
      batch.update(userBookingRef, {
        'hasReview': true,
        'canReview': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update barber's booking subcollection
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(review.barberId)
          .collection('bookings')
          .doc(review.bookingId);
      batch.update(barberBookingRef, {
        'hasReview': true,
        'canReview': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update barber's rating
      await _updateBarberRating(review.barberId);

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error creating review: $e';
    }
  }

  // Get reviews by barber
  Future<List<ReviewModel>> getReviewsByBarber(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .where('barberId', isEqualTo: barberId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching reviews: $e';
    }
  }

  // Get reviews by user
  Future<List<ReviewModel>> getReviewsByUser(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching user reviews: $e';
    }
  }

  // Check if user has already reviewed a booking
  Future<bool> hasUserReviewedBooking(String bookingId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .where('bookingId', isEqualTo: bookingId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Error checking review status: $e';
    }
  }

  // Get all reviews (for super admin)
  Future<List<ReviewModel>> getAllReviews() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching all reviews: $e';
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error fetching user: $e';
    }
  }

  // Update barber rating based on all reviews
  Future<void> _updateBarberRating(String barberId) async {
    try {
      // Get all reviews for this barber
      QuerySnapshot reviewsSnapshot = await _firestore
          .collection('reviews')
          .where('barberId', isEqualTo: barberId)
          .get();

      if (reviewsSnapshot.docs.isEmpty) return;

      // Calculate average rating
      double totalRating = 0.0;
      int reviewCount = reviewsSnapshot.docs.length;

      for (var doc in reviewsSnapshot.docs) {
        ReviewModel review = ReviewModel.fromFirestore(doc.data() as Map<String, dynamic>);
        totalRating += review.rating;
      }

      double averageRating = totalRating / reviewCount;

      // Update barber's rating
      await _firestore.collection('barbers').doc(barberId).update({
        'rating': averageRating,
        'totalBookings': reviewCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating barber rating: $e');
      }
      // Don't throw error as this is a background operation
    }
  }

  // ==================== ANALYTICS OPERATIONS ====================

  // Get analytics for date range
  Future<List<AnalyticsModel>> getAnalytics(String startDate, String endDate) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('analytics')
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .orderBy('date')
          .get();

      return snapshot.docs
          .map((doc) => AnalyticsModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching analytics: $e';
    }
  }

  // Generate daily analytics
  Future<void> generateDailyAnalytics(String date) async {
    try {
      // Get all bookings for the date
      QuerySnapshot bookingsSnapshot = await _firestore
          .collection('bookings')
          .where('date', isEqualTo: date)
          .get();

      // Get total users
      QuerySnapshot usersSnapshot = await _firestore.collection('users').get();

      // Get total barbers
      QuerySnapshot barbersSnapshot = await _firestore.collection('barbers').get();

      // Calculate analytics
      int totalBookings = bookingsSnapshot.docs.length;
      double totalRevenue = 0.0;
      double totalRating = 0.0;
      int reviewCount = 0;

      for (var doc in bookingsSnapshot.docs) {
        BookingModel booking = BookingModel.fromFirestore(doc.data() as Map<String, dynamic>);
        totalRevenue += booking.totalPrice;
      }

      // Get average rating
      QuerySnapshot reviewsSnapshot = await _firestore.collection('reviews').get();
      for (var doc in reviewsSnapshot.docs) {
        ReviewModel review = ReviewModel.fromFirestore(doc.data() as Map<String, dynamic>);
        totalRating += review.rating;
        reviewCount++;
      }

      double averageRating = reviewCount > 0 ? totalRating / reviewCount : 0.0;

      // Create analytics document
      AnalyticsModel analytics = AnalyticsModel(
        id: date,
        date: date,
        totalBookings: totalBookings,
        totalRevenue: totalRevenue,
        totalUsers: usersSnapshot.docs.length,
        totalBarbers: barbersSnapshot.docs.length,
        averageRating: averageRating,
      );

      await _firestore.collection('analytics').doc(date).set(analytics.toFirestore());
    } catch (e) {
      throw 'Error generating analytics: $e';
    }
  }

  // ==================== WAITING LIST OPERATIONS ====================

  // Add user to waiting list
  Future<void> addToWaitingList(WaitingListModel waitingList) async {
    try {
      await _firestore.collection('waitingList').doc(waitingList.id).set(waitingList.toFirestore());
    } catch (e) {
      throw 'Error adding to waiting list: $e';
    }
  }

  // Get waiting list by barber and date
  Future<List<WaitingListModel>> getWaitingListByBarberAndDate(String barberId, String date) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('waitingList')
          .where('barberId', isEqualTo: barberId)
          .where('date', isEqualTo: date)
          .where('status', isEqualTo: 'waiting')
          .orderBy('createdAt')
          .get();

      return snapshot.docs
          .map((doc) => WaitingListModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching waiting list: $e';
    }
  }

  // Get waiting list by user
  Future<List<WaitingListModel>> getWaitingListByUser(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('waitingList')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WaitingListModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching user waiting list: $e';
    }
  }

  // Update waiting list status
  Future<void> updateWaitingListStatus(String waitingListId, WaitingListStatus status, {String? timeSlotId, String? startTime, String? endTime}) async {
    try {
      Map<String, dynamic> updateData = {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status == WaitingListStatus.offered) {
        updateData['offeredTimeSlotId'] = timeSlotId;
        updateData['offeredStartTime'] = startTime;
        updateData['offeredEndTime'] = endTime;
        updateData['offeredAt'] = FieldValue.serverTimestamp();
      } else if (status == WaitingListStatus.accepted || status == WaitingListStatus.declined) {
        updateData['respondedAt'] = FieldValue.serverTimestamp();
      }

      await _firestore.collection('waitingList').doc(waitingListId).update(updateData);
    } catch (e) {
      throw 'Error updating waiting list status: $e';
    }
  }

  // Remove from waiting list
  Future<void> removeFromWaitingList(String waitingListId) async {
    try {
      await _firestore.collection('waitingList').doc(waitingListId).delete();
    } catch (e) {
      throw 'Error removing from waiting list: $e';
    }
  }

  // ==================== SLOT SWAPPING OPERATIONS ====================

  // User requests cancellation and slot reassignment
  Future<void> requestSlotReassignment(String bookingId, String reason) async {
    try {
      // Get booking details
      DocumentSnapshot bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw 'Booking not found';
      }

      BookingModel booking = BookingModel.fromFirestore(bookingDoc.data() as Map<String, dynamic>);

      // Update booking with reassignment request
      await _firestore.collection('bookings').doc(bookingId).update({
        'reassignmentRequested': true,
        'reassignmentReason': reason,
        'reassignmentRequestedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update user's booking subcollection
      await _firestore
          .collection('users')
          .doc(booking.userId)
          .collection('bookings')
          .doc(bookingId)
          .update({
        'reassignmentRequested': true,
        'reassignmentReason': reason,
        'reassignmentRequestedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update barber's booking subcollection
      await _firestore
          .collection('barbers')
          .doc(booking.barberId)
          .collection('bookings')
          .doc(bookingId)
          .update({
        'reassignmentRequested': true,
        'reassignmentReason': reason,
        'reassignmentRequestedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error requesting slot reassignment: $e';
    }
  }

  // Barber approves slot reassignment and offers to next user
  Future<void> approveSlotReassignment(String bookingId, String newUserId) async {
    try {
      // Get booking details
      DocumentSnapshot bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw 'Booking not found';
      }

      BookingModel originalBooking = BookingModel.fromFirestore(bookingDoc.data() as Map<String, dynamic>);

      // Get the next user from waiting list
      List<WaitingListModel> waitingList = await getWaitingListByBarberAndDate(
        originalBooking.barberId,
        originalBooking.date,
      );

      if (waitingList.isEmpty) {
        throw 'No users in waiting list for this slot';
      }

      // Get the first user in waiting list (FIFO)
      WaitingListModel nextUser = waitingList.first;

      // Create new booking for the next user
      BookingModel newBooking = BookingModel(
        id: generateId(),
        userId: nextUser.userId,
        barberId: originalBooking.barberId,
        serviceId: originalBooking.serviceId,
        timeSlotId: originalBooking.timeSlotId,
        date: originalBooking.date,
        startTime: originalBooking.startTime,
        endTime: originalBooking.endTime,
        status: BookingStatus.pending,
        totalPrice: originalBooking.totalPrice,
        notes: 'Slot reassigned from previous booking',
        canReview: false,
        hasReview: false,
      );

      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Cancel original booking
      DocumentReference originalBookingRef = _firestore.collection('bookings').doc(bookingId);
      batch.update(originalBookingRef, {
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'reassignmentApproved': true,
        'reassignedTo': nextUser.userId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create new booking
      DocumentReference newBookingRef = _firestore.collection('bookings').doc(newBooking.id);
      batch.set(newBookingRef, newBooking.toFirestore());

      // Add new booking to user's booking history
      DocumentReference newUserBookingRef = _firestore
          .collection('users')
          .doc(newBooking.userId)
          .collection('bookings')
          .doc(newBooking.id);
      batch.set(newUserBookingRef, newBooking.toFirestore());

      // Add new booking to barber's booking list
      DocumentReference newBarberBookingRef = _firestore
          .collection('barbers')
          .doc(newBooking.barberId)
          .collection('bookings')
          .doc(newBooking.id);
      batch.set(newBarberBookingRef, newBooking.toFirestore());

      // Update waiting list status to offered
      DocumentReference waitingListRef = _firestore.collection('waitingList').doc(nextUser.id);
      batch.update(waitingListRef, {
        'status': 'offered',
        'offeredTimeSlotId': originalBooking.timeSlotId,
        'offeredStartTime': originalBooking.startTime,
        'offeredEndTime': originalBooking.endTime,
        'offeredAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error approving slot reassignment: $e';
    }
  }

  // User accepts offered slot
  Future<void> acceptOfferedSlot(String waitingListId) async {
    try {
      // Get waiting list entry
      DocumentSnapshot waitingListDoc = await _firestore.collection('waitingList').doc(waitingListId).get();
      if (!waitingListDoc.exists) {
        throw 'Waiting list entry not found';
      }

      WaitingListModel waitingList = WaitingListModel.fromFirestore(waitingListDoc.data() as Map<String, dynamic>);

      // Get service details
      ServiceModel? service = await getServiceById(waitingList.serviceId);
      if (service == null) {
        throw 'Service not found';
      }

      // Create booking for the offered slot
      BookingModel booking = BookingModel(
        id: generateId(),
        userId: waitingList.userId,
        barberId: waitingList.barberId,
        serviceId: waitingList.serviceId,
        timeSlotId: waitingList.offeredTimeSlotId!,
        date: waitingList.date,
        startTime: waitingList.offeredStartTime!,
        endTime: waitingList.offeredEndTime!,
        status: BookingStatus.pending,
        totalPrice: service.price,
        notes: 'Slot accepted from waiting list',
        canReview: false,
        hasReview: false,
      );

      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Create booking
      DocumentReference bookingRef = _firestore.collection('bookings').doc(booking.id);
      batch.set(bookingRef, booking.toFirestore());

      // Add to user's booking history
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(booking.userId)
          .collection('bookings')
          .doc(booking.id);
      batch.set(userBookingRef, booking.toFirestore());

      // Add to barber's booking list
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(booking.barberId)
          .collection('bookings')
          .doc(booking.id);
      batch.set(barberBookingRef, booking.toFirestore());

      // Update time slot current bookings
      DocumentReference timeSlotRef = _firestore.collection('timeSlots').doc(booking.timeSlotId);
      batch.update(timeSlotRef, {
        'currentBookings': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update waiting list status to accepted
      DocumentReference waitingListRef = _firestore.collection('waitingList').doc(waitingListId);
      batch.update(waitingListRef, {
        'status': 'accepted',
        'respondedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error accepting offered slot: $e';
    }
  }

  // User declines offered slot
  Future<void> declineOfferedSlot(String waitingListId) async {
    try {
      // Update waiting list status to declined
      await _firestore.collection('waitingList').doc(waitingListId).update({
        'status': 'declined',
        'respondedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error declining offered slot: $e';
    }
  }

  // Get bookings with reassignment requests (for barber)
  Future<List<BookingModel>> getBookingsWithReassignmentRequests(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('barberId', isEqualTo: barberId)
          .where('reassignmentRequested', isEqualTo: true)
          .where('reassignmentApproved', isEqualTo: false)
          .orderBy('reassignmentRequestedAt')
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching reassignment requests: $e';
    }
  }

  // ==================== UTILITY METHODS ====================

  // Generate unique ID
  String generateId() {
    return _firestore.collection('temp').doc().id;
  }

  // Get current date in YYYY-MM-DD format
  String getCurrentDate() {
    DateTime now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // Get date range for analytics
  List<String> getDateRange(int days) {
    List<String> dates = [];
    DateTime now = DateTime.now();
    
    for (int i = 0; i < days; i++) {
      DateTime date = now.subtract(Duration(days: i));
      String dateString = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      dates.add(dateString);
    }
    
    return dates.reversed.toList();
  }

  // ==================== RESCHEDULING OPERATIONS ====================

  // Reschedule booking to different time slot
  Future<void> rescheduleBooking(String bookingId, String newTimeSlotId, String newDate, String newStartTime, String newEndTime) async {
    try {
      // Get original booking details
      DocumentSnapshot bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw 'Booking not found';
      }

      BookingModel originalBooking = BookingModel.fromFirestore(bookingDoc.data() as Map<String, dynamic>);

      // Check if new time slot is available
      TimeSlotModel? newTimeSlot = await getTimeSlotById(newTimeSlotId);
      if (newTimeSlot == null) {
        throw 'New time slot not found';
      }

      if (newTimeSlot.isFullyBooked) {
        throw 'New time slot is fully booked';
      }

      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Update original time slot - decrease current bookings
      DocumentReference originalTimeSlotRef = _firestore.collection('timeSlots').doc(originalBooking.timeSlotId);
      batch.update(originalTimeSlotRef, {
        'currentBookings': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update new time slot - increase current bookings
      DocumentReference newTimeSlotRef = _firestore.collection('timeSlots').doc(newTimeSlotId);
      batch.update(newTimeSlotRef, {
        'currentBookings': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update booking with new details
      Map<String, dynamic> updateData = {
        'timeSlotId': newTimeSlotId,
        'date': newDate,
        'startTime': newStartTime,
        'endTime': newEndTime,
        'updatedAt': FieldValue.serverTimestamp(),
        'rescheduledAt': FieldValue.serverTimestamp(),
        'rescheduledBy': 'barber', // Track who rescheduled
      };

      // Update main bookings collection
      DocumentReference mainBookingRef = _firestore.collection('bookings').doc(bookingId);
      batch.update(mainBookingRef, updateData);

      // Update user's booking subcollection
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(originalBooking.userId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(userBookingRef, updateData);

      // Update barber's booking subcollection
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(originalBooking.barberId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(barberBookingRef, updateData);

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error rescheduling booking: $e';
    }
  }

  // Get available time slots for rescheduling
  Future<List<TimeSlotModel>> getAvailableTimeSlotsForRescheduling(String barberId, String date) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlots')
          .where('barberId', isEqualTo: barberId)
          .where('date', isEqualTo: date)
          .where('isAvailable', isEqualTo: true)
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .where((slot) => slot.hasAvailableSlots)
          .toList();
    } catch (e) {
      throw 'Error fetching available time slots for rescheduling: $e';
    }
  }

  // Get time slot by ID
  Future<TimeSlotModel?> getTimeSlotById(String timeSlotId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('timeSlots').doc(timeSlotId).get();
      if (doc.exists) {
        return TimeSlotModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error fetching time slot: $e';
    }
  }

  // Get bookings that can be rescheduled (pending or confirmed)
  Future<List<BookingModel>> getReschedulableBookings(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('barberId', isEqualTo: barberId)
          .where('status', whereIn: ['pending', 'confirmed'])
          .orderBy('date')
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching reschedulable bookings: $e';
    }
  }

  // ==================== TIME SLOT REQUEST OPERATIONS ====================

  // Create time slot request
  Future<void> createTimeSlotRequest(TimeSlotRequestModel request) async {
    try {
      await _firestore.collection('timeSlotRequests').doc(request.id).set(request.toFirestore());
    } catch (e) {
      throw 'Error creating time slot request: $e';
    }
  }

  // Get time slot requests by barber
  Future<List<TimeSlotRequestModel>> getTimeSlotRequestsByBarber(String barberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlotRequests')
          .where('barberId', isEqualTo: barberId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotRequestModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching time slot requests: $e';
    }
  }

  // Get time slot requests by user
  Future<List<TimeSlotRequestModel>> getTimeSlotRequestsByUser(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlotRequests')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotRequestModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Error fetching user time slot requests: $e';
    }
  }

  // Update time slot request status
  Future<void> updateTimeSlotRequestStatus(String requestId, TimeSlotRequestStatus status, {String? barberNotes}) async {
    try {
      // Get the request details first
      TimeSlotRequestModel? request = await getTimeSlotRequestById(requestId);
      if (request == null) {
        throw 'Time slot request not found';
      }

      Map<String, dynamic> updateData = {
        'status': status == TimeSlotRequestStatus.approved ? 'approved' : 
                 status == TimeSlotRequestStatus.rejected ? 'rejected' : 
                 status == TimeSlotRequestStatus.expired ? 'expired' : 'pending',
        'respondedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (barberNotes != null) {
        updateData['barberNotes'] = barberNotes;
      }

      // If approved, update the booking with new time slot
      if (status == TimeSlotRequestStatus.approved) {
        await _updateBookingWithNewTimeSlot(request);
      }

      await _firestore.collection('timeSlotRequests').doc(requestId).update(updateData);
    } catch (e) {
      throw 'Error updating time slot request status: $e';
    }
  }

  // Update booking with new time slot when request is approved
  Future<void> _updateBookingWithNewTimeSlot(TimeSlotRequestModel request) async {
    try {
      // Start a batch write for atomic operations
      WriteBatch batch = _firestore.batch();

      // Find the user's booking that matches this request
      QuerySnapshot userBookings = await _firestore
          .collection('users')
          .doc(request.userId)
          .collection('bookings')
          .where('barberId', isEqualTo: request.barberId)
          .where('serviceId', isEqualTo: request.serviceId)
          .where('date', isEqualTo: request.date)
          .get();

      if (userBookings.docs.isEmpty) {
        throw 'User booking not found';
      }

      DocumentSnapshot userBookingDoc = userBookings.docs.first;
      Map<String, dynamic> userBookingData = userBookingDoc.data() as Map<String, dynamic>;
      String originalTimeSlotId = userBookingData['timeSlotId'];
      String bookingId = userBookingDoc.id;

      // Update original time slot - decrease current bookings
      DocumentReference originalTimeSlotRef = _firestore.collection('timeSlots').doc(originalTimeSlotId);
      batch.update(originalTimeSlotRef, {
        'currentBookings': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update new time slot - increase current bookings
      DocumentReference newTimeSlotRef = _firestore.collection('timeSlots').doc(request.requestedTimeSlotId);
      batch.update(newTimeSlotRef, {
        'currentBookings': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update booking data
      Map<String, dynamic> bookingUpdateData = {
        'timeSlotId': request.requestedTimeSlotId,
        'startTime': request.startTime,
        'endTime': request.endTime,
        'updatedAt': FieldValue.serverTimestamp(),
        'rescheduledAt': FieldValue.serverTimestamp(),
        'rescheduledBy': 'barber',
      };

      // Update main bookings collection
      DocumentReference mainBookingRef = _firestore.collection('bookings').doc(bookingId);
      batch.update(mainBookingRef, bookingUpdateData);

      // Update user's booking subcollection
      DocumentReference userBookingRef = _firestore
          .collection('users')
          .doc(request.userId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(userBookingRef, bookingUpdateData);

      // Update barber's booking subcollection
      DocumentReference barberBookingRef = _firestore
          .collection('barbers')
          .doc(request.barberId)
          .collection('bookings')
          .doc(bookingId);
      batch.update(barberBookingRef, bookingUpdateData);

      // Commit the batch
      await batch.commit();
    } catch (e) {
      throw 'Error updating booking with new time slot: $e';
    }
  }

  // Get available time slots for a specific barber and date
  Future<List<TimeSlotModel>> getAvailableTimeSlotsForRequest(String barberId, String date) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('timeSlots')
          .where('barberId', isEqualTo: barberId)
          .where('date', isEqualTo: date)
          .where('isAvailable', isEqualTo: true)
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => TimeSlotModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .where((slot) => slot.hasAvailableSlots)
          .toList();
    } catch (e) {
      throw 'Error fetching available time slots for request: $e';
    }
  }

  // Get time slot request by ID
  Future<TimeSlotRequestModel?> getTimeSlotRequestById(String requestId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('timeSlotRequests').doc(requestId).get();
      if (doc.exists) {
        return TimeSlotRequestModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error fetching time slot request: $e';
    }
  }
}
