import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../data/cu_data.dart';

class SelectCourseScreen extends StatefulWidget {
  const SelectCourseScreen({super.key});

  @override
  State<SelectCourseScreen> createState() => _SelectCourseScreenState();
}

class _SelectCourseScreenState extends State<SelectCourseScreen>
    with SingleTickerProviderStateMixin {

  // Step management: 0 = pick faculty+programme+level, 1 = pick courses
  int _step = 0;

  late String _selectedFaculty;
  late String _selectedProgramme;
  String _selectedLevel = '100 Level';
  final Set<String> _selectedCourses = {}; // empty — no pre-selection

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<String> _levels = [
    '100 Level', '200 Level', '300 Level', '400 Level'
  ];

  List<CUProgramme> get _availableProgrammes =>
      programmesForFaculty(_selectedFaculty);

  List<CUCourse> get _availableCourses =>
      coursesForProgramme(_selectedProgramme);

  @override
  void initState() {
    super.initState();
    _selectedFaculty = cuFaculties.first.name;
    _selectedProgramme = cuFaculties.first.programmes.first.name;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onFacultyChanged(String? value) {
    if (value == null) return;
    setState(() {
      _selectedFaculty = value;
      // Auto-select first programme of the new faculty
      final progs = programmesForFaculty(value);
      _selectedProgramme = progs.isNotEmpty ? progs.first.name : '';
      _selectedCourses.clear();
    });
  }

  void _onProgrammeChanged(String? value) {
    if (value == null) return;
    setState(() {
      _selectedProgramme = value;
      _selectedCourses.clear();
    });
  }

  void _goToStep2() {
    if (_selectedFaculty.isEmpty || _selectedProgramme.isEmpty) return;
    setState(() => _step = 1);
    _animController.reset();
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F4FF), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: _step == 0 ? _buildStep1() : _buildStep2(),
          ),
        ),
      ),
    );
  }

  // ─── Step 1: Faculty, Programme, Level ──────────────────────────────────
  Widget _buildStep1() {
    final programmes = _availableProgrammes;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Progress indicator
                _buildProgressBar(step: 1),
                const SizedBox(height: 28),

                Text(
                  'Tell us about you',
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Select your school and programme of study at Central University.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),

                // ── School / Faculty ───────────────────────────────────
                _SectionLabel('School / Faculty'),
                const SizedBox(height: 8),
                _StyledDropdown(
                  value: _selectedFaculty,
                  items: cuFaculties.map((f) => f.name).toList(),
                  onChanged: _onFacultyChanged,
                ),
                const SizedBox(height: 20),

                // ── Programme ──────────────────────────────────────────
                _SectionLabel('Programme of Study'),
                const SizedBox(height: 8),
                _StyledDropdown(
                  value: _selectedProgramme,
                  items: programmes.map((p) => p.name).toList(),
                  onChanged: _onProgrammeChanged,
                ),
                const SizedBox(height: 20),

                // ── Academic Level ──────────────────────────────────────
                _SectionLabel('Academic Level'),
                const SizedBox(height: 8),
                _StyledDropdown(
                  value: _selectedLevel,
                  items: _levels,
                  onChanged: (v) => setState(() => _selectedLevel = v!),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: ElevatedButton(
            onPressed: _goToStep2,
            child: const Text('NEXT: SELECT COURSES'),
          ),
        ),
      ],
    );
  }

  // ─── Step 2: Course Selection ────────────────────────────────────────────
  Widget _buildStep2() {
    final courses = _availableCourses;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                _buildProgressBar(step: 2),
                const SizedBox(height: 28),

                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _step = 0),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: Color(0xFF1A73E8)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Select Your Courses',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Programme badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A73E8).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _selectedProgramme,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A73E8),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap the courses you are currently enrolled in. You will only receive notifications for selected courses.',
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),

                ...courses.map((course) {
                  final selected = _selectedCourses.contains(course.name);
                  return _CourseCheckTile(
                    courseName: course.name,
                    courseCode: course.code,
                    selected: selected,
                    onToggle: () {
                      setState(() {
                        if (selected) {
                          _selectedCourses.remove(course.name);
                        } else {
                          _selectedCourses.add(course.name);
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: ElevatedButton(
            onPressed: _selectedCourses.isEmpty
                ? null
                : () async {
                    await context.read<AuthProvider>().updateCourses(
                          _selectedLevel,
                          _selectedProgramme,
                          _selectedFaculty,
                          _selectedCourses.toList(),
                        );
                    if (context.mounted) {
                      context.go('/student/dashboard');
                    }
                  },
            child: Text(
              _selectedCourses.isEmpty
                  ? 'SELECT AT LEAST ONE COURSE'
                  : 'SAVE & CONTINUE (${_selectedCourses.length} selected)',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar({required int step}) {
    return Row(
      children: [
        _ProgressStep(
          number: 1,
          label: 'Programme',
          active: step == 1,
          done: step > 1,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: step > 1
                ? const Color(0xFF1A73E8)
                : Colors.grey.shade200,
          ),
        ),
        _ProgressStep(
          number: 2,
          label: 'Courses',
          active: step == 2,
          done: false,
        ),
      ],
    );
  }
}

class _ProgressStep extends StatelessWidget {
  final int number;
  final String label;
  final bool active;
  final bool done;

  const _ProgressStep({
    required this.number,
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final color = (active || done)
        ? const Color(0xFF1A73E8)
        : Colors.grey.shade300;

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: (active || done) ? const Color(0xFF1A73E8) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : Text(
                    '$number',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : Colors.grey,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? const Color(0xFF1A73E8) : Colors.grey,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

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
    // Ensure value is in items list to prevent assertion errors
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
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1A73E8)),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: GoogleFonts.inter(fontSize: 14)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _CourseCheckTile extends StatelessWidget {
  final String courseName;
  final String courseCode;
  final bool selected;
  final VoidCallback onToggle;

  const _CourseCheckTile({
    required this.courseName,
    required this.courseCode,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1A73E8).withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF1A73E8) : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF1A73E8).withOpacity(0.15)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  courseCode,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected ? const Color(0xFF1A73E8) : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                courseName,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? const Color(0xFF1A73E8) : const Color(0xFF1A1A2E),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF1A73E8) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected ? const Color(0xFF1A73E8) : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
