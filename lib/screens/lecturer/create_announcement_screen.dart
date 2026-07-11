import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../providers/announcements_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/announcement_model.dart';
import '../../data/cu_data.dart';

/// Vercel serverless endpoint for sending FCM push notifications.
/// Replace this URL if you redeploy to a different Vercel project.
const String _notifyEndpoint =
    'https://web-app-three-puce.vercel.app/api/send-notification';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  late String _selectedCourse;
  String _selectedLevel = '100 Level';
  bool _isSending = false;

  final List<String> _courses = allCourseNames;

  final List<String> _levels = [
    '100 Level',
    '200 Level',
    '300 Level',
    '400 Level',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCourse = _courses.isNotEmpty ? _courses.first : '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendAnnouncement() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);

    final user = context.read<AuthProvider>().currentUser;
    final announcementsProvider = context.read<AnnouncementsProvider>();

    final announcement = Announcement(
      id: '',
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      course: _selectedCourse,
      level: _selectedLevel,
      postedBy: user?.name ?? 'Lecturer',
      postedById: user?.uid ?? '',
      postedAt: DateTime.now(),
    );

    // 1. Write to Firestore (triggers real-time update for enrolled students)
    await announcementsProvider.addAnnouncement(announcement);

    // 2. Send push notification via Vercel serverless function
    await _dispatchPushNotification(
      course: _selectedCourse,
      title: '📢 $_selectedCourse: ${_titleController.text.trim()}',
      body: _messageController.text.trim(),
    );

    if (mounted) {
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Announcement sent to $_selectedCourse students!',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: const Color(0xFF43A047),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      context.go('/lecturer/dashboard');
    }
  }

  /// Call the Vercel serverless function to dispatch FCM push to a topic.
  Future<void> _dispatchPushNotification({
    required String course,
    required String title,
    required String body,
  }) async {
    try {
      final topic =
          'course_${course.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}';
      final response = await http.post(
        Uri.parse(_notifyEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'topic': topic,
          'title': title,
          'body': body,
        }),
      );
      if (response.statusCode == 200) {
        debugPrint('FCM push dispatched to topic: $topic');
      } else {
        debugPrint('FCM push failed: ${response.statusCode} — ${response.body}');
      }
    } catch (e) {
      debugPrint('FCM dispatch error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text('Create Announcement'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/lecturer/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A73E8).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF1A73E8).withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded,
                        color: Color(0xFF1A73E8), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Students enrolled in the selected course will receive an instant push notification on their phones.',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF1A73E8),
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Title
              _FieldLabel('Announcement Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Assignment 2 posted',
                  prefixIcon:
                      Icon(Icons.title_rounded, color: Color(0xFF1A73E8)),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 20),

              // Course
              _FieldLabel('Target Course'),
              const SizedBox(height: 8),
              _StyledDropdown(
                value: _selectedCourse,
                items: _courses,
                onChanged: (v) => setState(() => _selectedCourse = v!),
              ),
              const SizedBox(height: 20),

              // Level
              _FieldLabel('Target Level'),
              const SizedBox(height: 8),
              _StyledDropdown(
                value: _selectedLevel,
                items: _levels,
                onChanged: (v) => setState(() => _selectedLevel = v!),
              ),
              const SizedBox(height: 20),

              // Message
              _FieldLabel('Message'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _messageController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Write your announcement message here...',
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Please enter a message' : null,
              ),
              const SizedBox(height: 32),

              // Send button
              ElevatedButton.icon(
                onPressed: _isSending ? null : _sendAnnouncement,
                icon: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_isSending ? 'Sending...' : 'SEND TO STUDENTS'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  backgroundColor: const Color(0xFF1A73E8),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1A1A2E),
      ),
    );
  }
}

class _StyledDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final safeValue = items.contains(value) ? value : (items.isNotEmpty ? items.first : '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue.isEmpty ? null : safeValue,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF1A73E8)),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 14)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
