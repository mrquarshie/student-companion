import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SelectCourseScreen extends StatefulWidget {
  const SelectCourseScreen({super.key});

  @override
  State<SelectCourseScreen> createState() => _SelectCourseScreenState();
}

class _SelectCourseScreenState extends State<SelectCourseScreen>
    with SingleTickerProviderStateMixin {
  String _selectedLevel = '200 Level';
  String _selectedProgramme = 'BSc. Information Technology';
  final Set<String> _selectedCourses = {
    'Data Structures',
    'Database Systems',
    'Web Development',
    'Discrete Mathematics',
  };

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<String> _levels = ['100 Level', '200 Level', '300 Level', '400 Level'];
  final List<String> _programmes = [
    'BSc. Information Technology',
    'BSc. Computer Science',
    'BSc. Computer Engineering',
    'BSc. Electrical Engineering',
  ];
  final List<Map<String, dynamic>> _courses = [
    {'name': 'Data Structures', 'icon': Icons.account_tree_rounded},
    {'name': 'Database Systems', 'icon': Icons.storage_rounded},
    {'name': 'Web Development', 'icon': Icons.web_rounded},
    {'name': 'Discrete Mathematics', 'icon': Icons.functions_rounded},
    {'name': 'Computer Organization', 'icon': Icons.memory_rounded},
    {'name': 'Operating Systems', 'icon': Icons.computer_rounded},
    {'name': 'Algorithms', 'icon': Icons.timeline_rounded},
    {'name': 'Software Engineering', 'icon': Icons.engineering_rounded},
  ];

  @override
  void initState() {
    super.initState();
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
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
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
                          'Select your level and courses to receive relevant announcements.',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 28),

                        _SectionLabel('Level'),
                        const SizedBox(height: 8),
                        _StyledDropdown(
                          value: _selectedLevel,
                          items: _levels,
                          onChanged: (v) => setState(() => _selectedLevel = v!),
                        ),
                        const SizedBox(height: 20),

                        _SectionLabel('Programme / Course of Study'),
                        const SizedBox(height: 8),
                        _StyledDropdown(
                          value: _selectedProgramme,
                          items: _programmes,
                          onChanged: (v) => setState(() => _selectedProgramme = v!),
                        ),
                        const SizedBox(height: 24),

                        _SectionLabel('Select your courses'),
                        const SizedBox(height: 4),
                        Text(
                          'You\'ll only receive notifications for selected courses.',
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 14),

                        ...(_courses.map((course) {
                          final name = course['name'] as String;
                          final icon = course['icon'] as IconData;
                          final selected = _selectedCourses.contains(name);
                          return _CourseCheckTile(
                            courseName: name,
                            icon: icon,
                            selected: selected,
                            onToggle: () {
                              setState(() {
                                if (selected) {
                                  _selectedCourses.remove(name);
                                } else {
                                  _selectedCourses.add(name);
                                }
                              });
                            },
                          );
                        })),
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
                        : () {
                            context.read<AuthProvider>().updateCourses(
                                  _selectedLevel,
                                  _selectedProgramme,
                                  _selectedCourses.toList(),
                                );
                            context.go('/student/dashboard');
                          },
                    child: const Text('SAVE & CONTINUE'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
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
  final IconData icon;
  final bool selected;
  final VoidCallback onToggle;

  const _CourseCheckTile({
    required this.courseName,
    required this.icon,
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
            Icon(icon, size: 20, color: selected ? const Color(0xFF1A73E8) : Colors.grey),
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
