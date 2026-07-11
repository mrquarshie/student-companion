import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/select_course_screen.dart';
import '../screens/student/student_shell.dart';
import '../screens/student/dashboard_screen.dart';
import '../screens/student/announcements_screen.dart';
import '../screens/student/assignments_screen.dart';
import '../screens/student/profile_screen.dart';
import '../screens/lecturer/lecturer_shell.dart';
import '../screens/lecturer/lecturer_dashboard_screen.dart';
import '../screens/lecturer/create_announcement_screen.dart';
import '../screens/lecturer/manage_announcements_screen.dart';
import '../screens/lecturer/lecturer_profile_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _studentShellKey = GlobalKey<NavigatorState>();
final _lecturerShellKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/select-course',
      builder: (context, state) => const SelectCourseScreen(),
    ),
    ShellRoute(
      navigatorKey: _studentShellKey,
      builder: (context, state, child) => StudentShell(child: child),
      routes: [
        GoRoute(
          path: '/student/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/student/announcements',
          builder: (context, state) => const AnnouncementsScreen(),
        ),
        GoRoute(
          path: '/student/assignments',
          builder: (context, state) => const AssignmentsScreen(),
        ),
        GoRoute(
          path: '/student/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    ShellRoute(
      navigatorKey: _lecturerShellKey,
      builder: (context, state, child) => LecturerShell(child: child),
      routes: [
        GoRoute(
          path: '/lecturer/dashboard',
          builder: (context, state) => const LecturerDashboardScreen(),
        ),
        GoRoute(
          path: '/lecturer/create-announcement',
          builder: (context, state) => const CreateAnnouncementScreen(),
        ),
        GoRoute(
          path: '/lecturer/manage-announcements',
          builder: (context, state) => const ManageAnnouncementsScreen(),
        ),
        GoRoute(
          path: '/lecturer/profile',
          builder: (context, state) => const LecturerProfileScreen(),
        ),
      ],
    ),
  ],
);
