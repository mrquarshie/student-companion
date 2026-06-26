import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/announcements_provider.dart';
import '../../models/announcement_model.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCourse = 'Database Systems (200 Level)';
  bool _isSending = false;
  String _attachedFile = '';

  final List<String> _courses = [
    'Database Systems (200 Level)',
    'Web Development (200 Level)',
    'Discrete Mathematics (200 Level)',
    'Data Structures (200 Level)',
    'Computer Organization (200 Level)',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendAnnouncement() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    await Future.delayed(const Duration(milliseconds: 700));

    context.read<AnnouncementsProvider>().addAnnouncement(
          Announcement(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _titleController.text.trim(),
            message: _messageController.text.trim(),
            course: _selectedCourse.split(' (').first,
            level: '200 Level',
            postedBy: 'Dr. Mensah',
            postedAt: DateTime.now(),
          ),
        );

    if (mounted) {
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Announcement sent!', style: GoogleFonts.inter()),
          backgroundColor: const Color(0xFF43A047),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      context.go('/lecturer/dashboard');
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
              // Title field
              _FieldLabel('Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Assignment 2',
                  prefixIcon: Icon(Icons.title_rounded, color: Color(0xFF1A73E8)),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 20),

              // Course / Level
              _FieldLabel('Select Course / Level'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCourse,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1A73E8)),
                    items: _courses
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e, style: GoogleFonts.inter(fontSize: 14)),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCourse = v!),
                  ),
                ),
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
                validator: (v) => v == null || v.isEmpty ? 'Please enter a message' : null,
              ),
              const SizedBox(height: 20),

              // Attach File
              _FieldLabel('Attach File (Optional)'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => setState(() => _attachedFile = 'assignment_brief.pdf'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _attachedFile.isEmpty ? Icons.attach_file_rounded : Icons.insert_drive_file_rounded,
                        color: _attachedFile.isEmpty ? Colors.grey : const Color(0xFF1A73E8),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _attachedFile.isEmpty ? 'Choose File' : _attachedFile,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: _attachedFile.isEmpty ? Colors.grey : const Color(0xFF1A73E8),
                          fontWeight: _attachedFile.isEmpty ? FontWeight.w400 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Send button
              ElevatedButton.icon(
                onPressed: _isSending ? null : _sendAnnouncement,
                icon: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_isSending ? 'Sending...' : 'SEND ANNOUNCEMENT'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
