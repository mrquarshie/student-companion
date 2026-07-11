import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  AppUser? _currentUser;
  bool _isLoading = true; // start true so splash waits for auth state
  String? _errorMessage;

  // Listen to Firebase Auth state changes to survive app restarts/background
  StreamSubscription<User?>? _authStateSub;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    // Immediately start listening to Firebase Auth state — this fires once
    // on startup with the cached credential (if any), restoring the session
    // without requiring the user to log in again.
    _authStateSub = FirebaseAuth.instance.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      // No Firebase user — ensure local state is cleared
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    // Firebase has a valid session — reload user profile from Firestore
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _firestoreService.getUser(firebaseUser.uid);
      if (user != null) {
        _currentUser = user;

        // Refresh FCM token in the background
        final token = await _notificationService.getToken();
        if (token != null && token != user.fcmToken) {
          await _firestoreService.updateFcmToken(user.uid, token);
          _currentUser = _currentUser!.copyWith(fcmToken: token);
        }

        // Re-subscribe to course topics
        if (user.courses.isNotEmpty) {
          await _notificationService.subscribeToAllCourses(user.courses);
        }
      } else {
        // Auth record exists but no Firestore doc (edge case)
        _currentUser = null;
      }
    } catch (e) {
      debugPrint('AuthProvider: failed to reload user from Firestore: $e');
      _currentUser = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Sign in with Firebase Auth and load user profile from Firestore.
  Future<bool> login(String email, String password, UserRole role) async {
    _setLoading(true);
    _errorMessage = null;

    final error = await _authService.signIn(email, password);
    if (error != null) {
      _errorMessage = error;
      _setLoading(false);
      return false;
    }

    // _onAuthStateChanged will fire automatically and handle the rest
    return true;
  }

  /// Register a new user in Firebase Auth + Firestore.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final error = await _authService.register(email, password);
    if (error != null) {
      _errorMessage = error;
      _setLoading(false);
      return false;
    }

    final uid = _authService.currentFirebaseUser!.uid;

    // Get FCM token
    final token = await _notificationService.getToken();

    final newUser = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: role,
      fcmToken: token,
      // Students pick their own courses in the next screen
      // Lecturers start with empty courses (no default mock courses)
      courses: [],
    );

    await _firestoreService.saveUser(newUser);
    _currentUser = newUser;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Update the student's enrolled courses and subscribe to FCM topics.
  Future<void> updateCourses(
      String level, String programme, String faculty, List<String> courses) async {
    if (_currentUser == null) return;

    // Unsubscribe from old topics, subscribe to new ones
    await _notificationService.unsubscribeFromAllCourses(_currentUser!.courses);
    await _notificationService.subscribeToAllCourses(courses);

    await _firestoreService.updateUserCourses(
        _currentUser!.uid, level, programme, faculty, courses);

    _currentUser = _currentUser!.copyWith(
      level: level,
      programme: programme,
      faculty: faculty,
      courses: courses,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      await _notificationService.unsubscribeFromAllCourses(_currentUser!.courses);
    }
    await _authService.signOut();
    // _onAuthStateChanged will fire and clear _currentUser
  }

  @override
  void dispose() {
    _authStateSub?.cancel();
    super.dispose();
  }
}
