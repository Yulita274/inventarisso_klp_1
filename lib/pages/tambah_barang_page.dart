// Dibuat oleh Beta Julian

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TambahBarangPage extends StatefulWidget {
  final int kategoriId;
  final String kategoriNama;

  const TambahBarangPage({
    super.key,
    required this.kategoriId,
    required this.kategoriNama,
  });

  @override
  State<TambahBarangPage> createState() => _TambahBarangPageState();
}

class _TambahBarangPageState extends State<TambahBarangPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {
    'nama_barang': '',
    'merk_model': '',
    'jumlah_tercatat': 0,
    'jumlah_fisik': 0,
    'kondisi': '',
    'lokasi': '',
    'keterangan': '',
    'pemilik': '',
  };

  final List<String> lokasiOptions = [
    'Bagian Layanan Digital & Support',
    'Grup Perencanaan & Quality Assurance',
    'Bagian Ketahanan & Keamanan Siber',
    'Divisi Pengembangan Teknologi & Digitalisasi',
    'Gudang A',
    'Gudang B',
  ];

  String? selectedLokasi;

  @override
  void initState() {
    super.initState();
    _formData['id_kategori'] = widget.kategoriId;
  }

  Future<void> _simpanBarang() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final sukses = await ApiService.tambahBarang(_formData);
      if (sukses) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menambah barang.')),
        );
      }
    }
  }

  Widget _buildTextFormField({
    required String label,
    required String field,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = false,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      validator: requiredField
          ? (value) => (value == null || value.isEmpty) ? 'Wajib diisi' : null
          : null,
      onSaved: (value) {
        if (keyboardType == TextInputType.number) {
          _formData[field] = int.tryParse(value ?? '0') ?? 0;
        } else {
          _formData[field] = value ?? '';
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPeralatanElektronik = widget.kategoriNama == 'Peralatan Elektronik';

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Barang')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextFormField(
                label: 'Nama Barang',
                field: 'nama_barang',
                requiredField: true,
              ),
              _buildTextFormField(
                label: 'Merk / Model',
                field: 'merk_model',
              ),
              _buildTextFormField(
                label: 'Jumlah Tercatat',
                field: 'jumlah_tercatat',
                keyboardType: TextInputType.number,
              ),
              _buildTextFormField(
                label: 'Jumlah Fisik',
                field: 'jumlah_fisik',
                keyboardType: TextInputType.number,
              ),
              _buildTextFormField(
                label: 'Kondisi',
                field: 'kondisi',
              ),
              DropdownButtonFormField<String>(
                value: selectedLokasi,
                decoration: const InputDecoration(labelText: 'Lokasi'),
                items: lokasiOptions.map((lokasi) {
                  return DropdownMenuItem<String>(
                    value: lokasi,
                    child: Text(lokasi),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLokasi = value;
                    _formData['lokasi'] = value;
                  });
                },
                validator: (value) =>
                    value == null || value.isEmpty ? 'Wajib pilih lokasi' : null,
              ),
              _buildTextFormField(
                label: 'Keterangan',
                field: 'keterangan',
              ),

              if (isPeralatanElektronik)
                _buildTextFormField(
                  label: 'Pemilik / Pengguna',
                  field: 'pemilik',
                  requiredField: true,
                ),

              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _simpanBarang,
                icon: const Icon(Icons.save),
                label: const Text('Simpan'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
