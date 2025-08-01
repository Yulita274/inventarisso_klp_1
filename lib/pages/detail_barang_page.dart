// Dibuat oleh Beta Julian

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'edit_barang_page.dart';

class DetailBarangPage extends StatefulWidget {
  final Map<String, dynamic> barang;

  const DetailBarangPage({super.key, required this.barang});

  @override
  State<DetailBarangPage> createState() => _DetailBarangPageState();
}

class _DetailBarangPageState extends State<DetailBarangPage> {
  late Map<String, dynamic> _barang;

  @override
  void initState() {
    super.initState();
    _barang = Map<String, dynamic>.from(widget.barang); // supaya bisa diubah setelah edit
  }

  void _hapusBarang(BuildContext context) async {
    final konfirmasi = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: const Text('Apakah kamu yakin ingin menghapus barang ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      final sukses = await ApiService.hapusBarang(_barang['id_barang']);
      if (sukses) {
        Navigator.pop(context, true); // kembali ke list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang berhasil dihapus')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus barang')),
        );
      }
    }
  }

  void _editBarang(BuildContext context) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditBarangPage(barang: _barang),
      ),
    );

    if (hasil == true) {
      // Ambil data terbaru dari API setelah edit
      final updated = await ApiService.getBarangById(_barang['id_barang']);
      if (updated != null) {
        setState(() {
          _barang = updated;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data barang diperbarui')),
        );
      }
    }
  }

  Widget _buildDetail(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label: ',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Expanded(child: Text(value)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategoriNama = _barang['kategoris']?['nama_kategori'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _hapusBarang(context),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editBarang(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildDetail('ID', _barang['id_barang']?.toString() ?? '-'),
            _buildDetail('Nama Barang', _barang['nama_barang'] ?? '-'),
            _buildDetail('Merk / Model', _barang['merk_model'] ?? '-'),
            _buildDetail('Jumlah Tercatat', _barang['jumlah_tercatat']?.toString() ?? '0'),
            _buildDetail('Jumlah Fisik', _barang['jumlah_fisik']?.toString() ?? '0'),
            _buildDetail('Kondisi', _barang['kondisi'] ?? '-'),
            _buildDetail('Lokasi', _barang['lokasi'] ?? '-'),
            _buildDetail('Keterangan', _barang['keterangan'] ?? '-'),
            if (kategoriNama == 'Peralatan Elektronik')
              _buildDetail('Pemilik / Pengguna', _barang['pemilik'] ?? '-'),
          ],
        ),
      ),
    );
  }
}
