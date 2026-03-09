import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../../data/models/transaction_model.dart';
import '../widgets/main_drawer.dart';
import 'pdf_preview_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Transaksi"),
        backgroundColor: Colors.pink[100],
      ),

      // Hamburger menu
      drawer: const MainDrawer(),

      body: Consumer<TransactionProvider>(
        builder: (context, transProv, child) {
          final transactions = transProv.transactions;

          if (transactions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    "Belum ada transaksi hari ini.",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // --- HEADER OMZET HARI INI ---
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.pink[50],
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Omzet Masuk Hari Ini (DP):",
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      currency.format(transProv.todayRevenue),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                    const Text(
                      "*Hanya menghitung uang DP yang diterima",
                      style: TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              // --- LIST DAFTAR TRANSAKSI ---
              Expanded(
                child: ListView.builder(
                  itemCount: transactions.length,
                  padding: const EdgeInsets.all(10),
                  itemBuilder: (context, index) {
                    final item = transactions[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        // Icon status lunas / belum
                        leading: CircleAvatar(
                          backgroundColor: item.isPaidOff
                              ? Colors.green[100]
                              : Colors.orange[100],
                          child: Icon(
                            item.isPaidOff ? Icons.check : Icons.access_time,
                            color: item.isPaidOff
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                        // Detail transaksi
                        title: Text(
                          item.clientName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(dateFormat.format(item.date)),
                            Text(
                              "${item.items.length} Item - Total: ${currency.format(item.totalPrice)}",
                            ),
                          ],
                        ),

                        // Menu opsi (preview, edit, delete)
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'preview') {
                              _openPreview(context, item);
                            } else if (value == 'edit') {
                              _showEditDialog(
                                context,
                                item,
                              ); // Transaksi asli dari Hive punya key
                            } else if (value == 'delete') {
                              _confirmDelete(context, item);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'preview',
                              child: Row(
                                children: [
                                  Icon(Icons.print, size: 20),
                                  SizedBox(width: 10),
                                  Text("Cetak Ulang"),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 10),
                                  Text("Edit Data"),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Hapus",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 1. Fungsi preview cetak ulang
  void _openPreview(BuildContext context, TransactionModel item) {
    double sisa = item.totalPrice - item.downPayment;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfPreviewPage(
          clientName: item.clientName,
          eventDate: item.date,
          items: item.items,
          total: item.totalPrice,
          dp: item.downPayment,
          sisa: sisa,
        ),
      ),
    );
  }

  // 2. Fungsi edit transaksi
  void _showEditDialog(BuildContext context, TransactionModel item) {
    final nameController = TextEditingController(text: item.clientName);
    // Format DP ke string tanpa desimal
    final dpController = TextEditingController(
      text: item.downPayment.toInt().toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Transaksi"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nama Klien"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Ubah Nominal DP"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                // Update Logic
                double newDp = double.tryParse(dpController.text) ?? 0;
                double total = item
                    .totalPrice; // Total harga barang tidak berubah (asumsi)
                bool lunas = (total - newDp) <= 0;

                // Bikin Object Baru (Karena TransactionModel itu Final)
                final updatedTransaction = TransactionModel(
                  id: item.id,
                  clientName: nameController.text,
                  date: item.date,
                  createdDate: item.createdDate,
                  items: item.items, // Item tetap sama
                  totalPrice: total,
                  downPayment: newDp,
                  isPaidOff: lunas,
                );

                // Simpan ke Hive via Provider
                // item.key adalah ID unik bawaan Hive
                context.read<TransactionProvider>().updateTransaction(
                  item.key,
                  updatedTransaction,
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data berhasil diperbarui!")),
                );
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  // 3. FUNGSI HAPUS (Konfirmasi)
  void _confirmDelete(BuildContext context, TransactionModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Transaksi?"),
        content: Text("Yakin ingin menghapus data milik ${item.clientName}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              // Hapus via Provider
              context.read<TransactionProvider>().deleteTransaction(item.key);
              Navigator.pop(context);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
