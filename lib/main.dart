import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart'; // Jangan lupa ini
import 'package:intl/date_symbol_data_local.dart'; // <--- Tambahkan ini
import 'package:path_provider/path_provider.dart';

// Import Model & Provider
import 'data/models/product_model.dart';
import 'data/models/transaction_model.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/pages/pos_page.dart';
import 'presentation/providers/transaction_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi penyimpanan Hive di device
  // A jika di web dan mobile, biarkan default (tidak perlu set path)
  if (kIsWeb) {
    await Hive.initFlutter();
  } else {
    // B. JIKA DI DESKTOP / HP (Windows/Android)
    // Simpan di folder Documents biar file tidak hilang saat debug ulang
    final appDocumentDir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(appDocumentDir.path);
  }

  // 2. Inisialisasi Format Tanggal Indonesia (Solusi Error tadi)
  await initializeDateFormatting('id_ID', null);

  // 3. Daftarkan Adapter
  Hive.registerAdapter(ProductModelAdapter());
  Hive.registerAdapter(TransactionModelAdapter());

  // 4. Buka Box Database
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<TransactionModel>('transactions');

  // 5. Jalankan App dengan MultiProvider
  runApp(
    MultiProvider(
      providers: [
        // Daftarkan Provider di sini
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),

        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      // Child ini WAJIB ada di sini
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MUA POS System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const PosPage(), // Halaman awal Kasir
    );
  }
}


// Tapi, data AKAN HILANG jika kamu melakukan "Clear History/Cache" di Chrome atau membuka aplikasinya di Incognito Mode.