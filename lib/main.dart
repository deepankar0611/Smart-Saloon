import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/barber/barber_dashboard_screen.dart';
import 'screens/superadmin/superadmin_dashboard_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Salon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF667eea),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/barber': (context) => const BarberDashboardScreen(),
        '/superadmin': (context) => const SuperAdminDashboardScreen(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  String? _currentUserRole;
  String? _currentUserId;
  bool _isLoadingRole = false;

  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Handle connection state
        if (snapshot.connectionState == ConnectionState.waiting) {
          print('AuthWrapper: Waiting for auth state...');
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
              ),
            ),
          );
        }
        
        // Handle authentication errors
        if (snapshot.hasError) {
          print('AuthWrapper: Auth error: ${snapshot.error}');
          return const LoginScreen();
        }
        
        // User is logged in
        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          
          print('AuthWrapper: User is logged in - UID: ${user.uid}');
          
          // Check if user has changed - if so, reset role and fetch new one
          if (_currentUserId != user.uid) {
            print('AuthWrapper: User changed from $_currentUserId to ${user.uid}');
            _currentUserId = user.uid;
            _currentUserRole = null; // Reset role to force refresh
            _isLoadingRole = true;
            _fetchUserRole(user.uid);
          }
          
          // Show loading while fetching role
          if (_isLoadingRole || _currentUserRole == null) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
                ),
              ),
            );
          }
          
          // Debug: Print the user role
          print('AuthWrapper: User Role: $_currentUserRole');
          print('AuthWrapper: User ID: $_currentUserId');
          print('AuthWrapper: Is Loading Role: $_isLoadingRole');
          
          // Route based on user role
          if (_currentUserRole == 'superadmin') {
            print('AuthWrapper: Routing to SuperAdminDashboardScreen');
            return const SuperAdminDashboardScreen();
          } else if (_currentUserRole == 'admin' || _currentUserRole == 'barber') {
            print('AuthWrapper: Routing to BarberDashboardScreen (Role: $_currentUserRole)');
            return const BarberDashboardScreen();
          } else {
            print('AuthWrapper: Routing to HomeScreen (User role: $_currentUserRole)');
            return const HomeScreen();
          }
        } else {
          // User is logged out - reset all state
          print('AuthWrapper: User is logged out - resetting state');
          print('AuthWrapper: Current state - UserID: $_currentUserId, Role: $_currentUserRole, Loading: $_isLoadingRole');
          
          // Reset state on logout to ensure clean state
          _currentUserId = null;
          _currentUserRole = null;
          _isLoadingRole = false;
          
          print('AuthWrapper: State reset completed - returning LoginScreen');
          return const LoginScreen();
        }
      },
    );
  }

  Future<void> _fetchUserRole(String uid) async {
    try {
      print('AuthWrapper: Fetching role for user: $uid');
      
      // Add timeout to prevent infinite loading
      final role = await _authService.getCurrentUserRole().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('AuthWrapper: Role fetch timeout - using default role');
          return 'customer';
        },
      );
      
      print('AuthWrapper: Fetched role: $role');
      
      // Double-check that the user hasn't changed while we were fetching
      if (mounted && _currentUserId == uid) {
        setState(() {
          _currentUserRole = role ?? 'customer'; // Default to customer role if null
          _isLoadingRole = false;
        });
        print('AuthWrapper: Role set to $_currentUserRole');
      } else {
        print('AuthWrapper: User changed during role fetch, ignoring result');
      }
    } catch (e) {
      print('AuthWrapper: Error fetching user role: $e');
      if (mounted && _currentUserId == uid) {
        setState(() {
          _currentUserRole = 'customer'; // Default to customer role on error
          _isLoadingRole = false;
        });
        print('AuthWrapper: Error fallback - Role set to $_currentUserRole');
      }
    }
  }
}
