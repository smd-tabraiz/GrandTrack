// This is a basic Flutter widget test.
import 'package:flutter_test/flutter_test.dart';
import 'package:grant_track/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GrantTrackApp());
    // Just check the app renders without crashing
    expect(find.byType(GrantTrackApp), findsOneWidget);
  });
}
