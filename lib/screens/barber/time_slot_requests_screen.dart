import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../models/time_slot_request_model.dart';
import '../../models/user_model.dart';
import '../../models/service_model.dart';

class TimeSlotRequestsScreen extends StatefulWidget {
  const TimeSlotRequestsScreen({super.key});

  @override
  State<TimeSlotRequestsScreen> createState() => _TimeSlotRequestsScreenState();
}

class _TimeSlotRequestsScreenState extends State<TimeSlotRequestsScreen> {
  final _databaseService = DatabaseService();
  final _authService = AuthService();
  List<TimeSlotRequestModel> _requests = [];
  List<Map<String, dynamic>> _userData = [];
  List<Map<String, dynamic>> _serviceData = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final requests = await _databaseService.getTimeSlotRequestsByBarber(user.uid);
      
      // Load user and service data
      final userIds = requests.map((r) => r.userId).toSet();
      final serviceIds = requests.map((r) => r.serviceId).toSet();
      
      List<Map<String, dynamic>> users = [];
      List<Map<String, dynamic>> services = [];
      
      for (String userId in userIds) {
        try {
          final userData = await _authService.getUserData(userId);
          if (userData != null) {
            users.add({'id': userId, ...userData});
          }
        } catch (e) {
          print('Error loading user $userId: $e');
        }
      }
      
      for (String serviceId in serviceIds) {
        try {
          final serviceData = await _databaseService.getServiceById(serviceId);
          if (serviceData != null) {
            services.add({'id': serviceId, ...serviceData.toFirestore()});
          }
        } catch (e) {
          print('Error loading service $serviceId: $e');
        }
      }

      setState(() {
        _requests = requests;
        _userData = users;
        _serviceData = services;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading requests: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<TimeSlotRequestModel> get _filteredRequests {
    if (_selectedFilter == 'all') return _requests;
    return _requests.where((request) {
      switch (_selectedFilter) {
        case 'pending':
          return request.status == TimeSlotRequestStatus.pending;
        case 'approved':
          return request.status == TimeSlotRequestStatus.approved;
        case 'rejected':
          return request.status == TimeSlotRequestStatus.rejected;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _updateRequestStatus(String requestId, TimeSlotRequestStatus status, {String? notes}) async {
    try {
      await _databaseService.updateTimeSlotRequestStatus(requestId, status, barberNotes: notes);
      _loadRequests();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == TimeSlotRequestStatus.approved 
                  ? 'Request approved and booking updated successfully!'
                  : 'Request rejected'
            ),
            backgroundColor: status == TimeSlotRequestStatus.approved ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating request: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Map<String, dynamic>? _getUserData(String userId) {
    try {
      return _userData.firstWhere((user) => user['id'] == userId);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic>? _getServiceData(String serviceId) {
    try {
      return _serviceData.firstWhere((service) => service['id'] == serviceId);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Slot Requests'),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'All'),
                  const SizedBox(width: 8),
                  _buildFilterChip('pending', 'Pending'),
                  const SizedBox(width: 8),
                  _buildFilterChip('approved', 'Approved'),
                  const SizedBox(width: 8),
                  _buildFilterChip('rejected', 'Rejected'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredRequests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.request_page_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No time slot requests',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredRequests.length,
                  itemBuilder: (context, index) {
                    final request = _filteredRequests[index];
                    return _buildRequestCard(request);
                  },
                ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      selectedColor: const Color(0xFF1a1a2e).withOpacity(0.2),
      checkmarkColor: const Color(0xFF1a1a2e),
    );
  }

  Widget _buildRequestCard(TimeSlotRequestModel request) {
    final userData = _getUserData(request.userId);
    final serviceData = _getServiceData(request.serviceId);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user info and status
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: _getStatusColor(request.status),
                  child: Text(
                    userData?['name']?.toString().isNotEmpty == true 
                        ? userData!['name'][0].toUpperCase() 
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData?['name'] ?? 'Unknown User',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        userData?['email'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(request.status),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Request details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16, color: Color(0xFF667eea)),
                      const SizedBox(width: 8),
                      Text(
                        '${request.startTime} - ${request.endTime}',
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
                      const Icon(Icons.calendar_today, size: 16, color: Color(0xFF667eea)),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(request.date),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  if (serviceData != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.content_cut, size: 16, color: Color(0xFF667eea)),
                        const SizedBox(width: 8),
                        Text(
                          serviceData['name'] ?? 'Unknown Service',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Reason
            if (request.reason.isNotEmpty) ...[
              const Text(
                'Reason:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                request.reason,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
            ],
            
            // Barber notes (if any)
            if (request.barberNotes != null && request.barberNotes!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.barberNotes!,
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            // Action buttons
            if (request.status == TimeSlotRequestStatus.pending) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showApproveDialog(request),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showRejectDialog(request),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(TimeSlotRequestStatus status) {
    Color color;
    String text;
    
    switch (status) {
      case TimeSlotRequestStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case TimeSlotRequestStatus.approved:
        color = Colors.green;
        text = 'Approved';
        break;
      case TimeSlotRequestStatus.rejected:
        color = Colors.red;
        text = 'Rejected';
        break;
      case TimeSlotRequestStatus.expired:
        color = Colors.grey;
        text = 'Expired';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(TimeSlotRequestStatus status) {
    switch (status) {
      case TimeSlotRequestStatus.pending:
        return Colors.orange;
      case TimeSlotRequestStatus.approved:
        return Colors.green;
      case TimeSlotRequestStatus.rejected:
        return Colors.red;
      case TimeSlotRequestStatus.expired:
        return Colors.grey;
    }
  }

  void _showApproveDialog(TimeSlotRequestModel request) {
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Approve this time slot request?'),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateRequestStatus(
                request.id, 
                TimeSlotRequestStatus.approved,
                notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(TimeSlotRequestModel request) {
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject this time slot request?'),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Reason for rejection (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateRequestStatus(
                request.id, 
                TimeSlotRequestStatus.rejected,
                notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
