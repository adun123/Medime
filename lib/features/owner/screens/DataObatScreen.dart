import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/screens/DetailObatScreen.dart';
import 'package:medimeowner/features/owner/screens/TambahObatScreen.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:medimeowner/features/owner/screens/notifikasipage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Dataobatscreen extends StatefulWidget {
  const Dataobatscreen({super.key});

  @override
  State<Dataobatscreen> createState() => _DataobatscreenState();
}

class _DataobatscreenState extends State<Dataobatscreen> {
  List<Map<String, dynamic>> medicines = [];
  List<Map<String, dynamic>> filteredMedicines = [];
  int _jumlahNotifikasi = 0;

  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  String selectedFilter = 'Semua';
  String selectedDosis = '';
  String selectedKategori = '';
  String selectedHarga = '';

  @override
  void initState() {
    super.initState();
    fetchObats();
    fetchStokDanCekNotifikasi();
  }

  Future<void> fetchObats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        _redirectToLogin();
        return;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/owner/obat'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          medicines = data.map((item) {
            return {
              'id': item['id'],
              'merk_obat': item['merk_obat'],
              'kategori': item['kategori'],
              'harga': item['harga'],
              'dosis': item['dosis'],
            };
          }).toList();
          applyFilter();
        });
      } else if (response.statusCode == 401) {
        _redirectToLogin();
      } else {
        print("Gagal memuat data obat. Status: ${response.statusCode}");
      }
    } catch (e) {
      print("Terjadi kesalahan saat memuat data obat: $e");
    }
  }

  void _redirectToLogin() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Session Habis"),
        content: const Text("Silakan login ulang."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (_) => false,
              );
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void applyFilter() {
    setState(() {
      filteredMedicines = medicines.where((medicine) {
        final matchesSearch = medicine['merk_obat'].toLowerCase().contains(
          searchQuery.toLowerCase(),
        );
        final matchesFilter =
            selectedFilter == 'Semua' ||
            medicine['merk_obat'].toLowerCase().contains(
              selectedFilter.toLowerCase(),
            );

        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void applyMultiFilter() {
    setState(() {
      filteredMedicines = medicines.where((medicine) {
        final matchesSearch = medicine['merk_obat'].toLowerCase().contains(
          searchQuery.toLowerCase(),
        );

        final matchesDosis =
            selectedDosis.isEmpty ||
            medicine['dosis'].toLowerCase() == selectedDosis.toLowerCase();

        final matchesKategori =
            selectedKategori.isEmpty ||
            medicine['kategori'].toLowerCase().contains(
              selectedKategori.toLowerCase(),
            );

        final harga = double.tryParse(medicine['harga'].toString()) ?? 0;
        final matchesHarga =
            selectedHarga.isEmpty ||
            (selectedHarga == 'dibawah10k' && harga < 10000) ||
            (selectedHarga == 'diatas10k' && harga >= 10000);

        return matchesSearch && matchesDosis && matchesKategori && matchesHarga;
      }).toList();
    });
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter Obat'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Dosis:'),

                    CheckboxListTile(
                      value: selectedDosis == '500mg',
                      title: const Text('500mg'),
                      onChanged: (_) => setState(() => selectedDosis = '500mg'),
                    ),
                    CheckboxListTile(
                      value: selectedDosis == '250mg',
                      title: const Text('250mg'),
                      onChanged: (_) => setState(() => selectedDosis = '250mg'),
                    ),
                    CheckboxListTile(
                      value: selectedDosis == '100mg',
                      title: const Text('100mg'),
                      onChanged: (_) => setState(() => selectedDosis = '100mg'),
                    ),
                    const Divider(),
                    const Text('Kategori:'),
                    CheckboxListTile(
                      value: selectedKategori == 'Herbal',
                      title: const Text('Herbal'),
                      onChanged: (_) =>
                          setState(() => selectedKategori = 'Herbal'),
                    ),
                    CheckboxListTile(
                      value: selectedKategori == 'Bebas',
                      title: const Text('Bebas'),
                      onChanged: (_) =>
                          setState(() => selectedKategori = 'Bebas'),
                    ),
                    CheckboxListTile(
                      value: selectedKategori == 'Bebas Terbatas',
                      title: const Text('Bebas Terbatas'),
                      onChanged: (_) =>
                          setState(() => selectedKategori = 'Bebas Terbatas'),
                    ),
                    CheckboxListTile(
                      value: selectedKategori == 'Keras',
                      title: const Text('Keras'),
                      onChanged: (_) =>
                          setState(() => selectedKategori = 'Keras'),
                    ),
                    CheckboxListTile(
                      value: selectedKategori == 'Narkotika',
                      title: const Text('Narkotika'),
                      onChanged: (_) =>
                          setState(() => selectedKategori = 'Narkotika'),
                    ),
                    const Divider(),
                    const Text('Harga:'),
                    CheckboxListTile(
                      value: selectedHarga == 'dibawah10k',
                      title: const Text('< Rp 10.000'),
                      onChanged: (_) =>
                          setState(() => selectedHarga = 'dibawah10k'),
                    ),
                    CheckboxListTile(
                      value: selectedHarga == 'diatas10k',
                      title: const Text('≥ Rp 10.000'),
                      onChanged: (_) =>
                          setState(() => selectedHarga = 'diatas10k'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    applyMultiFilter();
                  },
                  child: const Text('Terapkan'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedDosis = '';
                      selectedKategori = '';
                      selectedHarga = '';
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void fetchStokDanCekNotifikasi() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.get(
      Uri.parse('$baseUrl/api/owner/stok-obat'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200 && mounted) {
      final List data = jsonDecode(response.body);
      final List lowStock = data
          .where((item) => item['stok_obat'] < 10)
          .toList();

      setState(() {
        _jumlahNotifikasi = lowStock.length;
      });
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Data Penyimpanan Obat',
          style: GoogleFonts.poppins(color: Colors.white),
        ),

        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  // 👇 Hapus badge notifikasi sebelum pindah halaman
                  setState(() {
                    _jumlahNotifikasi = 0;
                  });

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => NotifikasiPage()),
                  );
                },
              ),
              if (_jumlahNotifikasi > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      '$_jumlahNotifikasi',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],

        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 4,
                  child: SearchWidget(
                    onChanged: (query) {
                      setState(() {
                        searchQuery = query.toLowerCase();
                        applyFilter();
                      });
                    },
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.filter_alt),
                  onPressed: _showFilterDialog,
                ),

                SizedBox(width: 10),
                const ButtonTambah(),
              ],
            ),
            SizedBox(height: 20),
            medicines.isEmpty
                ? Text(
                    "Tidak ada data obat",
                    style: GoogleFonts.poppins(fontSize: 16),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "Nama Obat",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                "Harga",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                "Dosis",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      ...filteredMedicines.asMap().entries.map((entry) {
                        final index = entry.key + 1;
                        final medicine = entry.value;
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailObatScreen(id: medicine['id']),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    medicine['merk_obat'] ?? '',
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    "Rp ${medicine['harga']}",
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    medicine['dosis'] ?? '-',
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class ButtonTambah extends StatelessWidget {
  const ButtonTambah({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TambaObatScreen()),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white, size: 16),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontSize: 13),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromRGBO(72, 187, 198, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}

class SearchWidget extends StatefulWidget {
  final Function(String) onChanged;
  const SearchWidget({super.key, required this.onChanged});

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: TextField(
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: 'Cari obat...',
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 5,
            horizontal: 15,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
          prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
        ),
      ),
    );
  }
}

class FilterDropdown extends StatelessWidget {
  final String selectedValue;
  final Function(String?) onChanged;

  const FilterDropdown({
    super.key,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: selectedValue,
      onChanged: onChanged,
      items: <String>['Semua', '500mg', '250mg', '100mg']
          .map(
            (value) =>
                DropdownMenuItem<String>(value: value, child: Text(value)),
          )
          .toList(),
    );
  }
}
