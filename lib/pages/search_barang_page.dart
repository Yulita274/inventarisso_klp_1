// Dibuat oleh Indah Sri Supanda

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'detail_barang_page.dart';

class SearchBarangPage extends StatefulWidget {
  const SearchBarangPage({super.key});

  @override
  State<SearchBarangPage> createState() => _SearchBarangPageState();
}

class _SearchBarangPageState extends State<SearchBarangPage> {
  List<dynamic> allBarang = [];
  List<dynamic> hasilPencarian = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ambilDataBarang();
  }

  void _ambilDataBarang() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getBarang();
    setState(() {
      allBarang = data;
      hasilPencarian = data;
      _isLoading = false;
    });
  }

  void _filterBarang(String keyword) {
    final lowerKeyword = keyword.toLowerCase();
    setState(() {
      hasilPencarian = allBarang.where((barang) {
        final nama = barang['nama_barang']?.toLowerCase() ?? '';
        final id = barang['id_barang'].toString();
        final kategori = barang['kategoris']?['nama_kategori']?.toLowerCase() ?? '';
        return nama.contains(lowerKeyword) || id.contains(lowerKeyword) || kategori.contains(lowerKeyword);
      }).toList();
    });
  }

  void _keDetailBarang(Map<String, dynamic> barang) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailBarangPage(barang: barang),
      ),
    );

    if (result == true) {
      _ambilDataBarang(); // refresh jika kembali dari edit/hapus
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian Barang'),
        backgroundColor: const Color.fromARGB(255, 25, 130, 216),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _filterBarang,
              decoration: InputDecoration(
                labelText: 'Cari barang...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : hasilPencarian.isEmpty
                    ? const Center(child: Text('Tidak ada barang ditemukan.'))
                    : ListView.builder(
                        itemCount: hasilPencarian.length,
                        itemBuilder: (context, index) {
                          final barang = hasilPencarian[index];
                          return ListTile(
                            leading: const Icon(Icons.inventory_2),
                            title: Text(barang['nama_barang']),
                            subtitle: Text(
                              'ID: ${barang['id_barang']} | '
                              'kategoris: ${barang['kategoris']['nama_kategori']}\n'
                              'Lokasi: ${barang['lokasi']}',
                            ),
                            isThreeLine: true,
                            onTap: () => _keDetailBarang(barang),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
