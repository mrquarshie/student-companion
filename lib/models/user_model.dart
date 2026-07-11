import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, lecturer, courseRep }

UserRole _roleFromString(String s) {
  switch (s) {
    case 'lecturer':
      return UserRole.lecturer;
    case 'courseRep':
      return UserRole.courseRep;
    default:
      return UserRole.student;
  }
}

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final UserRole role;
  final String level;
  final String faculty;
  final String programme;
  final List<String> courses;
  final String? fcmToken;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.studentId = '',
    required this.role,
    this.level = '',
    this.faculty = '',
    this.programme = '',
    this.courses = const [],
    this.fcmToken,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'studentId': studentId,
      'role': role.name,
      'level': level,
      'faculty': faculty,
      'programme': programme,
      'courses': courses,
      'fcmToken': fcmToken,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      studentId: map['studentId'] ?? '',
      role: _roleFromString(map['role'] ?? 'student'),
      level: map['level'] ?? '',
      faculty: map['faculty'] ?? '',
      programme: map['programme'] ?? '',
      courses: List<String>.from(map['courses'] ?? []),
      fcmToken: map['fcmToken'],
    );
  }

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser.fromMap(data, doc.id);
  }

  AppUser copyWith({
    String? name,
    String? level,
    String? faculty,
    String? programme,
    List<String>? courses,
    String? fcmToken,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      studentId: studentId,
      role: role,
      level: level ?? this.level,
      faculty: faculty ?? this.faculty,
      programme: programme ?? this.programme,
      courses: courses ?? this.courses,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
