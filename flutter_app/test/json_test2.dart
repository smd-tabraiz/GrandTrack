import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:grant_track/models/models.dart';

void main() {
  test('New Project Test', () {
    final total = 5000.0;
    final milestones = [
      MilestoneModel(
          id: 'm1_123',
          name: 'Ideation',
          index: 0,
          amount: total * 0.2,
          status: 'active'),
      MilestoneModel(
          id: 'm2_123',
          name: 'Prototype',
          index: 1,
          amount: total * 0.4,
          status: 'pending'),
      MilestoneModel(
          id: 'm3_123',
          name: 'Deployment',
          index: 2,
          amount: total * 0.4,
          status: 'pending'),
    ];

    final newProject = ProjectModel(
      id: 'proj_123',
      title: 'New Title',
      description: 'New Description',
      sponsorId: 'sp_001',
      sponsorName: 'TechGrants Foundation',
      studentId: '',
      studentName: '',
      mentorId: 'mt_001',
      mentorName: 'Dr. Sarah Smith',
      totalFunding: total,
      fundedSoFar: 0,
      milestones: milestones,
      status: 'open',
      createdAt: DateTime.now(),
      category: 'HealthTech',
      technologies: ['HealthTech', 'Algorand'],
    );
    
    final jsonStr = jsonEncode(newProject.toJson());
    final decoded = jsonDecode(jsonStr);
    final restored = ProjectModel.fromJson(decoded);
    print('Restored new project: \');
  });
}
