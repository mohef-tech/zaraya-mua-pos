import 'package:flutter/material.dart';
import '../pages/pos_page.dart';
import '../pages/history_page.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.pink),
            accountName: Text(
              "Admin NOER",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text("admin@mua.com"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.pink),
            ),
          ),

          // MENU 1: KASIR
          ListTile(
            leading: const Icon(Icons.point_of_sale),
            title: const Text('Kasir'),
            onTap: () {
              Navigator.pop(context); // Tutup drawer
              // Cek: Kalau kita sudah di halaman Kasir, jangan pindah halaman
              if (context.widget.runtimeType != PosPage) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const PosPage()),
                );
              }
            },
          ),

          // MENU 2: RIWAYAT
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Riwayat & Laporan'),
            onTap: () {
              Navigator.pop(context);
              // Cek: Kalau sudah di History, jangan pindah
              if (context.widget.runtimeType != HistoryPage) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              }
            },
          ),

          const Divider(),

          // MENU 3: PENGATURAN (Coming Soon)
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Menu Pengaturan Segera Hadir!")),
              );
            },
          ),
        ],
      ),
    );
  }
}
