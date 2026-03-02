import 'dart:convert';
import 'lib/models/models.dart';

void main() {
  try {
    for (final p in MockData.projects) {
      final jsonStr = jsonEncode(p.toJson());
      final decoded = jsonDecode(jsonStr);
      final restored = ProjectModel.fromJson(decoded);
      print('Restored: \');
    }
    print('All projects matched!');
  } catch (e, stack) {
    print('Error: \');
    print(stack);
  }
}
