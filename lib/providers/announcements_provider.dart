import 'package:flutter/material.dart';
import '../models/announcement_model.dart';

class AnnouncementsProvider extends ChangeNotifier {
  final List<Announcement> _announcements = [
    Announcement(
      id: '1',
      title: 'Assignment 2 has been posted.',
      message:
          'Assignment 2 is now available. Please check the portal for details. Submission deadline is 24th May, 2024 by 11:59 PM.',
      course: 'Database Systems',
      level: '200 Level',
      postedBy: 'Dr. Mensah',
      postedAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    Announcement(
      id: '2',
      title: 'New lecture note uploaded.',
      message:
          'The lecture notes for Week 8 have been uploaded to the course portal. Please review before next class.',
      course: 'Web Development',
      level: '200 Level',
      postedBy: 'Prof. Asante',
      postedAt: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
    Announcement(
      id: '3',
      title: 'Quiz next week Friday.',
      message:
          'Reminder: There will be a quiz on Discrete Mathematics next Friday covering chapters 4-6. Come prepared.',
      course: 'Discrete Mathematics',
      level: '200 Level',
      postedBy: 'Dr. Owusu',
      postedAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: false,
    ),
    Announcement(
      id: '4',
      title: 'Midterm Exam Schedule Released',
      message:
          'The midterm examination schedule has been released. Data Structures midterm will be on 30th May, 2024 at 10:00 AM in Hall A.',
      course: 'Data Structures',
      level: '200 Level',
      postedBy: 'Dr. Amoah',
      postedAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
    Announcement(
      id: '5',
      title: 'Lab Session Cancelled',
      message:
          'The Computer Organization lab session scheduled for Thursday has been cancelled. A makeup session will be announced.',
      course: 'Computer Organization',
      level: '200 Level',
      postedBy: 'Mr. Boateng',
      postedAt: DateTime.now().subtract(const Duration(days: 3)),
      isRead: false,
    ),
  ];

  List<Announcement> get all => List.unmodifiable(_announcements);

  List<Announcement> getForCourses(List<String> courses) {
    return _announcements
        .where((a) => courses.contains(a.course))
        .toList();
  }

  List<Announcement> get unread =>
      _announcements.where((a) => !a.isRead).toList();

  void addAnnouncement(Announcement a) {
    _announcements.insert(0, a);
    notifyListeners();
  }

  void markAsRead(String id) {
    final idx = _announcements.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final old = _announcements[idx];
      _announcements[idx] = Announcement(
        id: old.id,
        title: old.title,
        message: old.message,
        course: old.course,
        level: old.level,
        postedBy: old.postedBy,
        postedAt: old.postedAt,
        isRead: true,
      );
      notifyListeners();
    }
  }
}
