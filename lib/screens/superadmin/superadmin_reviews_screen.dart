import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/review_model.dart';
import '../../models/user_model.dart';
import '../../models/barber_model.dart';
import '../../models/service_model.dart';

class SuperAdminReviewsScreen extends StatefulWidget {
  const SuperAdminReviewsScreen({super.key});

  @override
  State<SuperAdminReviewsScreen> createState() => _SuperAdminReviewsScreenState();
}

class _SuperAdminReviewsScreenState extends State<SuperAdminReviewsScreen> {
  final _databaseService = DatabaseService();
  List<ReviewModel> _reviews = [];
  List<UserModel> _users = [];
  List<BarberModel> _barbers = [];
  List<ServiceModel> _services = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _selectedBarber = 'all';
  double _averageRating = 0.0;
  int _totalReviews = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Get all reviews
      final reviews = await _databaseService.getAllReviews();
      final barbers = await _databaseService.getAllBarbersForAdmin();
      
      // Get unique user IDs and service IDs from reviews
      final userIds = reviews.map((r) => r.userId).toSet().toList();
      final serviceIds = reviews.map((r) => r.serviceId).toSet().toList();
      
      final users = <UserModel>[];
      final services = <ServiceModel>[];
      
      // Fetch user data for each unique user
      for (final userId in userIds) {
        try {
          final userData = await _databaseService.getUserById(userId);
          if (userData != null) {
            users.add(userData);
          }
        } catch (e) {
          print('Error fetching user $userId: $e');
        }
      }
      
      // Fetch service data for each unique service
      for (final serviceId in serviceIds) {
        try {
          final serviceData = await _databaseService.getServiceById(serviceId);
          if (serviceData != null) {
            services.add(serviceData);
          }
        } catch (e) {
          print('Error fetching service $serviceId: $e');
        }
      }
      
      // Calculate average rating
      double totalRating = 0.0;
      for (final review in reviews) {
        totalRating += review.rating;
      }
      final averageRating = reviews.isNotEmpty ? totalRating / reviews.length : 0.0;
      
      setState(() {
        _reviews = reviews;
        _users = users;
        _barbers = barbers;
        _services = services;
        _averageRating = averageRating;
        _totalReviews = reviews.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading reviews: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<ReviewModel> get _filteredReviews {
    List<ReviewModel> filtered = _reviews;
    
    // Filter by rating
    if (_selectedFilter != 'all') {
      final rating = int.tryParse(_selectedFilter);
      if (rating != null) {
        filtered = filtered.where((r) => r.rating == rating).toList();
      }
    }
    
    // Filter by barber
    if (_selectedBarber != 'all') {
      filtered = filtered.where((r) => r.barberId == _selectedBarber).toList();
    }
    
    return filtered;
  }

  UserModel? _getUserById(String userId) {
    try {
      return _users.firstWhere((u) => u.uid == userId);
    } catch (e) {
      return null;
    }
  }

  BarberModel? _getBarberById(String barberId) {
    try {
      return _barbers.firstWhere((b) => b.uid == barberId);
    } catch (e) {
      return null;
    }
  }

  ServiceModel? _getServiceById(String serviceId) {
    try {
      return _services.firstWhere((s) => s.id == serviceId);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Reviews'),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Rating Summary Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2C3E50), Color(0xFF34495E)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Average Rating
                          Column(
                            children: [
                              Text(
                                _averageRating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: List.generate(5, (index) {
                                  return Icon(
                                    index < _averageRating ? Icons.star : Icons.star_border,
                                    color: Colors.amber,
                                    size: 20,
                                  );
                                }),
                              ),
                              const Text(
                                'Average Rating',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: Colors.white30,
                          ),
                          // Total Reviews
                          Column(
                            children: [
                              Text(
                                _totalReviews.toString(),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Total Reviews',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Filter Section
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Rating Filter
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('all', 'All Ratings'),
                            const SizedBox(width: 8),
                            _buildFilterChip('5', '5 Stars'),
                            const SizedBox(width: 8),
                            _buildFilterChip('4', '4 Stars'),
                            const SizedBox(width: 8),
                            _buildFilterChip('3', '3 Stars'),
                            const SizedBox(width: 8),
                            _buildFilterChip('2', '2 Stars'),
                            const SizedBox(width: 8),
                            _buildFilterChip('1', '1 Star'),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Barber Filter
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildBarberFilterChip('all', 'All Barbers'),
                            const SizedBox(width: 8),
                            ..._barbers.map((barber) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _buildBarberFilterChip(barber.uid, barber.name),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Reviews List
                Expanded(
                  child: _filteredReviews.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.reviews_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No reviews found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Reviews will appear here when customers rate services',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredReviews.length,
                            itemBuilder: (context, index) {
                              final review = _filteredReviews[index];
                              return _buildReviewCard(review);
                            },
                          ),
                        ),
                ),
              ],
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
      selectedColor: const Color(0xFF2C3E50).withOpacity(0.2),
      checkmarkColor: const Color(0xFF2C3E50),
    );
  }

  Widget _buildBarberFilterChip(String value, String label) {
    final isSelected = _selectedBarber == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedBarber = value;
        });
      },
      selectedColor: const Color(0xFF2C3E50).withOpacity(0.2),
      checkmarkColor: const Color(0xFF2C3E50),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    final user = _getUserById(review.userId);
    final barber = _getBarberById(review.barberId);
    final service = _getServiceById(review.serviceId);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                // User Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF2C3E50),
                  child: Text(
                    user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // User Info and Rating
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.isAnonymous ? 'Anonymous' : (user?.name ?? 'Unknown User'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Star Rating
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < review.rating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 16,
                              );
                            }),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${review.rating}/5',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Date
                Text(
                  _formatDate(review.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Barber and Service Info
            Row(
              children: [
                // Barber Info
                if (barber != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person, size: 12, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(
                          barber.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                
                // Service Info
                if (service != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C3E50).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.content_cut, size: 12, color: Color(0xFF2C3E50)),
                        const SizedBox(width: 4),
                        Text(
                          service.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Comment
            if (review.comment.isNotEmpty) ...[
              Text(
                review.comment,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ] else ...[
              Text(
                'No comment provided',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
