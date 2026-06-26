import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/assignments_provider.dart';
import '../../models/assignment_model.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentsProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text('My Assignments'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1A73E8),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1A73E8),
          indicatorWeight: 3,
          labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Submitted'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AssignmentList(assignments: provider.upcoming, showSubmitButton: true),
          _AssignmentList(assignments: provider.submitted),
          _AssignmentList(assignments: provider.completed),
        ],
      ),
    );
  }
}

class _AssignmentList extends StatelessWidget {
  final List<Assignment> assignments;
  final bool showSubmitButton;

  const _AssignmentList({
    required this.assignments,
    this.showSubmitButton = false,
  });

  @override
  Widget build(BuildContext context) {
    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'No assignments here',
              style: GoogleFonts.inter(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        return _AssignmentCard(
          assignment: assignments[index],
          showSubmitButton: showSubmitButton,
        );
      },
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  final bool showSubmitButton;

  const _AssignmentCard({required this.assignment, this.showSubmitButton = false});

  Color get _statusColor {
    switch (assignment.status) {
      case AssignmentStatus.upcoming:
        final days = assignment.daysLeft;
        if (days <= 1) return const Color(0xFFE53935);
        if (days <= 3) return const Color(0xFFFF6B35);
        return const Color(0xFF1A73E8);
      case AssignmentStatus.submitted:
        return const Color(0xFFFFC107);
      case AssignmentStatus.completed:
        return const Color(0xFF43A047);
    }
  }

  IconData get _statusIcon {
    switch (assignment.status) {
      case AssignmentStatus.upcoming:
        return Icons.schedule_rounded;
      case AssignmentStatus.submitted:
        return Icons.upload_file_rounded;
      case AssignmentStatus.completed:
        return Icons.check_circle_rounded;
    }
  }

  String get _statusLabel {
    switch (assignment.status) {
      case AssignmentStatus.upcoming:
        final days = assignment.daysLeft;
        if (days < 0) return 'Overdue';
        if (days == 0) return 'Due Today!';
        if (days == 1) return '1 Day Left';
        return '${assignment.daysLeft} Days Left';
      case AssignmentStatus.submitted:
        return 'Submitted';
      case AssignmentStatus.completed:
        return 'Graded';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_statusIcon, color: _statusColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      assignment.title,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                    Text(
                      assignment.course,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (assignment.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              assignment.description,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600, height: 1.5),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey.shade400),
              const SizedBox(width: 5),
              Text(
                'Due: ${DateFormat('d MMM, yyyy').format(assignment.dueDate)}',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500),
              ),
              const Spacer(),
              if (showSubmitButton && assignment.status == AssignmentStatus.upcoming)
                GestureDetector(
                  onTap: () {
                    context.read<AssignmentsProvider>().submitAssignment(assignment.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Assignment submitted!',
                          style: GoogleFonts.inter(),
                        ),
                        backgroundColor: const Color(0xFF43A047),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Submit',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
