import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/product_model.dart';
import 'package:uuid/uuid.dart';

class ProductProvider with ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  // Constructor: Langsung load data pas dipanggil
  ProductProvider() {
    loadProducts();
  }

  void loadProducts() {
    final box = Hive.box<ProductModel>('products');

    // Cek: Kalau database kosong, kita isi data pancingan (Seed Data)
    if (box.isEmpty) {
      _seedInitialData(box);
    } else {
      _products = box.values.toList();
      notifyListeners();
    }
  }

  // Fungsi buat nambah data palsu otomatis (Biar gak capek input)
  void _seedInitialData(Box<ProductModel> box) {
    var uuid = const Uuid();

    final initialData = [
      ProductModel(
        id: uuid.v4(),
        name: 'Paket Akad Only',
        price: 1500000,
        category: 'Paket',
      ),
      ProductModel(
        id: uuid.v4(),
        name: 'Paket Resepsi A',
        price: 3000000,
        category: 'Paket',
      ),
      ProductModel(
        id: uuid.v4(),
        name: 'Paket Resepsi B (Sultan)',
        price: 5000000,
        category: 'Paket',
      ),
      ProductModel(
        id: uuid.v4(),
        name: 'Sewa Softlens',
        price: 50000,
        category: 'Add-on',
      ),
      ProductModel(
        id: uuid.v4(),
        name: 'Pasang Kuku Palsu',
        price: 100000,
        category: 'Add-on',
      ),
      ProductModel(
        id: uuid.v4(),
        name: 'Transport Luar Kota',
        price: 250000,
        category: 'Add-on',
      ),
    ];

    box.addAll(initialData); // Simpan ke Hive
    _products = initialData; // Update List di memori
    notifyListeners(); // Kabari UI
  }
}
