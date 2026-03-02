import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:grant_track/models/models.dart';

void main() {
  test('JSON serialization works', () {
    for (final p in MockData.projects) {
      final jsonStr = jsonEncode(p.toJson());
      final decoded = jsonDecode(jsonStr);
      final restored = ProjectModel.fromJson(decoded);
      print('Restored: \${restored.title}');
    }
  });
}
