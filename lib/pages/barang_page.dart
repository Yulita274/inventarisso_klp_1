// Dibuat oleh Beta Julian

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'detail_barang_page.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  List<dynamic> barangList = [];
  List<dynamic> filteredBarangList = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadBarang();
    searchController.addListener(_onSearchChanged);
  }

  void loadBarang() async {
    final data = await ApiService.getBarang();
    setState(() {
      barangList = data;
      filteredBarangList = data;
      isLoading = false;
    });
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredBarangList = barangList.where((barang) {
        final nama = barang['nama_barang']?.toLowerCase() ?? '';
        return nama.contains(query);
      }).toList();
    });
  }

  Future<void> _cetakPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Data Barang', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                context: context,
                headers: ['ID', 'Nama', 'Merk', 'Jumlah', 'Lokasi'],
                data: filteredBarangList.map((barang) {
                  return [
                    barang['id_barang'].toString(),
                    barang['nama_barang'] ?? '-',
                    barang['merk_model'] ?? '-',
                    barang['jumlah_tercatat'].toString(),
                    barang['lokasi'] ?? '-',
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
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
        title: const Text('Daftar Barang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _cetakPDF(), // <-- dipastikan async-compatible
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
                    itemCount: filteredBarangList.length,
                    itemBuilder: (context, index) {
                      final barang = filteredBarangList[index];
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
