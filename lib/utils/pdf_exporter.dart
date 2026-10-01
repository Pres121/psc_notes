import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import '../models/note.dart';

/// Handles exporting notes to beautifully styled, branded PDF documents.
class PdfExporter {
  PdfExporter._();

  /// Brand Colors
  static final pdf.PdfColor primaryEmerald = pdf.PdfColor.fromHex('#00B865');
  static final pdf.PdfColor primaryDark = pdf.PdfColor.fromHex('#008E4E');
  static final pdf.PdfColor darkSlateHeader = pdf.PdfColor.fromHex('#090D14');
  static final pdf.PdfColor surfaceLight = pdf.PdfColor.fromHex('#F8FAF9');
  static final pdf.PdfColor cardBorder = pdf.PdfColor.fromHex('#E2E8F0');
  static final pdf.PdfColor textPrimary = pdf.PdfColor.fromHex('#0F172A');
  static final pdf.PdfColor textSecondary = pdf.PdfColor.fromHex('#475569');
  static final pdf.PdfColor textMuted = pdf.PdfColor.fromHex('#94A3B8');

  /// Label Color Mapper
  static pdf.PdfColor getLabelPdfColor(NoteLabel label) {
    switch (label) {
      case NoteLabel.personal:
        return pdf.PdfColor.fromHex('#00B865');
      case NoteLabel.work:
        return pdf.PdfColor.fromHex('#2563EB');
      case NoteLabel.ideas:
        return pdf.PdfColor.fromHex('#8B5CF6');
      case NoteLabel.important:
        return pdf.PdfColor.fromHex('#F59E0B');
    }
  }

  /// Builds a PDF Document with PSC Branding and saves it to [file].
  static Future<void> exportNoteToPdf({
    required File file,
    required String title,
    required String content,
    required NoteLabel label,
    required bool pinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) async {
    final pdfBytes = await generateNotePdfBytes(
      title: title,
      content: content,
      label: label,
      pinned: pinned,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
    await file.writeAsBytes(pdfBytes);
  }

  /// Generates the raw PDF bytes for a note document.
  static Future<Uint8List> generateNotePdfBytes({
    required String title,
    required String content,
    required NoteLabel label,
    required bool pinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) async {
    final doc = pw.Document();

    final safeTitle = title.trim().isNotEmpty ? title.trim() : 'Untitled Note';
    final safeContent = content.trim().isEmpty ? 'No content' : content.trim();
    final now = DateTime.now();
    final createdDate = createdAt ?? now;
    final updatedDate = updatedAt ?? now;

    // Attempt to load PSC Logo asset
    pw.ImageProvider? logoImage;
    try {
      final logoData = await rootBundle.load('assets/images/psclogo.png');
      logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {
      // Fallback gracefully if asset bundle is unavailable (e.g. unit tests)
      logoImage = null;
    }

    final labelColor = getLabelPdfColor(label);
    final formattedCreated = DateFormat('MMM d, yyyy | h:mm a').format(createdDate);
    final formattedUpdated = DateFormat('MMM d, yyyy | h:mm a').format(updatedDate);

    doc.addPage(
      pw.MultiPage(
        pageFormat: pdf.PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 36),
        header: (pw.Context context) {
          if (context.pageNumber == 1) {
            return pw.Column(
              children: [
                // Main PSC Header Banner
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: pw.BoxDecoration(
                    color: darkSlateHeader,
                    borderRadius: pw.BorderRadius.circular(12),
                    border: pw.Border.all(color: primaryEmerald, width: 1.8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Row(
                        children: [
                          // Logo Container
                          pw.Container(
                            width: 38,
                            height: 38,
                            padding: const pw.EdgeInsets.all(5),
                            decoration: pw.BoxDecoration(
                              color: pdf.PdfColor.fromHex('#111827'),
                              borderRadius: pw.BorderRadius.circular(10),
                              border: pw.Border.all(color: primaryEmerald, width: 1.2),
                            ),
                            child: logoImage != null
                                ? pw.Image(logoImage, fit: pw.BoxFit.contain)
                                : pw.Center(
                                    child: pw.Text(
                                      'PSC',
                                      style: pw.TextStyle(
                                        color: primaryEmerald,
                                        fontWeight: pw.FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'PSC NOTES',
                                style: pw.TextStyle(
                                  color: primaryEmerald,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 17,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                'Smart & Fast Local Workspace',
                                style: pw.TextStyle(
                                  color: textMuted,
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: pw.BoxDecoration(
                          color: pdf.PdfColor.fromHex('#1E293B'),
                          borderRadius: pw.BorderRadius.circular(6),
                          border: pw.Border.all(color: pdf.PdfColor.fromHex('#334155'), width: 0.8),
                        ),
                        child: pw.Text(
                          'EXPORTED DOCUMENT',
                          style: pw.TextStyle(
                            color: primaryEmerald,
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),
              ],
            );
          }

          // Compact header for page 2+
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 14),
            padding: const pw.EdgeInsets.only(bottom: 8),
            decoration: pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: cardBorder, width: 1),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.Text(
                      'PSC NOTES',
                      style: pw.TextStyle(
                        color: primaryEmerald,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 0.8,
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '|',
                      style: pw.TextStyle(color: textMuted, fontSize: 10),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      safeTitle,
                      style: pw.TextStyle(
                        color: textSecondary,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  DateFormat('MMM d, yyyy').format(now),
                  style: pw.TextStyle(color: textMuted, fontSize: 9),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(top: 16),
            padding: const pw.EdgeInsets.only(top: 10),
            decoration: pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: cardBorder, width: 1),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'PSC Notes | Smart & Fast Local Workspace',
                  style: pw.TextStyle(
                    color: textMuted,
                    fontSize: 8.5,
                  ),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: pw.TextStyle(
                    color: textSecondary,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) {
          final paragraphs = safeContent.split(RegExp(r'\n\s*\n'));

          return [
            // Note Metadata Card
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: surfaceLight,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: cardBorder, width: 1),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    children: [
                      // Label Badge
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: pw.BoxDecoration(
                          color: pdf.PdfColor.fromHex('#FFFFFF'),
                          borderRadius: pw.BorderRadius.circular(6),
                          border: pw.Border.all(color: labelColor, width: 1.2),
                        ),
                        child: pw.Text(
                          label.label.toUpperCase(),
                          style: pw.TextStyle(
                            color: labelColor,
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 9,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (pinned) ...[
                        pw.SizedBox(width: 8),
                        // Pinned Badge
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: pdf.PdfColor.fromHex('#E6F9F0'),
                            borderRadius: pw.BorderRadius.circular(6),
                            border: pw.Border.all(color: primaryEmerald, width: 0.8),
                          ),
                          child: pw.Text(
                            'PINNED',
                            style: pw.TextStyle(
                              color: primaryEmerald,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 8.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Created: $formattedCreated',
                        style: pw.TextStyle(color: textSecondary, fontSize: 8.5),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Updated: $formattedUpdated',
                        style: pw.TextStyle(color: textMuted, fontSize: 8.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 18),

            // Note Title
            pw.Text(
              safeTitle,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: textPrimary,
              ),
            ),
            pw.SizedBox(height: 8),

            // Accent Decorative Bar
            pw.Container(
              width: 48,
              height: 3,
              decoration: pw.BoxDecoration(
                color: primaryEmerald,
                borderRadius: pw.BorderRadius.circular(2),
              ),
            ),

            pw.SizedBox(height: 18),

            // Note Content Paragraphs
            ...paragraphs.map(
              (p) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Text(
                  p,
                  style: pw.TextStyle(
                    fontSize: 11,
                    color: pdf.PdfColor.fromHex('#1E293B'),
                    lineSpacing: 3.5,
                  ),
                ),
              ),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }
}
