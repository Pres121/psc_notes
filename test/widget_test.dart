import 'package:flutter_test/flutter_test.dart';
import 'package:psc_notes/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const PscNotesApp());
    expect(find.byType(PscNotesApp), findsOneWidget);
  });

  testWidgets('Only one header title is shown', (WidgetTester tester) async {
    await tester.pumpWidget(const PscNotesApp());

    expect(find.text('PSC Notes'), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsOneWidget);
  });
}
