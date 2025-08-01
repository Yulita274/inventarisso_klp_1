// Dibuat oleh Indah Sri Supanda

import 'package:flutter/material.dart';
import 'barang_by_kategori_page.dart';

class KategoriSidebarPage extends StatelessWidget {
  const KategoriSidebarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> kategoriList = [
      {
        'id': 1,
        'nama': 'ATK (Alat Tulis Kantor)',
        'icon': Icons.category,
      },
      {
        'id': 2,
        'nama': 'Peralatan Elektronik',
        'icon': Icons.devices,
      },
      {
        'id': 3,
        'nama': 'Peralatan Jaringan Dan IT',
        'icon': Icons.network_check,
      },
      {
        'id': 4,
        'nama': 'Inventaris Kantor',
        'icon': Icons.chair_alt,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori Inventaris'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: kategoriList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final kategori = kategoriList[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BarangByKategoriPage(
                      kategoriId: kategori['id'],
                      kategoriNama: kategori['nama'],
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 146, 209, 237),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 247, 226, 226),
                      blurRadius: 4,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(kategori['icon'], size: 48, color: Colors.blue[900]),
                    const SizedBox(height: 12),
                    Text(
                      kategori['nama'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(221, 46, 23, 129),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
