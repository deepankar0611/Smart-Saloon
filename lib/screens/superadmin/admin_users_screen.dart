import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/barber_model.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _databaseService = DatabaseService();
  final _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('users').get();
      List<Map<String, dynamic>> users = [];
      
      for (var doc in snapshot.docs) {
        users.add({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }
      
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading users: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredUsers {
    List<Map<String, dynamic>> filtered = _users;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((user) =>
          user['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user['email'].toString().toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // Filter by user type
    if (_selectedFilter != 'all') {
      filtered = filtered.where((user) => user['userType'] == _selectedFilter).toList();
    }

    return filtered;
  }

  Future<void> _updateUserRole(String userId, String newRole) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'userType': newRole,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // If upgrading to barber, create barber profile
      if (newRole == 'barber') {
        final userData = _users.firstWhere((u) => u['id'] == userId);
        await _databaseService.createBarberWithDefaults(
          uid: userId,
          name: userData['name'],
          email: userData['email'],
          phone: userData['phone'] ?? '',
        );
      }

      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User role updated to $newRole'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating user role: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleUserStatus(String userId, bool isActive) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': !isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isActive ? 'User deactivated' : 'User activated'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating user status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteUser(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text('Are you sure you want to delete this user? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestore.collection('users').doc(userId).delete();
        _loadUsers();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting user: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'All'),
                      const SizedBox(width: 8),
                      _buildFilterChip('customer', 'Users'),
                      const SizedBox(width: 8),
                      _buildFilterChip('barber', 'Barbers'),
                      const SizedBox(width: 8),
                      _buildFilterChip('admin', 'Admins'),
                      const SizedBox(width: 8),
                      _buildFilterChip('superadmin', 'Super Admins'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No users found',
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
                  itemCount: _filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return _buildUserCard(user);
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

  Widget _buildUserCard(Map<String, dynamic> user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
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
                  backgroundColor: _getRoleColor(user['userType']),
                  child: Text(
                    user['name']?.toString().isNotEmpty == true 
                        ? user['name'][0].toUpperCase() 
                        : 'U',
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
                        user['name'] ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildRoleChip(user['userType']),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: user['isActive'] == true ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user['isActive'] == true ? 'Active' : 'Inactive',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'upgrade_to_barber':
                        _updateUserRole(user['id'], 'barber');
                        break;
                      case 'upgrade_to_admin':
                        _updateUserRole(user['id'], 'admin');
                        break;
                      case 'downgrade_to_user':
                        _updateUserRole(user['id'], 'user');
                        break;
                      case 'toggle_status':
                        _toggleUserStatus(user['id'], user['isActive'] == true);
                        break;
                      case 'delete':
                        _deleteUser(user['id']);
                        break;
                    }
                  },
                  itemBuilder: (context) {
                    List<PopupMenuEntry<String>> items = [];

                    // Role management options
                    if (user['userType'] == 'customer') {
                      items.add(const PopupMenuItem(
                        value: 'upgrade_to_barber',
                        child: Row(
                          children: [
                            Icon(Icons.content_cut, size: 16),
                            SizedBox(width: 8),
                            Text('Upgrade to Barber'),
                          ],
                        ),
                      ));
                      items.add(const PopupMenuItem(
                        value: 'upgrade_to_admin',
                        child: Row(
                          children: [
                            Icon(Icons.admin_panel_settings, size: 16),
                            SizedBox(width: 8),
                            Text('Upgrade to Admin'),
                          ],
                        ),
                      ));
                    } else if (user['userType'] == 'barber') {
                      items.add(const PopupMenuItem(
                        value: 'upgrade_to_admin',
                        child: Row(
                          children: [
                            Icon(Icons.admin_panel_settings, size: 16),
                            SizedBox(width: 8),
                            Text('Upgrade to Admin'),
                          ],
                        ),
                      ));
                      items.add(const PopupMenuItem(
                        value: 'downgrade_to_user',
                        child: Row(
                          children: [
                            Icon(Icons.person, size: 16),
                            SizedBox(width: 8),
                            Text('Downgrade to User'),
                          ],
                        ),
                      ));
                    } else if (user['userType'] == 'admin') {
                      items.add(const PopupMenuItem(
                        value: 'downgrade_to_user',
                        child: Row(
                          children: [
                            Icon(Icons.person, size: 16),
                            SizedBox(width: 8),
                            Text('Downgrade to User'),
                          ],
                        ),
                      ));
                    }

                    // Status toggle
                    items.add(PopupMenuItem(
                      value: 'toggle_status',
                      child: Row(
                        children: [
                          Icon(
                            user['isActive'] == true ? Icons.pause : Icons.play_arrow,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(user['isActive'] == true ? 'Deactivate' : 'Activate'),
                        ],
                      ),
                    ));

                    // Delete option (not for superadmin)
                    if (user['userType'] != 'superadmin') {
                      items.add(const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ));
                    }

                    return items;
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChip(String userType) {
    Color color;
    String text;
    
    switch (userType) {
      case 'superadmin':
        color = Colors.amber;
        text = 'Super Admin';
        break;
      case 'admin':
        color = Colors.blue;
        text = 'Admin';
        break;
      case 'barber':
        color = Colors.green;
        text = 'Barber';
        break;
      case 'customer':
        color = Colors.grey;
        text = 'User';
        break;
      default:
        color = Colors.grey;
        text = 'User';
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

  Color _getRoleColor(String userType) {
    switch (userType) {
      case 'superadmin':
        return Colors.amber;
      case 'admin':
        return Colors.blue;
      case 'barber':
        return Colors.green;
      case 'customer':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
