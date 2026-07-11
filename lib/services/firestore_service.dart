import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/announcement_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Users ───────────────────────────────────────────────────────────────

  Future<void> saveUser(AppUser user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  Future<void> updateUserCourses(
    String uid,
    String level,
    String programme,
    String faculty,
    List<String> courses,
  ) async {
    await _db.collection('users').doc(uid).update({
      'level': level,
      'faculty': faculty,
      'programme': programme,
      'courses': courses,
    });
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({'fcmToken': token});
  }

  // ─── Announcements ───────────────────────────────────────────────────────

  /// Real-time stream of announcements for a student's enrolled courses,
  /// ordered by most recent first.
  Stream<List<Announcement>> streamAnnouncementsForCourses(List<String> courses) {
    if (courses.isEmpty) {
      return Stream.value([]);
    }
    return _db
        .collection('announcements')
        .where('course', whereIn: courses)
        .orderBy('postedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Announcement.fromFirestore).toList());
  }

  /// Real-time stream of ALL announcements (for lecturers).
  Stream<List<Announcement>> streamAllAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('postedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Announcement.fromFirestore).toList());
  }

  /// Add a new announcement document and return its generated ID.
  Future<String> addAnnouncement(Announcement a) async {
    final ref = await _db.collection('announcements').add(a.toFirestore());
    return ref.id;
  }

  /// Mark an announcement as read in Firestore.
  Future<void> markAnnouncementRead(String id) async {
    await _db.collection('announcements').doc(id).update({'isRead': true});
  }

  /// Delete an announcement document.
  Future<void> deleteAnnouncement(String id) async {
    await _db.collection('announcements').doc(id).delete();
  }

  // ─── Lecturer Courses ─────────────────────────────────────────────────────

  /// Stream updates to a single user document.
  Stream<List<AppUser>> streamLecturerCourses(String lecturerUid) {
    return _db
        .collection('users')
        .doc(lecturerUid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return [];
      return [AppUser.fromFirestore(doc)];
    });
  }
}
