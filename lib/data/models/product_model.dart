import 'package:hive/hive.dart';

part 'product_model.g.dart'; // Ini nanti merah, biarkan dulu.

@HiveType(typeId: 0) // ID unik untuk Hive
class ProductModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final String category; // "Paket" atau "Add-on"

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  });
}
