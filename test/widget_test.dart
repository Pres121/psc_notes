import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:psc_notes/main.dart';
import 'package:psc_notes/data/note_store.dart';
import 'package:psc_update_service/psc_update_service.dart';

void main() {
  setUpAll(() async {
    final tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>(NoteStore.boxName);
    PscUpdateService.configure(
      baseUrl: 'https://psc-version-control.onrender.com',
    );
  });

  testWidgets('App renders splash screen without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const PscNotesApp());
    expect(find.byType(PscNotesApp), findsOneWidget);
    expect(find.text('PSC Notes'), findsWidgets);

    // Advance fake timer by 5 seconds to finish splash sequence timer
    await tester.pump(const Duration(seconds: 5));
  });
}
