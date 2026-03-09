import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/models/product_model.dart';

class PdfGenerator {
  // Fungsi ini HANYA mengembalikan data PDF (Uint8List), tidak menampilkan UI
  static Future<Uint8List> generatePdf(
    PdfPageFormat format, {
    required String clientName,
    required DateTime eventDate,
    required List<ProductModel> items,
    required double total,
    required double dp,
    required double sisa,
  }) async {
    final pdf = pw.Document();
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFmt = DateFormat('dd MMMM yyyy', 'id_ID');

    // Load Font
    final font = await PdfGoogleFonts.nunitoRegular();
    final fontBold = await PdfGoogleFonts.nunitoBold();

    final bool isSmall = format.width < 300;
    final double titleSize = isSmall ? 18 : 24;
    final double bodySize = isSmall ? 10 : 12;
    final double headerSize = isSmall ? 12 : 14;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            // --- HEADER ---
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    "MUA EXCLUSIVE WEDDING",
                    style: pw.TextStyle(font: fontBold, fontSize: titleSize),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.Text(
                    "Jl. Mawar No. 10, Surabaya",
                    style: pw.TextStyle(font: font, fontSize: bodySize),
                  ),
                  pw.Text(
                    "WA: 0812-3456-7890",
                    style: pw.TextStyle(font: font, fontSize: bodySize),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Divider(),
                ],
              ),
            ),

            // --- INFO KLIEN ---
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Klien: $clientName",
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: headerSize,
                        ),
                      ),
                      pw.Text(
                        "Acara: ${dateFmt.format(eventDate)}",
                        style: pw.TextStyle(font: font, fontSize: bodySize),
                      ),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Tgl Cetak:",
                      style: pw.TextStyle(font: font, fontSize: 8),
                    ),
                    pw.Text(
                      dateFmt.format(DateTime.now()),
                      style: pw.TextStyle(font: font, fontSize: 8),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 15),

            // --- TABEL ITEM ---
            pw.Table.fromTextArray(
              border: null,
              headerStyle: pw.TextStyle(
                font: fontBold,
                color: PdfColors.white,
                fontSize: bodySize,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.pink500,
              ),
              cellHeight: 25,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
              },
              cellStyle: pw.TextStyle(font: font, fontSize: bodySize),
              headers: ['Layanan', 'Harga'],
              data: items.map((item) {
                return [item.name, currency.format(item.price)];
              }).toList(),
            ),
            pw.Divider(),

            // --- TOTAL ---
            pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.SizedBox(height: 5),
                  pw.Text(
                    "Total: ${currency.format(total)}",
                    style: pw.TextStyle(font: fontBold, fontSize: headerSize),
                  ),
                  pw.Text(
                    "DP: - ${currency.format(dp)}",
                    style: pw.TextStyle(
                      font: font,
                      color: PdfColors.green,
                      fontSize: bodySize,
                    ),
                  ),
                  pw.Divider(),
                  pw.Text(
                    "Sisa: ${currency.format(sisa)}",
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: headerSize + 2,
                      color: PdfColors.red,
                    ),
                  ),
                ],
              ),
            ),

            // --- FOOTER ---
            pw.SizedBox(height: 20),
            pw.Center(
              child: pw.Text(
                "Terima Kasih",
                style: pw.TextStyle(
                  font: font,
                  fontSize: 10,
                  color: PdfColors.grey,
                ),
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}
