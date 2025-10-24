import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/time_slot_model.dart';
import '../../services/database_service.dart';

class RescheduleBookingScreen extends StatefulWidget {
  final BookingModel booking;

  const RescheduleBookingScreen({Key? key, required this.booking}) : super(key: key);

  @override
  State<RescheduleBookingScreen> createState() => _RescheduleBookingScreenState();
}

class _RescheduleBookingScreenState extends State<RescheduleBookingScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<TimeSlotModel> _availableTimeSlots = [];
  TimeSlotModel? _selectedTimeSlot;
  String _selectedDate = '';
  bool _isLoading = true;
  bool _isRescheduling = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.booking.date;
    _loadAvailableTimeSlots();
  }

  Future<void> _loadAvailableTimeSlots() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final timeSlots = await _databaseService.getAvailableTimeSlotsForRescheduling(
        widget.booking.barberId,
        _selectedDate,
      );
      
      setState(() {
        _availableTimeSlots = timeSlots;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading time slots: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rescheduleBooking() async {
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a new time slot'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isRescheduling = true;
    });

    try {
      await _databaseService.rescheduleBooking(
        widget.booking.id,
        _selectedTimeSlot!.id,
        _selectedDate,
        _selectedTimeSlot!.startTime,
        _selectedTimeSlot!.endTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking rescheduled successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error rescheduling booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRescheduling = false;
        });
      }
    }
  }

  Future<void> _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_selectedDate),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      final newDate = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      if (newDate != _selectedDate) {
        setState(() {
          _selectedDate = newDate;
          _selectedTimeSlot = null;
        });
        _loadAvailableTimeSlots();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reschedule Booking'),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current booking details
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Booking',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow('Date', _formatDate(widget.booking.date)),
                    _buildDetailRow('Time', '${widget.booking.startTime} - ${widget.booking.endTime}'),
                    _buildDetailRow('Status', widget.booking.status.name.toUpperCase()),
                    _buildDetailRow('Price', '\$${widget.booking.totalPrice.toStringAsFixed(2)}'),
                    if (widget.booking.notes != null && widget.booking.notes!.isNotEmpty)
                      _buildDetailRow('Notes', widget.booking.notes!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Date selection
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select New Date',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _showDatePicker,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Color(0xFF2C3E50)),
                            const SizedBox(width: 12),
                            Text(
                              _formatDate(_selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Time slot selection
            Expanded(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select New Time Slot',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_availableTimeSlots.isEmpty)
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No available time slots',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try selecting a different date',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: _availableTimeSlots.length,
                            itemBuilder: (context, index) {
                              final timeSlot = _availableTimeSlots[index];
                              final isSelected = _selectedTimeSlot?.id == timeSlot.id;
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                elevation: isSelected ? 4 : 1,
                                color: isSelected ? const Color(0xFF2C3E50).withOpacity(0.1) : null,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.schedule,
                                    color: isSelected ? const Color(0xFF2C3E50) : Colors.grey,
                                  ),
                                  title: Text(
                                    '${timeSlot.startTime} - ${timeSlot.endTime}',
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? const Color(0xFF2C3E50) : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Available: ${timeSlot.maxBookings - timeSlot.currentBookings}/${timeSlot.maxBookings}',
                                    style: TextStyle(
                                      color: isSelected ? const Color(0xFF2C3E50) : Colors.grey[600],
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(Icons.check_circle, color: Color(0xFF2C3E50))
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedTimeSlot = timeSlot;
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isRescheduling ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xFF2C3E50)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isRescheduling ? null : _rescheduleBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C3E50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isRescheduling
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Reschedule'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length == 3) {
        final year = parts[0];
        final month = parts[1];
        final day = parts[2];
        return '$day/$month/$year';
      }
    } catch (e) {
      // Handle parsing error
    }
    return dateString;
  }
}
