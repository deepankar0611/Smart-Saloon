import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/analytics_model.dart';
import '../../models/booking_model.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  final _databaseService = DatabaseService();
  List<AnalyticsModel> _analytics = [];
  List<BookingModel> _allBookings = [];
  bool _isLoading = true;
  String _selectedPeriod = '7'; // days
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final startDateString = '${_startDate.year.toString().padLeft(4, '0')}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}';
      final endDateString = '${_endDate.year.toString().padLeft(4, '0')}-${_endDate.month.toString().padLeft(2, '0')}-${_endDate.day.toString().padLeft(2, '0')}';

      final analytics = await _databaseService.getAnalytics(startDateString, endDateString);
      final allBookings = await _databaseService.getAllBookings();

      setState(() {
        _analytics = analytics;
        _allBookings = allBookings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading analytics: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _selectPeriod(String period) {
    setState(() {
      _selectedPeriod = period;
      final now = DateTime.now();
      
      switch (period) {
        case '7':
          _startDate = now.subtract(const Duration(days: 7));
          break;
        case '30':
          _startDate = now.subtract(const Duration(days: 30));
          break;
        case '90':
          _startDate = now.subtract(const Duration(days: 90));
          break;
        case 'custom':
          _selectCustomDateRange();
          return;
      }
      _endDate = now;
    });
    _loadAnalytics();
  }

  Future<void> _selectCustomDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadAnalytics();
    }
  }

  Map<String, dynamic> get _summaryStats {
    if (_analytics.isEmpty) {
      return {
        'totalBookings': 0,
        'totalRevenue': 0.0,
        'averageRating': 0.0,
        'totalUsers': 0,
        'totalBarbers': 0,
      };
    }

    int totalBookings = _analytics.fold(0, (sum, analytics) => sum + analytics.totalBookings);
    double totalRevenue = _analytics.fold(0.0, (sum, analytics) => sum + analytics.totalRevenue);
    double averageRating = _analytics.isNotEmpty 
        ? _analytics.fold(0.0, (sum, analytics) => sum + analytics.averageRating) / _analytics.length
        : 0.0;
    int totalUsers = _analytics.isNotEmpty ? _analytics.first.totalUsers : 0;
    int totalBarbers = _analytics.isNotEmpty ? _analytics.first.totalBarbers : 0;

    return {
      'totalBookings': totalBookings,
      'totalRevenue': totalRevenue,
      'averageRating': averageRating,
      'totalUsers': totalUsers,
      'totalBarbers': totalBarbers,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Selection
                  _buildPeriodSelector(),
                  const SizedBox(height: 24),

                  // Summary Stats
                  _buildSummaryStats(),
                  const SizedBox(height: 24),

                  // Recent Bookings
                  _buildRecentBookings(),
                  const SizedBox(height: 24),

                  // Daily Analytics Chart
                  _buildDailyAnalytics(),
                ],
              ),
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Period',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildPeriodChip('7', '7 Days'),
              const SizedBox(width: 8),
              _buildPeriodChip('30', '30 Days'),
              const SizedBox(width: 8),
              _buildPeriodChip('90', '90 Days'),
              const SizedBox(width: 8),
              _buildPeriodChip('custom', 'Custom'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodChip(String value, String label) {
    final isSelected = _selectedPeriod == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => _selectPeriod(value),
      selectedColor: const Color(0xFF1a1a2e).withOpacity(0.2),
      checkmarkColor: const Color(0xFF1a1a2e),
    );
  }

  Widget _buildSummaryStats() {
    final stats = _summaryStats;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Summary Statistics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Bookings',
                stats['totalBookings'].toString(),
                Icons.calendar_today,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Revenue',
                '\$${stats['totalRevenue'].toStringAsFixed(2)}',
                Icons.attach_money,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Users',
                stats['totalUsers'].toString(),
                Icons.people,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Barbers',
                stats['totalBarbers'].toString(),
                Icons.content_cut,
                Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: _buildStatCard(
            'Average Rating',
            stats['averageRating'].toStringAsFixed(1),
            Icons.star,
            Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentBookings() {
    final recentBookings = _allBookings.take(10).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Bookings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (recentBookings.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('No recent bookings'),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentBookings.length,
            itemBuilder: (context, index) {
              final booking = recentBookings[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(booking.status),
                    child: Icon(
                      _getStatusIcon(booking.status),
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  title: Text('${booking.date} - ${booking.startTime}'),
                  subtitle: Text('Service: ${booking.serviceId}'),
                  trailing: Text(
                    '\$${booking.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildDailyAnalytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Analytics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_analytics.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('No analytics data available'),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _analytics.length,
            itemBuilder: (context, index) {
              final analytics = _analytics[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(DateTime.parse(analytics.date)),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMiniStat('Bookings', analytics.totalBookings.toString(), Colors.blue),
                          ),
                          Expanded(
                            child: _buildMiniStat('Revenue', '\$${analytics.totalRevenue.toStringAsFixed(2)}', Colors.green),
                          ),
                          Expanded(
                            child: _buildMiniStat('Rating', analytics.averageRating.toStringAsFixed(1), Colors.amber),
                          ),
                        ],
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

  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.completed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.schedule;
      case BookingStatus.confirmed:
        return Icons.check;
      case BookingStatus.completed:
        return Icons.check_circle;
      case BookingStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
