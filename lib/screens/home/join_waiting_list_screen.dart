import 'package:flutter/material.dart';
import '../../models/waiting_list_model.dart';
import '../../models/service_model.dart';
import '../../services/database_service.dart';

class JoinWaitingListScreen extends StatefulWidget {
  final String barberId;
  final String serviceId;
  final String date;

  const JoinWaitingListScreen({
    Key? key,
    required this.barberId,
    required this.serviceId,
    required this.date,
  }) : super(key: key);

  @override
  State<JoinWaitingListScreen> createState() => _JoinWaitingListScreenState();
}

class _JoinWaitingListScreenState extends State<JoinWaitingListScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final TextEditingController _preferredStartTimeController = TextEditingController();
  final TextEditingController _preferredEndTimeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  ServiceModel? _service;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadServiceDetails();
  }

  @override
  void dispose() {
    _preferredStartTimeController.dispose();
    _preferredEndTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadServiceDetails() async {
    try {
      final service = await _databaseService.getServiceById(widget.serviceId);
      setState(() {
        _service = service;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading service details: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _joinWaitingList() async {
    if (_service == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service details not available')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final waitingList = WaitingListModel(
        id: _databaseService.generateId(),
        userId: 'current_user_id', // This should come from auth service
        barberId: widget.barberId,
        serviceId: widget.serviceId,
        date: widget.date,
        preferredStartTime: _preferredStartTimeController.text.trim(),
        preferredEndTime: _preferredEndTimeController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      await _databaseService.addToWaitingList(waitingList);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully joined waiting list! You will be notified when slots become available.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error joining waiting list: $e'),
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
        title: const Text('Join Waiting List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service details card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Service Details',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow('Service', _service?.name ?? 'N/A'),
                          _buildDetailRow('Date', widget.date),
                          _buildDetailRow('Price', '\$${_service?.price.toStringAsFixed(2) ?? 'N/A'}'),
                          _buildDetailRow('Duration', '${_service?.duration ?? 0} minutes'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Waiting list form
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Waiting List Preferences',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Preferred Time Range (Optional):',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _preferredStartTimeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Start Time',
                                    hintText: '09:00',
                                    border: OutlineInputBorder(),
                                    helperText: 'Format: HH:mm',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextField(
                                  controller: _preferredEndTimeController,
                                  decoration: const InputDecoration(
                                    labelText: 'End Time',
                                    hintText: '17:00',
                                    border: OutlineInputBorder(),
                                    helperText: 'Format: HH:mm',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Additional Notes (Optional)',
                              hintText: 'Any special requirements or preferences...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'How it works:',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  '• You will be added to the waiting list for this date\n'
                                  '• When a slot becomes available, you will be notified\n'
                                  '• You can accept or decline the offered slot\n'
                                  '• Slots are offered on a first-come, first-served basis',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.blue),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _joinWaitingList,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text('Join Waiting List'),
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
}
