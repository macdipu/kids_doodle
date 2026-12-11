import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_layout.dart';

/// Builds tracing sheets as a PDF on the device (FR-PAR-06, ADR-051).
///
/// Pure: request in, PDF bytes out. `pdf` writes the file in a background
/// isolate on Android and iOS and in small slices on the web, so the UI
/// keeps running. [compress] is off only for tests that read the file.
Future<Uint8List> buildTracingSheetPdf(
  TracingSheetRequest request, {
  bool compress = true,
}) async {
  final doc = PdfDocument(compress: compress);
  final font = PdfFont.helvetica(doc);
  final format = PdfPageFormat(request.paper.width, request.paper.height);
  for (final sheet in layoutTracingSheets(request)) {
    final page = PdfPage(doc, pageFormat: format);
    final g = page.getGraphics()
      ..setLineCap(PdfLineCap.round)
      ..setLineJoin(PdfLineJoin.round);
    // PDF space starts at the bottom left; the layout at the top left.
    double y(double top) => format.height - top;
    for (final m in sheet.marks) {
      final c = PdfColor(m.gray, m.gray, m.gray);
      switch (m) {
        case SheetLine(:final points, :final width):
          g
            ..setStrokeColor(c)
            ..setLineWidth(width)
            ..moveTo(points.first.dx, y(points.first.dy));
          for (final p in points.skip(1)) {
            g.lineTo(p.dx, y(p.dy));
          }
          g.strokePath();
        case SheetDisc(:final center, :final radius):
          g
            ..setFillColor(c)
            ..drawEllipse(center.dx, y(center.dy), radius, radius)
            ..fillPath();
        case SheetPolygon(:final points):
          g
            ..setFillColor(c)
            ..moveTo(points.first.dx, y(points.first.dy));
          for (final p in points.skip(1)) {
            g.lineTo(p.dx, y(p.dy));
          }
          g
            ..closePath()
            ..fillPath();
        case SheetText(:final text, :final at, :final size):
          g
            ..setFillColor(c)
            ..drawString(font, size, text, at.dx, y(at.dy));
      }
    }
  }
  return await doc.save(enableEventLoopBalancing: true);
}
