import 'package:flutter/material.dart';
import 'package:medimeowner/features/owner/screens/DataObatScreen.dart';
import 'package:medimeowner/features/owner/screens/PenjualanScreen.dart';
import 'package:medimeowner/features/owner/screens/dashboardscreen.dart';
import 'package:medimeowner/features/owner/screens/notifikasipage.dart';

class NavigationBarOwner extends StatefulWidget {
  const NavigationBarOwner({super.key});

  @override
  State<NavigationBarOwner> createState() => _NavigationBarOwnerState();
}

class _NavigationBarOwnerState extends State<NavigationBarOwner> {
  int _selectedIndex = 0; // Indeks tab yang dipilih

  // Daftar widget untuk setiap tab
  final List<Widget> _widgetOptions = <Widget>[
    DashboardOwner(),
    Penjualanscreen(),
    Dataobatscreen(),
    NotifikasiPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Mengubah indeks yang dipilih
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          _widgetOptions[_selectedIndex], // Menampilkan widget sesuai tab yang dipilih
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Penjualan',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Stok'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifikasi',
          ),
        ],
        currentIndex: _selectedIndex, // Indeks tab yang aktif
        onTap: _onItemTapped, // Fungsi yang dipanggil saat tab ditekan
        backgroundColor: const Color.fromARGB(
          255,
          255,
          255,
          255,
        ), // Warna latar belakang navbar
        selectedItemColor: Color.fromARGB(
          255,
          8,
          142,
          137,
        ), // Warna item yang dipilih
        unselectedItemColor: const Color.fromARGB(
          179,
          61,
          61,
          61,
        ), // Warna item yang tidak dipilih
        showUnselectedLabels:
            true, // Menampilkan label untuk item yang tidak dipilih
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ), // Gaya label yang dipilih// Fungsi yang dipanggil saat tab ditekan
      ),
    );
  }
}
