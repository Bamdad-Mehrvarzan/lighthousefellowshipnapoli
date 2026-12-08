import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../data/models/sermon_note_model.dart';

abstract final class SermonNotePdfExporter {
  static Future<void> shareAsPdf({
    required SermonNoteModel template,
    required Map<String, String> filledBlanks,
    required String personalNotes,
    required String localeCode,
    required String pointsHeading,
    required String myNotesHeading,
  }) async {
    final doc = pw.Document();
    final dateStr = DateFormat('d MMMM y', localeCode).format(template.serviceDate);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0C233A'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Lighthouse Fellowship Napoli',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('#F5A623'),
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  template.title,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  [
                    template.speakerName,
                    dateStr,
                    if (template.scriptureReference.isNotEmpty)
                      template.scriptureReference,
                  ].join('  •  '),
                  style: const pw.TextStyle(
                    color: PdfColors.grey300,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            pointsHeading,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#0C233A'),
            ),
          ),
          pw.SizedBox(height: 10),
          for (final point in template.points)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${point.order}. ',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.RichText(
                      text: pw.TextSpan(
                        style: const pw.TextStyle(fontSize: 12, lineSpacing: 3),
                        children: [
                          for (final segment in point.segments)
                            switch (segment) {
                              TextNoteSegment(:final value) =>
                                pw.TextSpan(text: value),
                              BlankNoteSegment(:final blankId) => pw.TextSpan(
                                  text: (filledBlanks[blankId]?.trim().isNotEmpty ??
                                          false)
                                      ? ' ${filledBlanks[blankId]!.trim()} '
                                      : ' __________ ',
                                  style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    decoration: pw.TextDecoration.underline,
                                    color: PdfColor.fromHex('#0C233A'),
                                  ),
                                ),
                            },
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (personalNotes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 10),
            pw.Text(
              myNotesHeading,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#0C233A'),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              personalNotes.trim(),
              style: const pw.TextStyle(fontSize: 12, lineSpacing: 4),
            ),
          ],
        ],
      ),
    );

    final safeSlug = template.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final filename =
        'sermon_notes_${safeSlug.isEmpty ? template.uuid.substring(0, 8) : safeSlug}.pdf';

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: filename,
    );
  }
}