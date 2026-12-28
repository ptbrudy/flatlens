import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../core/number_input.dart';
import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';

class PdfExportService {
  static final PdfColor _ink = PdfColor.fromHex('#10283A');
  static final PdfColor _muted = PdfColor.fromHex('#4F6575');
  static final PdfColor _amber = PdfColor.fromHex('#7A5000');
  static final PdfColor _teal = PdfColor.fromHex('#1F6F54');
  static final PdfColor _terra = PdfColor.fromHex('#B23A26');
  static final PdfColor _paper = PdfColor.fromHex('#EAF0F2');
  static final PdfColor _border = PdfColor.fromHex('#C9D5DB');

  /// The PDF format's own fonts lack €, dashes and many accents, so the app's
  /// typeface is embedded instead.
  static Future<pw.Document> _newDocument() async {
    final regular = await rootBundle.load('assets/fonts/Archivo-400Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/Archivo-700Bold.ttf');
    return pw.Document(
      theme: pw.ThemeData.withFont(base: pw.Font.ttf(regular), bold: pw.Font.ttf(bold)),
    );
  }

  /// Drops emoji, which the embedded font cannot draw.
  static String _pdfSafe(String text) => text.replaceAll(
        RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]', unicode: true),
        '',
      );

  /// Generates a complete architectural inspection report PDF.
  static Future<Uint8List> buildInspectionReportBytes({
    required FlatVisit visit,
    required AppSettings settings,
    required String reportTitle,
    required String scoreLabel,
    required String costSectionTitle,
    required String advertisedRentLabel,
    required String realMonthlyLabel,
    required String moveInCashLabel,
    required String areaLabel,
    required String solarSectionTitle,
    required String summerLabel,
    required String winterLabel,
    required String noiseSectionTitle,
    required String closedLabel,
    required String openLabel,
    required String checklistSectionTitle,
    required String photosSectionTitle,
    required String Function(ChecklistItem item) checklistLabelFor,
    required String Function(CheckRating rating) ratingLabelFor,
    required String Function(PhotoTag tag) photoTagLabelFor,
    required String notesLabel,
    required String Function(String direction) directionLabelFor,
    required String Function(VisitQuestion question) questionLabelFor,
    required String questionsTitle,
    required String prosTitle,
    required String consTitle,
  }) async {
    final doc = await _newDocument();
    final scores = ScoringEngine.evaluate(visit, settings);
    final solar = SolarEngine.forVisit(visit);
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm');
    final images =
        (await _loadPhotoImages(visit.photos)).where((item) => item.image != null).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => <pw.Widget>[
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _paper,
              border: pw.Border.all(color: _border),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: <pw.Widget>[
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        'FlatLens, $reportTitle',
                        style: pw.TextStyle(fontSize: 9, color: _muted),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        _pdfSafe(visit.title),
                        style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _ink),
                      ),
                      if (visit.address.isNotEmpty || visit.neighborhood.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 3),
                          child: pw.Text(
                            <String>[visit.address, visit.neighborhood]
                                .where((s) => s.isNotEmpty)
                                .join(', '),
                            style: pw.TextStyle(fontSize: 10, color: _muted),
                          ),
                        ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        dateFmt.format(visit.updatedAt),
                        style: pw.TextStyle(fontSize: 8.5, color: _muted),
                      ),
                    ],
                  ),
                ),
                pw.Container(
                  width: 64,
                  height: 64,
                  decoration: pw.BoxDecoration(
                    shape: pw.BoxShape.circle,
                    border: pw.Border.all(
                      color: (scores.total ?? 0) >= 75
                          ? _teal
                          : (scores.total ?? 0) >= 50
                              ? _amber
                              : _terra,
                      width: 4,
                    ),
                  ),
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: <pw.Widget>[
                      pw.Text(
                        scores.total?.round().toString() ?? '—',
                        style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _ink),
                      ),
                      pw.Text(
                        scoreLabel,
                        style: pw.TextStyle(fontSize: 7, color: _muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Cost & Specs
          _sectionTitle(costSectionTitle),
          pw.SizedBox(height: 6),
          pw.Row(
            children: <pw.Widget>[
              _metricBox(advertisedRentLabel, settings.formatMoney(visit.advertisedRent)),
              pw.SizedBox(width: 8),
              _metricBox(realMonthlyLabel, settings.formatMoney(visit.realMonthlyCost), highlight: true),
              pw.SizedBox(width: 8),
              _metricBox(moveInCashLabel, settings.formatMoney(visit.moveInCashNeeded)),
              pw.SizedBox(width: 8),
              _metricBox(
                areaLabel,
                visit.areaSqm > 0 ? settings.formatArea(visit.areaSqm) : '—',
              ),
            ],
          ),
          pw.SizedBox(height: 14),

          // Solar & Noise side-by-side
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _border),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        solarSectionTitle,
                        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _amber),
                      ),
                      pw.SizedBox(height: 6),
                      if (solar != null) ...<pw.Widget>[
                        pw.Text(
                          visit.windows
                              .map((w) => '${directionLabelFor(SolarEngine.cardinalFromDegrees(w.azimuth))} (${w.azimuth.round()}°)')
                              .join(', '),
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          _pdfSafe(
                            '$summerLabel: ${Figures.hours(solar.summerHours)} ${solar.summer.ranges.isEmpty ? '' : '(${solar.summer.ranges.map((r) => r.formatted).join(', ')})'}',
                          ),
                          style: pw.TextStyle(fontSize: 9.5, color: _ink),
                        ),
                        pw.Text(
                          _pdfSafe(
                            '$winterLabel: ${Figures.hours(solar.winterHours)} ${solar.winter.ranges.isEmpty ? '' : '(${solar.winter.ranges.map((r) => r.formatted).join(', ')})'}',
                          ),
                          style: pw.TextStyle(fontSize: 9.5, color: _ink),
                        ),
                      ] else
                        pw.Text('—', style: pw.TextStyle(fontSize: 10, color: _muted)),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _border),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        noiseSectionTitle,
                        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _teal),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        '$closedLabel: ${visit.closedWindowAvgDb != null ? '${visit.closedWindowAvgDb!.round()} dB (max ${visit.closedWindowPeakDb?.round() ?? '-'})' : '—'}',
                        style: pw.TextStyle(fontSize: 9.5, color: _ink),
                      ),
                      pw.Text(
                        '$openLabel: ${visit.openWindowAvgDb != null ? '${visit.openWindowAvgDb!.round()} dB (max ${visit.openWindowPeakDb?.round() ?? '-'})' : '—'}',
                        style: pw.TextStyle(fontSize: 9.5, color: _ink),
                      ),
                      if (visit.insulationDeltaDb != null)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 3),
                          child: pw.Text(
                            'Delta: -${visit.insulationDeltaDb!.round()} dB',
                            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _teal),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),

          // Checklist
          _sectionTitle(checklistSectionTitle),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: _border, width: 0.6),
            children: settings.visibleChecklist.map((item) {
              final rating = visit.ratingFor(item.key);
              final badgeColor = switch (rating) {
                CheckRating.good => _teal,
                CheckRating.fair => _amber,
                CheckRating.poor => _terra,
                CheckRating.unknown => _muted,
              };
              return pw.TableRow(
                children: <pw.Widget>[
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    child: pw.Text(_pdfSafe(checklistLabelFor(item)), style: pw.TextStyle(fontSize: 9, color: _ink)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    child: pw.Text(
                      ratingLabelFor(rating),
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: badgeColor),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),

          for (final list in <(String, List<String>)>[
            (prosTitle, visit.pros),
            (consTitle, visit.cons),
          ])
            if (list.$2.isNotEmpty) ...<pw.Widget>[
              pw.SizedBox(height: 14),
              _sectionTitle(list.$1),
              pw.SizedBox(height: 4),
              ...list.$2.map(
                (text) => pw.Text('– ${_pdfSafe(text)}', style: pw.TextStyle(fontSize: 9.5, color: _ink)),
              ),
            ],

          if (visit.allQuestions.any((q) => q.isAnswered)) ...<pw.Widget>[
            pw.SizedBox(height: 14),
            _sectionTitle(questionsTitle),
            pw.SizedBox(height: 4),
            ...visit.allQuestions.where((q) => q.isAnswered).map(
                  (q) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 5),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text(
                          _pdfSafe(questionLabelFor(q)),
                          style: pw.TextStyle(fontSize: 8.5, color: _muted),
                        ),
                        pw.Text(_pdfSafe(q.answer), style: pw.TextStyle(fontSize: 9.5, color: _ink)),
                      ],
                    ),
                  ),
                ),
          ],

          if (visit.notes.trim().isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 14),
            _sectionTitle(notesLabel),
            pw.SizedBox(height: 4),
            pw.Text(_pdfSafe(visit.notes), style: pw.TextStyle(fontSize: 9.5, color: _ink)),
          ],

          if (images.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 16),
            _sectionTitle(photosSectionTitle),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 10,
              runSpacing: 10,
              children: images.map((item) {
                return pw.Container(
                  width: 255,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _border),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Image(item.image!, width: 255, height: 155, fit: pw.BoxFit.cover),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: <pw.Widget>[
                            pw.Text(
                              '${photoTagLabelFor(item.photo.tag)}, ${dateFmt.format(item.photo.capturedAt)}',
                              style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: _muted),
                            ),
                            if (item.photo.note.isNotEmpty)
                              pw.Text(_pdfSafe(item.photo.note), style: pw.TextStyle(fontSize: 8.5, color: _ink)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  /// Generates a focused deposit handover PDF containing defect & utility meter photos with timestamps.
  static Future<Uint8List> buildDepositHandoverBytes({
    required FlatVisit visit,
    required String title,
    required String subtitle,
    required String noDefectsLabel,
    required String photoMissingLabel,
    required String Function(PhotoTag tag) photoTagLabelFor,
  }) async {
    final doc = await _newDocument();
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm:ss');
    final handoverPhotos = visit.photos
        .where((p) => p.tag == PhotoTag.defect || p.tag == PhotoTag.utility)
        .toList();
    final images = await _loadPhotoImages(handoverPhotos);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => <pw.Widget>[
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _paper,
              border: pw.Border.all(color: _terra, width: 1.2),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _terra),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  _pdfSafe(visit.title),
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _ink),
                ),
                if (visit.address.isNotEmpty)
                  pw.Text(_pdfSafe(visit.address), style: pw.TextStyle(fontSize: 10, color: _muted)),
                pw.SizedBox(height: 4),
                pw.Text(subtitle, style: pw.TextStyle(fontSize: 8.5, color: _muted)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          if (images.isEmpty)
            pw.Text(noDefectsLabel, style: pw.TextStyle(fontSize: 11, color: _muted))
          else
            ...images.map(
              (item) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 14),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    item.image == null
                        ? pw.Container(
                            width: 220,
                            height: 60,
                            alignment: pw.Alignment.center,
                            color: _paper,
                            child: pw.Text(
                              photoMissingLabel,
                              style: pw.TextStyle(fontSize: 9, color: _muted),
                            ),
                          )
                        : pw.Image(item.image!, width: 220, height: 150, fit: pw.BoxFit.contain),
                    pw.SizedBox(width: 14),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: <pw.Widget>[
                          pw.Text(
                            photoTagLabelFor(item.photo.tag),
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: item.photo.tag == PhotoTag.defect ? _terra : _teal,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            dateFmt.format(item.photo.capturedAt),
                            style: pw.TextStyle(fontSize: 9, color: _muted),
                          ),
                          pw.SizedBox(height: 8),
                          pw.Text(
                            item.photo.note.isNotEmpty ? _pdfSafe(item.photo.note) : '—',
                            style: pw.TextStyle(fontSize: 10, color: _ink),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> sharePdfBytes(Uint8List bytes, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final file = File(p.join(tempDir.path, safeName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
      ),
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.only(bottom: 3),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _border, width: 1)),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink),
      ),
    );
  }

  static pw.Widget _metricBox(String label, String value, {bool highlight = false}) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: highlight ? _paper : PdfColors.white,
          border: pw.Border.all(color: highlight ? _amber : _border),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Text(label, style: pw.TextStyle(fontSize: 7.5, color: _muted)),
            pw.SizedBox(height: 3),
            pw.Text(
              _pdfSafe(value),
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: _ink),
            ),
          ],
        ),
      ),
    );
  }

  /// Keeps unreadable photos with a null image, so that the handover record can
  /// say one is missing instead of claiming there was no defect.
  static Future<List<({VisitPhoto photo, pw.MemoryImage? image})>> _loadPhotoImages(
    List<VisitPhoto> photos,
  ) async {
    final result = <({VisitPhoto photo, pw.MemoryImage? image})>[];
    for (final photo in photos) {
      pw.MemoryImage? image;
      try {
        image = pw.MemoryImage(await File(photo.filePath).readAsBytes());
      } catch (_) {
        image = null;
      }
      result.add((photo: photo, image: image));
    }
    return result;
  }
}
