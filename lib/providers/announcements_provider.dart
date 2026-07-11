import 'dart:async';
import 'package:flutter/material.dart';
import '../models/announcement_model.dart';
import '../services/firestore_service.dart';

class AnnouncementsProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Announcement> _announcements = [];
  StreamSubscription<List<Announcement>>? _subscription;
  bool _isLoading = false;

  List<Announcement> get all => List.unmodifiable(_announcements);
  bool get isLoading => _isLoading;

  List<Announcement> getForCourses(List<String> courses) {
    return _announcements.where((a) => courses.contains(a.course)).toList();
  }

  List<Announcement> get unread =>
      _announcements.where((a) => !a.isRead).toList();

  /// Start streaming announcements for a student's enrolled courses.
  void startListeningForStudent(List<String> courses) {
    _subscription?.cancel();
    if (courses.isEmpty) {
      _announcements = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();

    _subscription =
        _firestoreService.streamAnnouncementsForCourses(courses).listen(
      (list) {
        _announcements = list;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Start streaming ALL announcements (for lecturers/courseReps).
  void startListeningAll() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService.streamAllAnnouncements().listen(
      (list) {
        _announcements = list;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Stop the stream (e.g. on logout).
  void stopListening() {
    _subscription?.cancel();
    _announcements = [];
    notifyListeners();
  }

  /// Post a new announcement to Firestore.
  Future<void> addAnnouncement(Announcement a) async {
    await _firestoreService.addAnnouncement(a);
    // The stream will automatically update _announcements.
  }

  /// Mark an announcement as read in Firestore.
  Future<void> markAsRead(String id) async {
    await _firestoreService.markAnnouncementRead(id);
    // Optimistically update local state
    final idx = _announcements.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _announcements[idx] = _announcements[idx].copyWithRead();
      notifyListeners();
    }
  }

  /// Mark all announcements as read.
  Future<void> markAllAsRead() async {
    final unreadIds = _announcements.where((a) => !a.isRead).map((a) => a.id).toList();
    for (final id in unreadIds) {
      await _firestoreService.markAnnouncementRead(id);
    }
    _announcements = _announcements.map((a) => a.copyWithRead()).toList();
    notifyListeners();
  }

  /// Delete an announcement (student removes it from their view).
  Future<void> deleteAnnouncement(String id) async {
    await _firestoreService.deleteAnnouncement(id);
    _announcements.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
