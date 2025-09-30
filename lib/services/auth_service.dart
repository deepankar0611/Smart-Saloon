import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      // Create user with email and password
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await result.user?.updateDisplayName(name);

      // Save user data to Firestore
      await _saveUserToFirestore(
        uid: result.user!.uid,
        email: email,
        name: name,
        phone: phone,
      );

      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      print('AuthService: Starting sign out process...');
      
      // Check if user is actually signed in
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        print('AuthService: No user to sign out');
        return;
      }
      
      print('AuthService: Signing out user: ${currentUser.uid}');
      await _auth.signOut();
      print('AuthService: User signed out successfully');
      
      // Verify sign out was successful
      final userAfterSignOut = _auth.currentUser;
      if (userAfterSignOut != null) {
        print('AuthService: Warning - user still exists after sign out');
        throw 'Sign out failed. User still authenticated.';
      }
      
      print('AuthService: Sign out verification successful');
    } catch (e) {
      print('AuthService: Error during sign out: $e');
      throw 'Error signing out. Please try again.';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Save user data to Firestore
  Future<void> _saveUserToFirestore({
    required String uid,
    required String email,
    required String name,
    required String phone,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'name': name,
        'phone': phone,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'userType': 'customer', // Default user type
      });
    } catch (e) {
      throw 'Error saving user data. Please try again.';
    }
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      print('Fetching user data for UID: $uid');
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      print('Document exists: ${doc.exists}');
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('Document data: $data');
        return data;
      } else {
        print('Document does not exist for UID: $uid');
        return null;
      }
    } catch (e) {
      print('Error fetching user data: $e');
      throw 'Error fetching user data. Please try again.';
    }
  }

  // Get current user's role
  Future<String?> getCurrentUserRole() async {
    final user = currentUser;
    if (user == null) {
      print('AuthService: No current user found');
      return null;
    }
    
    try {
      print('AuthService: Getting user data for UID: ${user.uid}');
      final userData = await getUserData(user.uid);
      print('AuthService: User data: $userData');
      final userType = userData?['userType'];
      print('AuthService: User type: $userType');
      return userType;
    } catch (e) {
      print('AuthService: Error getting user role: $e');
      return null;
    }
  }

  // Update user data in Firestore
  Future<void> updateUserData({
    required String uid,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        ...?data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error updating user data. Please try again.';
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
