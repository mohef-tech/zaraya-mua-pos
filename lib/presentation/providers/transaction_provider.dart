import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/transaction_model.dart';

class TransactionProvider with ChangeNotifier {
  Box<TransactionModel>? _box;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  // Constructor: Langsung buka database
  TransactionProvider() {
    _init();
  }

  Future<void> _init() async {
    _box = Hive.box<TransactionModel>('transactions');
    _loadTransactions();
  }

  void _loadTransactions() {
    if (_box != null) {
      // Ambil data, urutkan dari yang terbaru (reverse)
      _transactions = _box!.values.toList().reversed.toList();
      notifyListeners();
    }
  }

  // Fungsi SIMPAN TRANSAKSI
  Future<void> saveTransaction(TransactionModel transaction) async {
    if (_box == null) return;

    await _box!.add(transaction); // Masukkan ke Hive
    _loadTransactions(); // Refresh list di layar

    print(
      "Transaksi berhasil disimpan! Total sekarang: ${_transactions.length}",
    );
  }

  // Hitung Total Omzet Hari Ini (Bonus Fitur)
  double get todayRevenue {
    final now = DateTime.now();
    return _transactions
        .where((t) {
          // Gunakan createdDate. Kalau kosong (data lama), pakai t.date sebagai cadangan.
          final transDate = t.createdDate ?? t.date;

          return transDate.year == now.year &&
              transDate.month == now.month &&
              transDate.day == now.day;
        })
        .fold(0, (sum, item) => sum + item.downPayment);
  }

  // Fungsi HAPUS TRANSAKSI
  Future<void> deleteTransaction(int index) async {
    if (_box == null) return;

    final transactionToDelete = _transactions[index];
    final keyToDelete = transactionToDelete.key;

    await _box!.delete(keyToDelete); // Hapus dari Hive
    _loadTransactions(); // Refresh list di layar

    print(
      "Transaksi berhasil dihapus! Total sekarang: ${_transactions.length}",
    );
  }

  // Fungsi UPDATE TRANSAKSI
  Future<void> updateTransaction(
    dynamic key,
    TransactionModel newTransaction,
  ) async {
    if (_box == null) return;

    await _box!.put(key, newTransaction); // Update di Hive
    _loadTransactions(); // Refresh list di layar

    print(
      "Transaksi berhasil diperbarui! Total sekarang: ${_transactions.length}",
    );
  }
}
