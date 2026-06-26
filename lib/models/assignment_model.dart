enum AssignmentStatus { upcoming, submitted, completed }

class Assignment {
  final String id;
  final String title;
  final String course;
  final DateTime dueDate;
  final AssignmentStatus status;
  final String description;

  Assignment({
    required this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.status,
    this.description = '',
  });

  int get daysLeft => dueDate.difference(DateTime.now()).inDays;
}
