import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String email, String password, UserRole role) async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock auth: any credentials work
    _currentUser = AppUser(
      name: role == UserRole.lecturer ? 'Dr. Mensah' : 'Ama Mensah',
      email: email,
      studentId: 'STU20240001',
      role: role,
      level: '200 Level',
      programme: 'BSc. Information Technology',
      courses: [
        'Data Structures',
        'Database Systems',
        'Web Development',
        'Discrete Mathematics',
      ],
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }

  void updateCourses(String level, String programme, List<String> courses) {
    if (_currentUser == null) return;
    _currentUser = AppUser(
      name: _currentUser!.name,
      email: _currentUser!.email,
      studentId: _currentUser!.studentId,
      role: _currentUser!.role,
      level: level,
      programme: programme,
      courses: courses,
    );
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
