import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/database_service.dart';
import '../../models/barber_model.dart';
import '../../models/service_model.dart';
import '../../models/time_slot_model.dart';
import '../../models/time_slot_request_model.dart';
import '../../models/booking_model.dart';

class TimeSlotRequestScreen extends StatefulWidget {
  final BarberModel? barber;
  final ServiceModel? service;
  final BookingModel? booking;

  const TimeSlotRequestScreen({
    super.key,
    this.barber,
    this.service,
    this.booking,
  });

  @override
  State<TimeSlotRequestScreen> createState() => _TimeSlotRequestScreenState();
}

class _TimeSlotRequestScreenState extends State<TimeSlotRequestScreen> {
  final _databaseService = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  
  List<TimeSlotModel> _availableTimeSlots = [];
  TimeSlotModel? _selectedTimeSlot;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.booking != null) {
      _selectedDate = DateTime.parse(widget.booking!.date);
    }
    _loadAvailableTimeSlots();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableTimeSlots() async {
    try {
      setState(() {
        _isLoading = true;
      });

      String barberId;
      String dateString;

      if (widget.booking != null) {
        // For existing booking, use the booking's barber and date
        barberId = widget.booking!.barberId;
        dateString = widget.booking!.date;
      } else {
        // For new requests, use the selected barber and current date
        barberId = widget.barber!.uid;
        dateString = _databaseService.getCurrentDate();
      }

      final timeSlots = await _databaseService.getAvailableTimeSlotsForRequest(
        barberId,
        dateString,
      );

      // Filter out the current booking's time slot if it's an existing booking
      List<TimeSlotModel> filteredTimeSlots = timeSlots;
      if (widget.booking != null) {
        filteredTimeSlots = timeSlots.where((slot) => slot.id != widget.booking!.timeSlotId).toList();
      }

      setState(() {
        _availableTimeSlots = filteredTimeSlots;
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

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null;
      });
      await _loadAvailableTimeSlots();
    }
  }

  Future<void> _submitRequest() async {
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a time slot'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw 'User not logged in';
      }

      final dateString = _databaseService.getCurrentDate();
      
      String barberId, serviceId, date;
      
      if (widget.booking != null) {
        // For existing booking, use booking's details
        barberId = widget.booking!.barberId;
        serviceId = widget.booking!.serviceId;
        date = widget.booking!.date;
      } else {
        // For new requests, use selected barber and service
        barberId = widget.barber!.uid;
        serviceId = widget.service!.id;
        date = dateString;
      }

      final request = TimeSlotRequestModel(
        id: _databaseService.generateId(),
        userId: user.uid,
        barberId: barberId,
        serviceId: serviceId,
        requestedTimeSlotId: _selectedTimeSlot!.id,
        date: date,
        startTime: _selectedTimeSlot!.startTime,
        endTime: _selectedTimeSlot!.endTime,
        reason: _reasonController.text.trim(),
      );

      await _databaseService.createTimeSlotRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Time slot request submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting request: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Time Slot'),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Barber and Service Info
                    _buildBarberServiceInfo(),
                    const SizedBox(height: 24),
                    
                    // Date Selection
                    _buildDateSelection(),
                    const SizedBox(height: 24),
                    
                    // Time Slot Selection
                    _buildTimeSlotSelection(),
                    const SizedBox(height: 24),
                    
                    // Reason Input
                    _buildReasonInput(),
                    const SizedBox(height: 32),
                    
                    // Submit Button
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBarberServiceInfo() {
    if (widget.booking != null) {
      // Show existing booking info
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Current Booking',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule, color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.booking!.startTime} - ${widget.booking!.endTime}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(DateTime.parse(widget.booking!.date)),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Requesting a different time slot for this booking',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Show barber and service info for new requests
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.green,
                    child: Text(
                      widget.barber!.name.isNotEmpty ? widget.barber!.name[0].toUpperCase() : 'B',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.barber!.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.barber!.email,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.content_cut, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.service!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '\$${widget.service!.price.toStringAsFixed(2)} - ${widget.service!.duration} min',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildDateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.booking != null ? 'Booking Date' : 'Select Date',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: widget.booking != null ? null : _selectDate,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: widget.booking != null ? Colors.grey[200]! : Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: widget.booking != null ? Colors.grey[50] : Colors.white,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today, 
                  color: widget.booking != null ? Colors.grey[400] : const Color(0xFF667eea),
                ),
                const SizedBox(width: 12),
                Text(
                  _formatDate(_selectedDate),
                  style: TextStyle(
                    fontSize: 16,
                    color: widget.booking != null ? Colors.grey[600] : Colors.black,
                  ),
                ),
                const Spacer(),
                if (widget.booking == null) const Icon(Icons.arrow_drop_down),
                if (widget.booking != null) 
                  const Icon(Icons.lock, color: Colors.grey, size: 16),
              ],
            ),
          ),
        ),
        if (widget.booking != null) ...[
          const SizedBox(height: 8),
          Text(
            'Date cannot be changed for existing bookings',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimeSlotSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Time Slots',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_availableTimeSlots.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.schedule, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  widget.booking != null 
                      ? 'No other time slots available for this date'
                      : 'No available time slots for this date',
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.booking != null 
                      ? 'All other time slots are fully booked'
                      : 'Try selecting a different date',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _availableTimeSlots.length,
            itemBuilder: (context, index) {
              final timeSlot = _availableTimeSlots[index];
              final isSelected = _selectedTimeSlot?.id == timeSlot.id;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTimeSlot = timeSlot;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF667eea) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF667eea) : Colors.grey[300]!,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        timeSlot.startTime,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${timeSlot.currentBookings}/${timeSlot.maxBookings}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildReasonInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reason for Request',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _reasonController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: widget.booking != null 
                ? 'Please explain why you need to change your current time slot...'
                : 'Please explain why you need this specific time slot...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please provide a reason for your request';
            }
            if (value.trim().length < 10) {
              return 'Please provide a more detailed reason (at least 10 characters)';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitRequest,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF667eea),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isSubmitting
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Submitting Request...'),
                ],
              )
            : Text(
                widget.booking != null ? 'Request Time Change' : 'Submit Request',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
