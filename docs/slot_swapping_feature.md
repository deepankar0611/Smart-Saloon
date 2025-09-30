# Slot Swapping Feature Implementation

## Overview

The slot swapping feature allows users who cannot attend their appointments to request slot reassignment, and enables barbers to offer those slots to users on the waiting list. This ensures better slot utilization and customer satisfaction.

## How It Works

### 1. User Requests Reassignment
- When a user cannot attend their appointment, they can request slot reassignment
- User provides a reason for the request
- Request is sent to the barber for approval

### 2. Barber Manages Requests
- Barber receives reassignment requests
- Barber can view request details and approve them
- When approved, the slot is offered to the next user in the waiting list

### 3. Waiting List System
- Users can join a waiting list when no slots are available
- Waiting list follows FIFO (First In, First Out) principle
- Users are notified when slots become available

### 4. Slot Acceptance
- Users receive notifications for offered slots
- Users can accept or decline the offered slot
- If accepted, a new booking is created automatically

## Database Structure

### New Collections

#### waitingList
```json
{
  "id": "string",
  "userId": "string",
  "barberId": "string",
  "serviceId": "string",
  "date": "string (YYYY-MM-DD)",
  "preferredStartTime": "string (HH:mm, optional)",
  "preferredEndTime": "string (HH:mm, optional)",
  "status": "waiting" | "offered" | "accepted" | "declined" | "expired",
  "offeredTimeSlotId": "string (optional)",
  "offeredStartTime": "string (HH:mm, optional)",
  "offeredEndTime": "string (HH:mm, optional)",
  "offeredAt": "timestamp (optional)",
  "respondedAt": "timestamp (optional)",
  "notes": "string (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Updated Collections

#### bookings
Added new fields for reassignment tracking:
- `reassignmentRequested`: boolean
- `reassignmentReason`: string (optional)
- `reassignmentRequestedAt`: timestamp (optional)
- `reassignmentApproved`: boolean
- `reassignedTo`: string (optional)

## API Methods

### DatabaseService Methods

#### Waiting List Operations
- `addToWaitingList(WaitingListModel waitingList)`: Add user to waiting list
- `getWaitingListByBarberAndDate(String barberId, String date)`: Get waiting list for barber and date
- `getWaitingListByUser(String userId)`: Get user's waiting list entries
- `updateWaitingListStatus(String waitingListId, WaitingListStatus status)`: Update waiting list status
- `removeFromWaitingList(String waitingListId)`: Remove from waiting list

#### Slot Swapping Operations
- `requestSlotReassignment(String bookingId, String reason)`: User requests slot reassignment
- `approveSlotReassignment(String bookingId, String newUserId)`: Barber approves reassignment
- `acceptOfferedSlot(String waitingListId)`: User accepts offered slot
- `declineOfferedSlot(String waitingListId)`: User declines offered slot
- `getBookingsWithReassignmentRequests(String barberId)`: Get reassignment requests for barber

## UI Screens

### User Screens
1. **SlotReassignmentScreen**: Users can request slot reassignment
2. **OfferedSlotsScreen**: Users can view and respond to offered slots
3. **JoinWaitingListScreen**: Users can join waiting list when no slots available

### Barber Screens
1. **ReassignmentRequestsScreen**: Barbers can manage reassignment requests

## Workflow

### Complete Flow Example

1. **User A** books a slot for 2:00 PM on Monday
2. **User A** realizes they can't make it and requests reassignment with reason "Emergency"
3. **Barber** receives the reassignment request
4. **Barber** approves the request
5. **User B** (first in waiting list) receives an offer for the 2:00 PM slot
6. **User B** accepts the offer
7. **User A's** booking is cancelled
8. **User B's** new booking is created automatically

### Waiting List Flow

1. **User C** wants to book but no slots available
2. **User C** joins waiting list for the desired date
3. When a slot becomes available, **User C** is offered the slot
4. **User C** can accept or decline
5. If accepted, booking is created; if declined, next person in queue is offered

## Benefits

1. **Better Slot Utilization**: Empty slots are filled quickly
2. **Customer Satisfaction**: Users get opportunities even when initially no slots available
3. **Flexibility**: Users can request changes when circumstances change
4. **Fair System**: First-come-first-served waiting list
5. **Automated Process**: Minimal manual intervention required

## Future Enhancements

1. **Push Notifications**: Real-time notifications for offered slots
2. **Time Limits**: Expire offered slots after certain time
3. **Priority System**: VIP customers get priority in waiting list
4. **Auto-approval**: Automatic approval for certain reassignment reasons
5. **Analytics**: Track reassignment patterns and optimize scheduling

## Usage Examples

### Adding User to Waiting List
```dart
final waitingList = WaitingListModel(
  id: databaseService.generateId(),
  userId: currentUserId,
  barberId: barberId,
  serviceId: serviceId,
  date: '2024-01-15',
  preferredStartTime: '09:00',
  preferredEndTime: '17:00',
  notes: 'Prefer morning slots if possible',
);

await databaseService.addToWaitingList(waitingList);
```

### Requesting Slot Reassignment
```dart
await databaseService.requestSlotReassignment(
  bookingId,
  'Family emergency - cannot attend',
);
```

### Approving Reassignment
```dart
await databaseService.approveSlotReassignment(bookingId, '');
```

### Accepting Offered Slot
```dart
await databaseService.acceptOfferedSlot(waitingListId);
```
