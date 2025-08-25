import 'package:flutter/material.dart';

class Dashboardkaryawan extends StatelessWidget {
  const Dashboardkaryawan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Karyawan'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Text(
          'Selamat datang di Dashboard Karyawan',
          style: TextStyle(fontSize: 24, color: Colors.black),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Aksi yang ingin dilakukan saat tombol ditekan
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
