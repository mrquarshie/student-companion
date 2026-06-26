enum UserRole { student, lecturer, courseRep }

class AppUser {
  final String name;
  final String email;
  final String studentId;
  final UserRole role;
  final String level;
  final String programme;
  final List<String> courses;

  AppUser({
    required this.name,
    required this.email,
    required this.studentId,
    required this.role,
    required this.level,
    required this.programme,
    this.courses = const [],
  });
}
