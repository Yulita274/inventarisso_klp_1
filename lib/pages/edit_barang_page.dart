// Dibuat oleh Beta Julian

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EditBarangPage extends StatefulWidget {
  final Map<String, dynamic> barang;

  const EditBarangPage({super.key, required this.barang});

  @override
  State<EditBarangPage> createState() => _EditBarangPageState();
}

class _EditBarangPageState extends State<EditBarangPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController namaController;
  late TextEditingController merkController;
  late TextEditingController jumlahTercatatController;
  late TextEditingController jumlahFisikController;
  late TextEditingController kondisiController;
  late TextEditingController keteranganController;
  late TextEditingController pemilikController;

  late String? selectedLokasi;
  final List<String> lokasiList = [
    'Bagian Layanan Digital & Support',
    'Grup Perencanaan & Quality Assurance',
    'Bagian Ketahanan & Keamanan Siber',
    'Divisi Pengembangan Teknologi & Digitalisasi',
    'Gudang A',
    'Gudang B',
  ];

  bool isPeralatanElektronik = false;

  @override
  void initState() {
    super.initState();
    final kategoriNama = widget.barang['kategoris']?['nama_kategori'] ?? '';
    isPeralatanElektronik = kategoriNama == 'Peralatan Elektronik';

    namaController = TextEditingController(text: widget.barang['nama_barang']);
    merkController = TextEditingController(text: widget.barang['merk_model']);
    jumlahTercatatController = TextEditingController(text: widget.barang['jumlah_tercatat'].toString());
    jumlahFisikController = TextEditingController(text: widget.barang['jumlah_fisik'].toString());
    kondisiController = TextEditingController(text: widget.barang['kondisi']);
    keteranganController = TextEditingController(text: widget.barang['keterangan']);
    pemilikController = TextEditingController(text: widget.barang['pemilik'] ?? '');

    selectedLokasi = widget.barang['lokasi'];
  }

  @override
  void dispose() {
    namaController.dispose();
    merkController.dispose();
    jumlahTercatatController.dispose();
    jumlahFisikController.dispose();
    kondisiController.dispose();
    keteranganController.dispose();
    pemilikController.dispose();
    super.dispose();
  }

  void _simpan() async {
    if (_formKey.currentState!.validate()) {
      final data = {
        'nama_barang': namaController.text,
        'merk_model': merkController.text,
        'jumlah_tercatat': int.tryParse(jumlahTercatatController.text) ?? 0,
        'jumlah_fisik': int.tryParse(jumlahFisikController.text) ?? 0,
        'kondisi': kondisiController.text,
        'lokasi': selectedLokasi ?? '',
        'keterangan': keteranganController.text,
      };

      if (isPeralatanElektronik) {
        data['pemilik'] = pemilikController.text;
      }

      final sukses = await ApiService.updateBarang(widget.barang['id_barang'], data);
      if (sukses) {
        Navigator.pop(context, true); // kembali dan refresh
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang berhasil diperbarui')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui barang')),
        );
      }
    }
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
      ),
    );
  }

  Widget _buildDropdownLokasi() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: selectedLokasi,
        decoration: const InputDecoration(
          labelText: 'Lokasi',
          border: OutlineInputBorder(),
        ),
        items: lokasiList.map((lokasi) {
          return DropdownMenuItem(
            value: lokasi,
            child: Text(lokasi),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedLokasi = value;
          });
        },
        validator: (value) => value == null || value.isEmpty ? 'Wajib pilih lokasi' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Barang'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField('Nama Barang', namaController),
              _buildTextField('Merk / Model', merkController),
              _buildTextField('Jumlah Tercatat', jumlahTercatatController, keyboardType: TextInputType.number),
              _buildTextField('Jumlah Fisik', jumlahFisikController, keyboardType: TextInputType.number),
              _buildTextField('Kondisi', kondisiController),
              _buildDropdownLokasi(),
              _buildTextField('Keterangan', keteranganController),

              if (isPeralatanElektronik)
                _buildTextField('Pemilik / Pengguna', pemilikController),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _simpan,
                child: const Text('Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
