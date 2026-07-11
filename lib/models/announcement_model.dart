import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String title;
  final String message;
  final String course;
  final String level;
  final String postedBy;
  final String postedById;
  final DateTime postedAt;
  final bool isRead;

  Announcement({
    required this.id,
    required this.title,
    required this.message,
    required this.course,
    required this.level,
    required this.postedBy,
    this.postedById = '',
    required this.postedAt,
    this.isRead = false,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'message': message,
      'course': course,
      'level': level,
      'postedBy': postedBy,
      'postedById': postedById,
      'postedAt': Timestamp.fromDate(postedAt),
      'isRead': isRead,
    };
  }

  factory Announcement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Announcement(
      id: doc.id,
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      course: data['course'] ?? '',
      level: data['level'] ?? '',
      postedBy: data['postedBy'] ?? '',
      postedById: data['postedById'] ?? '',
      postedAt: (data['postedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
    );
  }

  Announcement copyWithRead() {
    return Announcement(
      id: id,
      title: title,
      message: message,
      course: course,
      level: level,
      postedBy: postedBy,
      postedById: postedById,
      postedAt: postedAt,
      isRead: true,
    );
  }
}
