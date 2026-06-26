class Announcement {
  final String id;
  final String title;
  final String message;
  final String course;
  final String level;
  final String postedBy;
  final DateTime postedAt;
  final bool isRead;

  Announcement({
    required this.id,
    required this.title,
    required this.message,
    required this.course,
    required this.level,
    required this.postedBy,
    required this.postedAt,
    this.isRead = false,
  });
}
