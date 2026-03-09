import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../data/models/product_model.dart';
import '../../core/utils/pdf_generator.dart';
import 'pos_page.dart'; // Sesuaikan path jika perlu, misal: '../pages/pos_page.dart'

class PdfPreviewPage extends StatelessWidget {
  final String clientName;
  final DateTime eventDate;
  final List<ProductModel> items;
  final double total;
  final double dp;
  final double sisa;

  const PdfPreviewPage({
    super.key,
    required this.clientName,
    required this.eventDate,
    required this.items,
    required this.total,
    required this.dp,
    required this.sisa,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Preview Nota"),
        backgroundColor: Colors.pink[100],

        // tombol back
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const PosPage()),
              (route) => false, // Hapus semua riwayat halaman sebelumnya
            );
          },
        ),
      ),
      body: PdfPreview(
        // Nama file otomatis saat save
        pdfFileName: "Nota_$clientName.pdf",

        // FITUR PEMBERSIH TOMBOL:
        canChangeOrientation:
            false, // <--- Ini HILANGKAN tombol Toggle Landscape/Portrait
        canDebug: false, // <--- Ini hilangkan tombol debug
        allowSharing: true, // Tombol share tetap ada
        allowPrinting: true, // Tombol print tetap ada
        // Panggil Logic Generator yang tadi
        build: (format) => PdfGenerator.generatePdf(
          format,
          clientName: clientName,
          eventDate: eventDate,
          items: items,
          total: total,
          dp: dp,
          sisa: sisa,
        ),
      ),
    );
  }
}
