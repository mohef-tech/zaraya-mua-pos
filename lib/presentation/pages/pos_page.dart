import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/product_model.dart';
import '../../data/models/transaction_model.dart';
import '../../presentation/providers/product_provider.dart';
import '../../presentation/providers/cart_provider.dart';
import '../../presentation/providers/transaction_provider.dart';
import '../widgets/main_drawer.dart';
import 'pdf_preview_page.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  String selectedCategory = 'Semua';
  final List<String> categories = [
    'Semua',
    'Paket Wedding',
    'MUA',
    'Sewa Gaun',
    'Tambahan',
  ];

  @override
  Widget build(BuildContext context) {
    final productProv = context.watch<ProductProvider>();
    final cartProv = context.watch<CartProvider>();

    // Logic Filter Produk
    final products = selectedCategory == 'Semua'
        ? productProv.products
        : productProv.products
              .where((p) => p.category == selectedCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kasir MUA (Web POS)"),
        backgroundColor: Colors.pink[100],
        actions: [
          // Badge Keranjang (Biar user tau ada isi keranjang saat scroll di atas)
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Center(
              child: Badge(
                label: Text("${cartProv.cartItems.length}"),
                isLabelVisible: cartProv.cartItems.isNotEmpty,
                child: const Icon(Icons.shopping_cart),
              ),
            ),
          ),
        ],
      ),
      drawer: const MainDrawer(),

      // --- LOGIC RESPONSIF BARU ---
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 900;

          if (isMobile) {
            // --- TAMPILAN HP (LONG SCROLL) ---
            // Kita bungkus semua dengan SingleChildScrollView biar bisa scroll panjang
            return SingleChildScrollView(
              child: Column(
                children: [
                  // 1. Bagian Produk (Tanpa Expanded, Tinggi menyesuaikan isi)
                  _buildProductSection(products, isMobile: true),

                  // 2. Pembatas Visual
                  const Divider(thickness: 5, color: Colors.black12),

                  // 3. Bagian Keranjang (Ada di paling bawah)
                  Container(
                    color: Colors.white,
                    child: _buildCartSection(cartProv, isMobile: true),
                  ),
                ],
              ),
            );
          } else {
            // --- TAMPILAN LAPTOP (FIXED KIRI-KANAN) ---
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kiri: Produk (Pakai Expanded biar menuhi layar sisa)
                Expanded(
                  flex: 3,
                  child: _buildProductSection(products, isMobile: false),
                ),
                // Kanan: Keranjang (Lebar tetap)
                Container(
                  width: 400,
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: Colors.black12)),
                    color: Colors.white,
                  ),
                  child: _buildCartSection(cartProv, isMobile: false),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  // --- BAGIAN PRODUK ---
  Widget _buildProductSection(
    List<ProductModel> products, {
    required bool isMobile,
  }) {
    // Widget Grid Produk
    Widget productGrid = products.isEmpty
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text("Produk tidak ditemukan"),
            ),
          )
        : GridView.builder(
            padding: const EdgeInsets.all(10),
            // PENTING UNTUK HP:
            // shrinkWrap: true -> Agar Grid tidak rakus tempat (cuma ambil tinggi sesuai isi)
            // physics: NeverScrollable -> Agar tidak bentrok sama scroll utama
            shrinkWrap: isMobile,
            physics: isMobile
                ? const NeverScrollableScrollPhysics()
                : const ScrollPhysics(),

            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.8,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final currency = NumberFormat.currency(
                locale: 'id_ID',
                symbol: 'Rp ',
                decimalDigits: 0,
              );
              return Card(
                elevation: 2,
                child: InkWell(
                  onTap: () => context.read<CartProvider>().addToCart(product),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currency.format(product.price),
                              style: const TextStyle(color: Colors.pink),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );

    // Layout Gabungan (Filter + Grid)
    return Column(
      children: [
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: categories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: selectedCategory == cat,
                  selectedColor: Colors.pink[100],
                  onSelected: (val) {
                    setState(() => selectedCategory = cat);
                  },
                ),
              );
            }).toList(),
          ),
        ),

        // Logic Tampilan Grid
        // Kalau Mobile: Langsung tampilkan (karena sudah dibungkus scrollview di luar)
        // Kalau Laptop: Bungkus Expanded biar bisa discroll sendiri area ini
        isMobile ? productGrid : Expanded(child: productGrid),
      ],
    );
  }

  // --- BAGIAN KERANJANG ---
  Widget _buildCartSection(CartProvider cartProv, {required bool isMobile}) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // Header
    Widget header = Container(
      padding: const EdgeInsets.all(15),
      color: Colors.pink[50],
      child: const Row(
        children: [
          Icon(Icons.shopping_cart, color: Colors.pink),
          SizedBox(width: 10),
          Text(
            "Keranjang Belanja",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );

    // List Items
    Widget itemList = cartProv.cartItems.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text("Keranjang Kosong")),
          )
        : ListView.builder(
            // PENTING UNTUK HP: Matikan scroll internal
            shrinkWrap: isMobile,
            physics: isMobile
                ? const NeverScrollableScrollPhysics()
                : const ScrollPhysics(),
            itemCount: cartProv.cartItems.length,
            itemBuilder: (context, index) {
              final item = cartProv.cartItems[index];
              return ListTile(
                title: Text(item.name, style: const TextStyle(fontSize: 14)),
                subtitle: Text(
                  currency.format(item.price),
                  style: const TextStyle(color: Colors.pink),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => cartProv.removeFromCart(item),
                ),
              );
            },
          );

    // Footer Total
    Widget footerTotal = Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                currency.format(cartProv.totalPrice),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: cartProv.cartItems.isEmpty
                  ? null
                  : () => _showCheckoutDialog(context),
              child: const Text(
                "PROSES PESANAN",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );

    // Return Gabungan
    if (isMobile) {
      // Versi HP: Tumpuk ke bawah (Header -> List -> Total)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, itemList, footerTotal],
      );
    } else {
      // Versi Laptop: Header tetap, List Expanded, Total tetap di bawah
      return Column(
        children: [
          header,
          Expanded(child: itemList),
          footerTotal,
        ],
      );
    }
  }

  // --- FUNGSI CHECKOUT ---
  void _showCheckoutDialog(BuildContext context) {
    final cartProv = context.read<CartProvider>();
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');

    final nameController = TextEditingController();
    final dpController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            String cleanDp = dpController.text.replaceAll(
              RegExp(r'[^0-9]'),
              '',
            );
            double dpValue = double.tryParse(cleanDp) ?? 0;
            double total = cartProv.totalPrice;
            double sisa = total - dpValue;

            return AlertDialog(
              contentPadding: const EdgeInsets.all(20),
              title: const Center(
                child: Text(
                  "Detail Pesanan",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "Nama Klien",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Tanggal Acara",
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                          hintText: dateFormat.format(selectedDate),
                        ),
                        controller: TextEditingController(
                          text: dateFormat.format(selectedDate),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null)
                            setState(() => selectedDate = picked);
                        },
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: dpController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        decoration: const InputDecoration(
                          labelText: "Nominal DP",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.payments, color: Colors.green),
                          helperText: "Ketik angka saja, titik otomatis",
                        ),
                        onChanged: (string) {
                          string = string.replaceAll(RegExp(r'[^0-9]'), '');
                          if (string.isNotEmpty) {
                            String formatted = NumberFormat.currency(
                              locale: 'id_ID',
                              symbol: '',
                              decimalDigits: 0,
                            ).format(double.parse(string)).trim();
                            dpController.value = TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(
                                offset: formatted.length,
                              ),
                            );
                          }
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 25),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.pink[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Total Tagihan"),
                                Text(
                                  currency.format(total),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("DP Masuk"),
                                Text(
                                  "- ${currency.format(dpValue)}",
                                  style: const TextStyle(color: Colors.green),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Sisa Kekurangan"),
                                Text(
                                  currency.format(sisa),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: sisa <= 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (nameController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Nama Klien wajib diisi!"),
                        ),
                      );
                      return;
                    }
                    final newTransaction = TransactionModel(
                      id: const Uuid().v4(),
                      clientName: nameController.text,
                      date: selectedDate,
                      createdDate: DateTime.now(),
                      items: List.from(cartProv.cartItems),
                      totalPrice: total,
                      downPayment: dpValue,
                      isPaidOff: sisa <= 0,
                    );
                    context.read<TransactionProvider>().saveTransaction(
                      newTransaction,
                    );
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PdfPreviewPage(
                          clientName: nameController.text,
                          eventDate: selectedDate,
                          items: newTransaction.items,
                          total: total,
                          dp: dpValue,
                          sisa: sisa,
                        ),
                      ),
                    );
                  },
                  child: const Text("CETAK NOTA"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
