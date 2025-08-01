// Dibuat oleh Ananda

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.47.37.176/inventarisdit/public/api';

  // === LOGIN USER ===
  static Future<bool> login(String email, String password) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  } catch (e) {
    print('Error saat login: $e');
    return false;
  }
}


  // === KATEGORI ===
  static Future<List<dynamic>> getKategori() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/kategoris'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Gagal mengambil kategori: $e');
    }
    return [];
  }

  // === BARANG ===
  static Future<List<dynamic>> getBarang() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/barangs'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Gagal mengambil data barang: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error mengambil data barang: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getBarangByKategori(int kategoriId) async {
  try {
    final response = await http.get(Uri.parse('$baseUrl/barangs/kategoris/$kategoriId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
  } catch (e) {
    print('Gagal mengambil barang berdasarkan kategori: $e');
  }
  return [];
}



  static Future<bool> tambahBarang(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/barangs'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Gagal menambah barang: $e');
      return false;
    }
  }

  static Future<bool> updateBarang(int idBarang, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/barangs/$idBarang'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Gagal update barang: $e');
      return false;
    }
  }

  static Future<bool> hapusBarang(int idBarang) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/barangs/$idBarang'));
      return response.statusCode == 200;
    } catch (e) {
      print('Gagal menghapus barang: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getBarangById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/barangs/$id'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      return null;
    }
  }
}
