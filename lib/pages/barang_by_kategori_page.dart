// Dibuat oleh Beta Julian

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'detail_barang_page.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'tambah_barang_page.dart';

class BarangByKategoriPage extends StatefulWidget {
  final int kategoriId;
  final String kategoriNama;

  const BarangByKategoriPage({
    super.key,
    required this.kategoriId,
    required this.kategoriNama,
  });

  @override
  State<BarangByKategoriPage> createState() => _BarangByKategoriPageState();
}

class _BarangByKategoriPageState extends State<BarangByKategoriPage> {
  List<dynamic> barangList = [];
  List<dynamic> filteredList = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadBarang();
    searchController.addListener(_onSearchChanged);
  }

  void loadBarang() async {
    final data = await ApiService.getBarangByKategori(widget.kategoriId);
    setState(() {
      barangList = data;
      filteredList = data;
      isLoading = false;
    });
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredList = barangList.where((barang) {
        final nama = barang['nama_barang']?.toLowerCase() ?? '';
        return nama.contains(query);
      }).toList();
    });
  }

  Future<void> _cetakPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: [
              pw.Text('Data Barang - ${widget.kategoriNama}', style: pw.TextStyle(fontSize: 18)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['ID', 'Nama', 'Merk', 'Jumlah', 'Lokasi'],
                data: filteredList.map((barang) {
                  return [
                    barang['id_barang'].toString(),
                    barang['nama_barang'],
                    barang['merk_model'],
                    barang['jumlah_tercatat'].toString(),
                    barang['lokasi'],
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  void _printLangsung() async {
    await _cetakPDF();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Barang: ${widget.kategoriNama}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TambahBarangPage(
                    kategoriId: widget.kategoriId,
                    kategoriNama: widget.kategoriNama,
                    ),
                ),
              ).then((_) => loadBarang()); // untuk reload data setelah tambah barang
            },
            tooltip: 'Tambah Barang',
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _cetakPDF,
            tooltip: 'Export PDF',
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _printLangsung,
            tooltip: 'Print',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'Cari barang...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final barang = filteredList[index];
                      return Card(
                        child: ListTile(
                          title: Text(barang['nama_barang'] ?? ''),
                          subtitle: Text('Merk: ${barang['merk_model'] ?? '-'}'),
                          trailing: Text('Jumlah: ${barang['jumlah_tercatat']}'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailBarangPage(barang: barang),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
