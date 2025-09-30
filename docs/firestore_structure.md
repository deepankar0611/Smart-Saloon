# Smart Salon Firestore Database Structure

### 8. waitingList
```json
{
  "id": "string",
  "userId": "string (reference to users.uid)",
  "barberId": "string (reference to barbers.uid)",
  "serviceId": "string (reference to services.id)",
  "date": "string (YYYY-MM-DD)",
  "preferredStartTime": "string (HH:mm, optional)",
  "preferredEndTime": "string (HH:mm, optional)",
  "status": "waiting" | "offered" | "accepted" | "declined" | "expired",
  "offeredTimeSlotId": "string (reference to timeSlots.id, optional)",
  "offeredStartTime": "string (HH:mm, optional)",
  "offeredEndTime": "string (HH:mm, optional)",
  "offeredAt": "timestamp (optional)",
  "respondedAt": "timestamp (optional)",
  "notes": "string (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

## Collections

### 1. users
```json
{
  "uid": "string",
  "email": "string",
  "name": "string",
  "phone": "string",
  "userType": "user" | "barber" | "admin" | "superadmin",
  "isActive": boolean,
  "createdAt": timestamp,
  "updatedAt": timestamp,
  "profileImage": "string (optional)",
  "address": "string (optional)"
}
```

### 2. barbers
```json
{
  "uid": "string (reference to users.uid)",
  "name": "string",
  "email": "string",
  "phone": "string",
  "specialties": ["string"],
  "experience": "string",
  "rating": number,
  "totalBookings": number,
  "isAvailable": boolean,
  "profileImage": "string (optional)",
  "bio": "string (optional)",
  "createdAt": timestamp,
  "updatedAt": timestamp
}
```

### 3. services
```json
{
  "id": "string",
  "name": "string",
  "description": "string",
  "duration": number (minutes),
  "price": number,
  "category": "string",
  "isActive": boolean,
  "createdBy": "string (barber uid)",
  "createdAt": timestamp,
  "updatedAt": timestamp
}
```

### 4. timeSlots
```json
{
  "id": "string",
  "barberId": "string (reference to barbers.uid)",
  "date": "string (YYYY-MM-DD)",
  "startTime": "string (HH:mm)",
  "endTime": "string (HH:mm)",
  "maxBookings": number,
  "currentBookings": number,
  "isAvailable": boolean,
  "createdAt": timestamp,
  "updatedAt": timestamp
}
```

### 5. bookings
```json
{
  "id": "string",
  "userId": "string (reference to users.uid)",
  "barberId": "string (reference to barbers.uid)",
  "serviceId": "string (reference to services.id)",
  "timeSlotId": "string (reference to timeSlots.id)",
  "date": "string (YYYY-MM-DD)",
  "startTime": "string (HH:mm)",
  "endTime": "string (HH:mm)",
  "status": "pending" | "confirmed" | "completed" | "cancelled",
  "totalPrice": number,
  "notes": "string (optional)",
  "canReview": boolean, // true when service is completed and user hasn't reviewed yet
  "hasReview": boolean, // true when user has submitted a review
  "reassignmentRequested": boolean, // true when user requests slot reassignment
  "reassignmentReason": "string (optional)", // reason for reassignment request
  "reassignmentRequestedAt": "timestamp (optional)", // when reassignment was requested
  "reassignmentApproved": boolean, // true when barber approves reassignment
  "reassignedTo": "string (optional)", // user ID who got the reassigned slot
  "createdAt": timestamp,
  "updatedAt": timestamp,
  "confirmedAt": timestamp (optional),
  "completedAt": timestamp (optional),
  "cancelledAt": timestamp (optional)
}
```

### 6. reviews
```json
{
  "id": "string",
  "userId": "string (reference to users.uid)",
  "barberId": "string (reference to barbers.uid)",
  "bookingId": "string (reference to bookings.id)",
  "serviceId": "string (reference to services.id)",
  "rating": number (1-5),
  "comment": "string",
  "isAnonymous": boolean, // user can choose to review anonymously
  "createdAt": timestamp,
  "updatedAt": timestamp
}
```

### 7. analytics
```json
{
  "id": "string",
  "date": "string (YYYY-MM-DD)",
  "totalBookings": number,
  "totalRevenue": number,
  "totalUsers": number,
  "totalBarbers": number,
  "averageRating": number,
  "createdAt": timestamp
}
```

## Subcollections

### users/{uid}/bookings
- Contains user's booking history
- Same structure as main bookings collection

### barbers/{uid}/services
- Contains services offered by specific barber
- Same structure as main services collection

### barbers/{uid}/timeSlots
- Contains time slots for specific barber
- Same structure as main timeSlots collection

### barbers/{uid}/bookings
- Contains bookings for specific barber
- Same structure as main bookings collection

## Indexes Required

1. bookings: userId + createdAt (desc)
2. bookings: barberId + createdAt (desc)
3. bookings: date + status
4. timeSlots: barberId + date
5. services: createdBy + isActive
6. reviews: barberId + createdAt (desc)
7. waitingList: barberId + date + status
8. waitingList: userId + createdAt (desc)
