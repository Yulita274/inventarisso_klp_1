// Dibuat oleh Ananda

import 'package:flutter/material.dart';
import 'pages/kategori_sidebar_page.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventaris App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/kategoris': (context) => KategoriSidebarPage(),
      },
    );
  }
}
