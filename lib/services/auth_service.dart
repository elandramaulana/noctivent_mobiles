// services/auth_service.dart (Improved Version)
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:noctivent_mobile/model/users_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static AuthService get instance => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable current user
  Rx<User?> firebaseUser = Rx<User?>(null);
  Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Loading states
  RxBool isLoading = false.obs;
  RxBool isInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      // Get current user if exists
      firebaseUser.value = _auth.currentUser;

      // Listen to auth state changes
      firebaseUser.bindStream(_auth.authStateChanges());

      // Check for saved session
      await _checkSavedSession();

      isInitialized.value = true;
      print('Auth Service fully initialized');
    } catch (e) {
      print('Error initializing auth: $e');
      isInitialized.value = true;
    }
  }

  // Method to handle initial routing (call this from main after GetMaterialApp is ready)
  Future<void> handleInitialRoute() async {
    // Wait for auth service to be initialized
    while (!isInitialized.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    final user = firebaseUser.value;
    if (user == null) {
      // User is not authenticated, go to login
      if (Get.currentRoute != '/login') {
        Get.offAllNamed('/login');
      }
    } else {
      // User is authenticated, load user data and go to home
      await _loadCurrentUserData(user.uid);
      if (Get.currentRoute != '/home') {
        Get.offAllNamed('/home');
      }
    }
  }

  Future<void> _checkSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUid = prefs.getString('user_uid');

      if (savedUid != null && _auth.currentUser != null) {
        await _loadCurrentUserData(savedUid);
      }
    } catch (e) {
      print('Error checking saved session: $e');
    }
  }

  Future<void> _loadCurrentUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        currentUser.value = UserModel.fromJson(doc.data()!);
        print('User data loaded successfully');
      }
    } catch (e) {
      print('Error loading current user: $e');
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      isLoading.value = true;

      // Create user with email and password
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user model
      final user = UserModel(
        uid: credential.user!.uid,
        email: email,
        name: name,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save user data to Firestore
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(user.toJson());

      // Save session
      await _saveSession(credential.user!.uid);

      // Update current user
      currentUser.value = user;

      Get.snackbar(
        'Success',
        'Registration successful!',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to home
      Get.offAllNamed('/home');
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        _getFirebaseErrorMessage(e.code),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Registration failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;

      // Sign in with email and password
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Load user data from Firestore
      await _loadCurrentUserData(credential.user!.uid);

      // Save session
      await _saveSession(credential.user!.uid);

      Get.snackbar(
        'Success',
        'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to home
      Get.offAllNamed('/home');
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        _getFirebaseErrorMessage(e.code),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Login failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      // Clear saved session
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_uid');

      // Sign out from Firebase
      await _auth.signOut();

      // Clear current user
      currentUser.value = null;

      Get.snackbar(
        'Success',
        'Logged out successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to login
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar(
        'Error',
        'Logout failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _saveSession(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_uid', uid);
    } catch (e) {
      print('Error saving session: $e');
    }
  }

  String _getFirebaseErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  // Helper methods
  bool get isLoggedIn => firebaseUser.value != null;
  User? get user => firebaseUser.value;
  String? get userId => firebaseUser.value?.uid;
}
