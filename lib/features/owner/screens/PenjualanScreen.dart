import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Penjualanscreen extends StatefulWidget {
  const Penjualanscreen({super.key});

  @override
  State<Penjualanscreen> createState() => _PenjualanscreenState();
}

class _PenjualanscreenState extends State<Penjualanscreen> {
  List<dynamic> penjualan = [];
  TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredPenjualan = [];
  List<dynamic> _allPenjualan = []; // Untuk menyimpan data asli
  String? _selectedObat; // null berarti semua
  String _activeTanggalFilter = ''; // untuk menyimpan pilihan aktif

  Widget _buildRadioOption(
    Function setState,
    String value,
    String label,
    String? groupValue,
  ) {
    return RadioListTile<String>(
      title: Text(label),
      value: value,
      groupValue: groupValue,
      onChanged: (newValue) {
        setState(() {
          groupValue = newValue;
        });
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchPenjualan();
    fetchData(); // Ambil data dan simpan ke _allPenjualan
    _searchController.addListener(_onSearchChanged);
  }

  void filterByTanggal(String mode) {
    DateTime now = DateTime.now();
    DateTime startDate;

    switch (mode) {
      case 'today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'yesterday':
        startDate = DateTime(now.year, now.month, now.day - 1);
        break;
      case 'this_week':
        int weekday = now.weekday;
        startDate = now.subtract(Duration(days: weekday - 1)); // Senin
        break;
      case 'this_month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      default:
        startDate = DateTime(2000); // semua data
    }

    setState(() {
      _filteredPenjualan = _allPenjualan.where((penjualan) {
        final tanggalStr = penjualan['tanggal_penjualan'];
        if (tanggalStr == null) return false;

        final penjualanDate = DateTime.tryParse(tanggalStr);
        if (penjualanDate == null) return false;

        if (mode == 'yesterday') {
          return penjualanDate.year == startDate.year &&
              penjualanDate.month == startDate.month &&
              penjualanDate.day == startDate.day;
        }

        return penjualanDate.isAfter(startDate.subtract(Duration(seconds: 1)));
      }).toList();
    });
  }

  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();

    setState(() {
      _filteredPenjualan = _allPenjualan.where((penjualan) {
        final obat = penjualan['obat'];
        print('obat: $obat');

        final namaObat = (obat != null ? obat['merk_obat'] : '')?.toLowerCase();
        return namaObat.contains(query);
      }).toList();
    });
  }

  Future<void> fetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.get(
      Uri.parse('$baseUrl/api/owner/penjualan'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _allPenjualan = data;
        _filteredPenjualan = data;
      });
    } else {
      // Tangani error
      print('Gagal mengambil data');
    }
  }

  Future<void> fetchPenjualan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('$baseUrl/api/owner/penjualan'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          penjualan = data;
        });
      } else {
        print('Gagal mengambil data penjualan: ${response.statusCode}');
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
    }
  }

  void _showFilterDialogTanggal() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String? _selectedFilter = _activeTanggalFilter;

        return AlertDialog(
          title: const Text('Filter Tanggal Penjualan'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRadioOption(
                    setState,
                    'today',
                    'Hari Ini',
                    _selectedFilter,
                  ),
                  _buildRadioOption(
                    setState,
                    'yesterday',
                    'Kemarin',
                    _selectedFilter,
                  ),
                  _buildRadioOption(
                    setState,
                    'this_week',
                    'Minggu Ini',
                    _selectedFilter,
                  ),
                  _buildRadioOption(
                    setState,
                    'this_month',
                    'Bulan Ini',
                    _selectedFilter,
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (_selectedFilter != null) {
                  setState(() {
                    _activeTanggalFilter = _selectedFilter!;
                  });
                  filterByTanggal(_selectedFilter!);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Terapkan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Data Penjualan',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _filteredPenjualan = _allPenjualan.where((penjualan) {
                          final nama = (penjualan['obat']?['merk_obat'] ?? '')
                              .toString()
                              .toLowerCase();
                          return nama.contains(value.toLowerCase());
                        }).toList();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama obat...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                // IconButton(
                //   icon: const Icon(Icons.filter_alt),
                //   onPressed: _showFilterDialogTanggal,
                // ),
              ],
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterButton(
                    label: 'Hari Ini',
                    mode: 'today',
                    onTap: filterByTanggal,
                  ),
                  FilterButton(
                    label: 'Kemarin',
                    mode: 'yesterday',
                    onTap: filterByTanggal,
                  ),
                  FilterButton(
                    label: 'Minggu Ini',
                    mode: 'this_week',
                    onTap: filterByTanggal,
                  ),
                  FilterButton(
                    label: 'Bulan Ini',
                    mode: 'this_month',
                    onTap: filterByTanggal,
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _filteredPenjualan = _allPenjualan;
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Table Headers
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Merk Obat",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Jumlah",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Total Harga",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Tanggal",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Table Body
            Expanded(
              child: _filteredPenjualan.isEmpty
                  ? Center(
                      child: Text(
                        "Tidak ada data penjualan.",
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _filteredPenjualan.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, thickness: 0.5),
                      itemBuilder: (context, index) {
                        final penjualan = _filteredPenjualan[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  penjualan['obat']?['merk_obat'] ??
                                      'Tidak diketahui',
                                  style: GoogleFonts.poppins(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "${penjualan['jumlah_terjual'] ?? '0'}",
                                  style: GoogleFonts.poppins(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "Rp.${double.tryParse(penjualan['total_harga'].toString())?.toStringAsFixed(0) ?? '0'}",
                                  style: GoogleFonts.poppins(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  penjualan['tanggal_penjualan'] ?? '-',
                                  style: GoogleFonts.poppins(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterButton extends StatelessWidget {
  final String label;
  final String mode;
  final Function(String) onTap;

  const FilterButton({
    super.key,
    required this.label,
    required this.mode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey[50],
          foregroundColor: Colors.black,
        ),
        onPressed: () => onTap(mode),
        child: Text(label),
      ),
    );
  }
}
