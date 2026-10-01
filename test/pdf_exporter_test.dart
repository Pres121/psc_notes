import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:psc_notes/models/note.dart';
import 'package:psc_notes/utils/pdf_exporter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PdfExporter', () {
    test('generates valid branded PDF bytes for a sample note', () async {
      final bytes = await PdfExporter.generateNotePdfBytes(
        title: 'PSC Quarterly Objectives',
        content: '1. Build fast local note workspace\n2. Add custom branded PDF exporter',
        label: NoteLabel.work,
        pinned: true,
        createdAt: DateTime(2026, 9, 15, 10, 30),
        updatedAt: DateTime(2026, 9, 15, 12, 00),
      );

      expect(bytes, isA<Uint8List>());
      expect(bytes.length, greaterThan(0));

      // PDF files always start with %PDF- header magic bytes (0x25, 0x50, 0x44, 0x46, 0x2D)
      final header = String.fromCharCodes(bytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });

    test('handles empty title and content gracefully', () async {
      final bytes = await PdfExporter.generateNotePdfBytes(
        title: '',
        content: '',
        label: NoteLabel.personal,
        pinned: false,
      );

      expect(bytes, isA<Uint8List>());
      expect(bytes.length, greaterThan(0));

      final header = String.fromCharCodes(bytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });
  });
}
