import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';

class CartProvider with ChangeNotifier {
  final List<ProductModel> _cartItems = [];

  List<ProductModel> get cartItems => _cartItems;

  // Hitung Total Belanja
  double get totalPrice {
    return _cartItems.fold(0, (sum, item) => sum + item.price);
  }

  // Tambah Barang ke Keranjang
  void addToCart(ProductModel product) {
    _cartItems.add(product);
    notifyListeners();
  }

  // Hapus Barang dari Keranjang
  void removeFromCart(ProductModel product) {
    _cartItems.remove(product);
    notifyListeners();
  }

  // Reset (Habis Transaksi Selesai)
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
