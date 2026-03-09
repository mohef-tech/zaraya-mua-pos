import 'package:hive/hive.dart';
import 'product_model.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 1)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String clientName;

  @HiveField(2)
  final DateTime date; // Ini TANGGAL ACARA

  @HiveField(3)
  final List<ProductModel> items;

  @HiveField(4)
  final double totalPrice;

  @HiveField(5)
  final double downPayment;

  @HiveField(6)
  final bool isPaidOff;

  @HiveField(7) // <--- FIELD BARU
  final DateTime? createdDate; // Ini TANGGAL BAYAR/TRANSAKSI

  TransactionModel({
    required this.id,
    required this.clientName,
    required this.date,
    required this.items,
    required this.totalPrice,
    required this.downPayment,
    required this.isPaidOff,
    this.createdDate, // <--- Tambahkan di constructor (Opsional biar data lama gak error)
  });
}
