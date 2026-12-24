import 'dart:html' as html;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/booking.dart';

Future<bool> exportBookingsPdf(List<Booking> bookings) async {
  final logoBytes =
      (await rootBundle.load('assets/moodtrip_logo.png')).buffer.asUint8List();
  final logo = pw.MemoryImage(logoBytes);
  final document = pw.Document();
  final totalSpent =
      bookings.fold<double>(0, (sum, item) => sum + item.totalPrice);
  final totalPeople =
      bookings.fold<int>(0, (sum, item) => sum + item.numberOfPeople);
  final totalDiscount = bookings.fold<double>(
      0, (sum, item) => sum + (item.originalPrice - item.totalPrice));

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            height: 130,
            width: double.infinity,
            child: pw.Image(logo, fit: pw.BoxFit.cover),
          ),
          pw.SizedBox(height: 16),
          pw.Text('MOODTRIP',
              style: pw.TextStyle(
                  fontSize: 25,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0F766E'))),
          pw.Text('Rapport de réservations et de fidélité',
              style: pw.TextStyle(
                  fontSize: 12, color: PdfColor.fromHex('#607373'))),
          pw.Divider(color: PdfColor.fromHex('#E9785D')),
        ],
      ),
      footer: (context) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 16),
        child: pw.Text('MoodTrip • Module 5 • Page ${context.pageNumber}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
      ),
      build: (context) => [
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _summaryBox('Réservations', '${bookings.length}'),
            pw.SizedBox(width: 8),
            _summaryBox('Participants', '$totalPeople'),
            pw.SizedBox(width: 8),
            _summaryBox('Total payé', '${totalSpent.toStringAsFixed(2)} €'),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          color: PdfColor.fromHex('#FFF1EC'),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Avantage fidélité',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('${totalDiscount.toStringAsFixed(2)} € économisés',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#E9785D'))),
            ],
          ),
        ),
        pw.SizedBox(height: 22),
        pw.Text('Détail des réservations',
            style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#153B3B'))),
        pw.SizedBox(height: 8),
        if (bookings.isEmpty)
          pw.Text('Aucune réservation enregistrée.')
        else
          pw.TableHelper.fromTextArray(
            headers: const [
              'Excursion',
              'Personnes',
              'Prix normal',
              'Remise',
              'Total'
            ],
            data: bookings.map((item) {
              final normal =
                  item.originalPrice > 0 ? item.originalPrice : item.totalPrice;
              return [
                item.excursionTitle,
                '${item.numberOfPeople}',
                '${normal.toStringAsFixed(2)} €',
                item.discountPercent > 0 ? '10 %' : '—',
                '${item.totalPrice.toStringAsFixed(2)} €',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration:
                pw.BoxDecoration(color: PdfColor.fromHex('#0F766E')),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellPadding: const pw.EdgeInsets.all(8),
            rowDecoration: const pw.BoxDecoration(
              border:
                  pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
            ),
          ),
        pw.SizedBox(height: 24),
        pw.Text('Merci de voyager avec MoodTrip !',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#0F766E'))),
      ],
    ),
  );

  final bytes = await document.save();
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', 'moodtrip_rapport_reservations.pdf');
  anchor.click();
  html.Url.revokeObjectUrl(url);
  return true;
}

pw.Widget _summaryBox(String label, String value) {
  return pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromHex('#DCE9E4')),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 9, color: PdfColor.fromHex('#607373'))),
          pw.SizedBox(height: 4),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#153B3B'))),
        ],
      ),
    ),
  );
}
