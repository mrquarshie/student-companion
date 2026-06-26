import 'package:flutter/material.dart';
import '../models/assignment_model.dart';

class AssignmentsProvider extends ChangeNotifier {
  final List<Assignment> _assignments = [
    Assignment(
      id: '1',
      title: 'Assignment 2',
      course: 'Data Structures',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      status: AssignmentStatus.upcoming,
      description: 'Implement a Binary Search Tree with insert, delete, and search operations.',
    ),
    Assignment(
      id: '2',
      title: 'Assignment 2',
      course: 'Database Systems',
      dueDate: DateTime.now().add(const Duration(days: 4)),
      status: AssignmentStatus.upcoming,
      description: 'Design an ER diagram and normalize it to 3NF for a hospital management system.',
    ),
    Assignment(
      id: '3',
      title: 'Project Proposal',
      course: 'Web Development',
      dueDate: DateTime.now().add(const Duration(days: 12)),
      status: AssignmentStatus.upcoming,
      description: 'Submit a 2-page project proposal for your final web application project.',
    ),
    Assignment(
      id: '4',
      title: 'Problem Set 3',
      course: 'Discrete Mathematics',
      dueDate: DateTime.now().subtract(const Duration(days: 3)),
      status: AssignmentStatus.submitted,
      description: 'Solve problems on graph theory and Boolean algebra.',
    ),
    Assignment(
      id: '5',
      title: 'Lab Report 1',
      course: 'Computer Organization',
      dueDate: DateTime.now().subtract(const Duration(days: 10)),
      status: AssignmentStatus.completed,
      description: 'Write a report on the assembly language exercises from Lab 1.',
    ),
  ];

  List<Assignment> get upcoming =>
      _assignments.where((a) => a.status == AssignmentStatus.upcoming).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<Assignment> get submitted =>
      _assignments.where((a) => a.status == AssignmentStatus.submitted).toList();

  List<Assignment> get completed =>
      _assignments.where((a) => a.status == AssignmentStatus.completed).toList();

  List<Assignment> get all => List.unmodifiable(_assignments);

  List<Assignment> get nearestDeadlines => upcoming.take(3).toList();

  void submitAssignment(String id) {
    final idx = _assignments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final old = _assignments[idx];
      _assignments[idx] = Assignment(
        id: old.id,
        title: old.title,
        course: old.course,
        dueDate: old.dueDate,
        status: AssignmentStatus.submitted,
        description: old.description,
      );
      notifyListeners();
    }
  }
}
