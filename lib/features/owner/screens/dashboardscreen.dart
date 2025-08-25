import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/screens/JadwalKaryawan.dart';
import 'package:medimeowner/features/owner/screens/PenjualanScreen.dart';
import 'package:medimeowner/features/owner/screens/TambahAkunKaryawanScreen.dart';
import 'package:medimeowner/features/owner/screens/profile-owner.dart';
import 'package:medimeowner/landing-page.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardOwner extends StatefulWidget {
  const DashboardOwner({super.key});

  @override
  State<DashboardOwner> createState() => _DashboardOwnerState();
}

class _DashboardOwnerState extends State<DashboardOwner> {
  int totalStok = 0;
  int totalTerjual = 0;
  String? token;

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchData();
  }

  Future<void> loadTokenAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');

    if (token == null) {
      // Kalau token kosong, arahkan ke login
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    await fetchTotalStok();
    await fetchTotalTerjual();
  }

  Future<void> fetchTotalStok() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/owner/total-stok'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          totalStok = int.tryParse(data['total_stok'].toString()) ?? 0;
        });
      } else if (response.statusCode == 401) {
        _handleUnauthorized();
      } else {
        print(
          'Gagal mengambil data total stok. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Terjadi kesalahan total stok: $e');
    }
  }

  Future<void> fetchTotalTerjual() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/owner/total-terjual'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          totalTerjual = int.tryParse(data['total_terjual'].toString()) ?? 0;
        });
      } else if (response.statusCode == 401) {
        _handleUnauthorized();
      } else {
        print(
          'Gagal mengambil data total terjual. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Terjadi kesalahan total terjual: $e');
    }
  }

  void _handleUnauthorized() {
    // Token tidak valid atau expired
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Session Expired"),
        content: const Text("Silakan login kembali."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat Datang ',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'di Medime',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 14, 193, 190),
                        ),
                      ),
                    ],
                  ),
                  //PHOTO PROFILE
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (BuildContext context) {
                          return Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.person),
                                title: const Text('Profile'),
                                onTap: () {
                                  // Navigate to Profile Page
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ProfileOWner(),
                                    ),
                                  );
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.person_add),
                                title: const Text('Tambah Karyawan'),
                                onTap: () {
                                  // Navigate to Add Employee Page
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TambahKarywanScreen(),
                                    ),
                                  );
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.logout),
                                title: const Text('Logout'),
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const Landingpage(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: const CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(
                        'assets/images/photoprofile.jpg',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                'Penjualan Harian & Stok',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 30),
              // Container OBAT TERJUAL
              GestureDetector(
                onTap: () {
                  // Navigate to Add Employee Page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Penjualanscreen()),
                  ).then((value) => Navigator.pop(context));
                },
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(72, 187, 198, 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalTerjual pcs',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'Obat Terjual',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const Icon(
                          CupertinoIcons.doc_text_fill,
                          size: 40,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              //COntainer Stok Tersedia
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(72, 187, 198, 1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 15,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$totalStok', // Tampilkan total stok di sini
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Stok Tersedia',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      const Icon(
                        Icons.archive_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              //COntainer Stok Tersedia
              GestureDetector(
                onTap: () {
                  // Navigate to Add Employee Page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Jadwalkaryawan()),
                  );
                },
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, 82, 88, 199),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SCHEDULE',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          CupertinoIcons.doc_text_fill,
                          size: 40,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
