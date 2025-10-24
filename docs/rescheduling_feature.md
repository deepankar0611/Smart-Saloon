# Rescheduling Feature Implementation

## Overview

The rescheduling feature allows barbers to manually reschedule customer bookings to different time slots, freeing up the original slot for others. This is different from the slot swapping feature, as it's initiated by the barber rather than the customer.

## How It Works

### 1. Barber Initiates Rescheduling
- Barber can reschedule any pending or confirmed booking
- Barber selects a new date and time slot
- System validates availability of the new slot

### 2. Automatic Slot Management
- Original time slot is freed up (currentBookings decreased)
- New time slot is occupied (currentBookings increased)
- Booking details are updated with new time information

### 3. Database Updates
- All booking collections are updated atomically
- Rescheduling history is tracked
- Time slot availability is maintained

## Database Structure

### Updated BookingModel Fields
```dart
final DateTime? rescheduledAt;    // When the booking was rescheduled
final String? rescheduledBy;       // Who rescheduled (barber/customer)
```

### Database Operations
- `rescheduleBooking()` - Main rescheduling method
- `getAvailableTimeSlotsForRescheduling()` - Get available slots
- `getTimeSlotById()` - Get specific time slot details
- `getReschedulableBookings()` - Get bookings that can be rescheduled

## UI Screens

### RescheduleBookingScreen
- **Purpose**: Barber interface for rescheduling bookings
- **Features**:
  - Current booking details display
  - Date picker for new date selection
  - Available time slots list
  - Time slot selection with availability info
  - Confirmation and cancellation options

### Updated BarberBookingsScreen
- **New Features**:
  - Reschedule button for pending/confirmed bookings
  - Integration with RescheduleBookingScreen
  - Success/error feedback

## Workflow

### Complete Rescheduling Flow

1. **Barber Views Bookings**
   - Opens BarberBookingsScreen
   - Sees list of pending/confirmed bookings
   - Clicks "Reschedule" button

2. **Select New Time Slot**
   - RescheduleBookingScreen opens
   - Barber selects new date (if different)
   - System shows available time slots
   - Barber selects new time slot

3. **System Validation**
   - Checks if new time slot is available
   - Validates booking constraints
   - Ensures no conflicts

4. **Database Updates**
   - Original time slot: `currentBookings -= 1`
   - New time slot: `currentBookings += 1`
   - Booking updated with new details
   - All collections updated atomically

5. **Confirmation**
   - Success message shown
   - Booking list refreshed
   - Original slot becomes available

## Key Features

### ✅ Atomic Operations
```dart
WriteBatch batch = _firestore.batch();
// Update original time slot
batch.update(originalTimeSlotRef, {...});
// Update new time slot  
batch.update(newTimeSlotRef, {...});
// Update booking
batch.update(mainBookingRef, updateData);
await batch.commit();
```

### ✅ Availability Validation
```dart
if (newTimeSlot.isFullyBooked) {
  throw 'New time slot is fully booked';
}
```

### ✅ Real-time Updates
- All booking collections updated
- User and barber subcollections synced
- Time slot availability maintained

### ✅ Rescheduling History
- `rescheduledAt` timestamp tracked
- `rescheduledBy` field identifies who rescheduled
- Audit trail maintained

## Benefits

1. **Flexible Scheduling** - Barbers can optimize their schedule
2. **Better Slot Utilization** - Freed slots can be used by others
3. **Customer Service** - Accommodate customer needs
4. **Operational Efficiency** - Manual override when needed
5. **Audit Trail** - Track all rescheduling activities

## Usage Examples

### Reschedule a Booking
```dart
await databaseService.rescheduleBooking(
  bookingId,
  newTimeSlotId,
  newDate,
  newStartTime,
  newEndTime,
);
```

### Get Available Time Slots
```dart
final availableSlots = await databaseService.getAvailableTimeSlotsForRescheduling(
  barberId,
  date,
);
```

### Check Reschedulable Bookings
```dart
final reschedulableBookings = await databaseService.getReschedulableBookings(barberId);
```

## UI Components

### Reschedule Button
```dart
OutlinedButton.icon(
  onPressed: () => _rescheduleBooking(booking),
  icon: Icon(Icons.schedule),
  label: Text('Reschedule'),
)
```

### Time Slot Selection
```dart
ListView.builder(
  itemCount: _availableTimeSlots.length,
  itemBuilder: (context, index) {
    final timeSlot = _availableTimeSlots[index];
    return TimeSlotCard(
      timeSlot: timeSlot,
      isSelected: _selectedTimeSlot?.id == timeSlot.id,
      onTap: () => _selectTimeSlot(timeSlot),
    );
  },
)
```

## Error Handling

### Common Error Scenarios
1. **Slot Not Available** - New time slot is fully booked
2. **Invalid Time Slot** - Time slot doesn't exist
3. **Booking Not Found** - Original booking doesn't exist
4. **Network Issues** - Connection problems during update

### Error Messages
- "New time slot is fully booked"
- "New time slot not found"
- "Booking not found"
- "Error rescheduling booking: [details]"

## Future Enhancements

1. **Bulk Rescheduling** - Reschedule multiple bookings at once
2. **Auto-suggestions** - Suggest optimal time slots
3. **Customer Notifications** - Notify customers of rescheduling
4. **Rescheduling Limits** - Set limits on how often bookings can be rescheduled
5. **Analytics** - Track rescheduling patterns and optimize scheduling

## Integration with Existing Features

### Slot Swapping vs Rescheduling
- **Slot Swapping**: Customer-initiated, requires approval
- **Rescheduling**: Barber-initiated, immediate execution

### Waiting List Integration
- Rescheduled slots become available for waiting list
- Automatic slot offering to waiting list users
- Seamless integration with existing waiting list system

## Testing Scenarios

### Test Cases
1. **Successful Rescheduling**
   - Valid booking, available time slot
   - All collections updated correctly
   - Time slot availability updated

2. **Error Handling**
   - Fully booked time slot
   - Invalid time slot ID
   - Network connectivity issues

3. **Edge Cases**
   - Rescheduling to same time slot
   - Rescheduling completed bookings
   - Concurrent rescheduling attempts

## Security Considerations

### Access Control
- Only barbers can reschedule bookings
- Role-based permissions enforced
- Audit trail for all rescheduling activities

### Data Integrity
- Atomic operations prevent partial updates
- Validation before database changes
- Rollback on failure scenarios
