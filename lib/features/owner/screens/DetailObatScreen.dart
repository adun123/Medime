import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/screens/Tambah-Stok-Obat.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:medimeowner/features/owner/screens/notifikasipage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailObatScreen extends StatefulWidget {
  final int id;
  const DetailObatScreen({super.key, required this.id});

  @override
  State<DetailObatScreen> createState() => _DetailObatScreenState();
}

class _DetailObatScreenState extends State<DetailObatScreen> {
  Map<String, dynamic>? medicine;
  List<dynamic> stokObat = [];
  int _jumlahNotifikasi = 0;
  @override
  void initState() {
    super.initState();
    fetchObatDetail();
    fetchStokDanCekNotifikasi();

    getDetailStokObat(widget.id.toString());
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

  Future<void> fetchObatDetail() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.get(
      Uri.parse('$baseUrl/api/owner/obat/${widget.id}'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      setState(() {
        medicine = json.decode(response.body);
      });
    } else {
      print("Gagal memuat detail obat");
    }
  }

  Future<void> getDetailStokObat(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.get(
      Uri.parse('$baseUrl/api/owner/stok-obat/by-obat/$id'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);

      setState(() {
        final stok = responseData['data'];
        // Jika data berupa satu objek (bukan list), masukkan ke dalam list
        stokObat = stok is List ? stok : [stok];
      });
    } else {
      print('Gagal ambil detail stok obat: ${response.statusCode}');
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Informasi Obat',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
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
      ),

      body: SingleChildScrollView(
        child: medicine == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            medicine!['merk_obat'] ?? 'Tidak ada nama',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            medicine!['deskripsi'] ??
                                'Deskripsi tidak tersedia.',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Detail Obat',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildDetailRow(
                                'Kategori:',
                                medicine!['kategori'] ?? '-',
                              ),
                              buildDetailRow(
                                'Bahan Aktif:',
                                medicine!['bahan_aktif'] ?? '-',
                              ),
                              buildDetailRow(
                                'Harga:',
                                'Rp ${medicine!['harga'] ?? 0}',
                              ),
                              buildDetailRow(
                                'Dosis:',
                                medicine!['dosis'] ?? '-',
                              ),
                              buildDetailRow(
                                'Ingredient:',
                                medicine!['ingredient'] ?? '-',
                              ),
                              buildDetailRow(
                                'Indikasi:',
                                medicine!['indikasi'] ?? '-',
                              ),
                              buildDetailRow(
                                'Aturan Pakai:',
                                medicine!['aturan_pakai'] ?? '-',
                              ),
                              buildDetailRow(
                                'Kontra Indikasi:',
                                medicine!['kontra_indikasi'] ?? '-',
                              ),
                              buildDetailRow(
                                'Efek Samping:',
                                medicine!['efek_samping'] ?? '-',
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 10),

                        Text(
                          'Stok Obat : ',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        stokObat.isEmpty
                            ? Text('Stok belum tersedia.')
                            : Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                width: double.infinity, // Full lebar layar
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    columnSpacing: 32,
                                    headingRowColor:
                                        MaterialStateColor.resolveWith(
                                          (states) => Colors.grey[200]!,
                                        ),
                                    border: TableBorder.all(
                                      color: Colors.grey.shade300,
                                      width: 1,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    columns: const [
                                      DataColumn(
                                        label: Text(
                                          'Stok',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          'Tanggal Masuk',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          'Kadaluarsa',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                    rows: stokObat.map((stok) {
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text('${stok['stok_obat']}'),
                                          ),
                                          DataCell(
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                '${stok['tanggal_masuk_obat']}',
                                                softWrap: true,
                                                overflow: TextOverflow.visible,
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            SizedBox(
                                              width: 120,
                                              child: Text(
                                                '${stok['kadaluarsa']}',
                                                softWrap: true,
                                                overflow: TextOverflow.visible,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                final noTelpSupplier =
                                    '6281398515784'; // Ganti sesuai data supplier kamu

                                // Validasi sederhana
                                if (noTelpSupplier.isEmpty ||
                                    noTelpSupplier.length < 10) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Nomor telepon tidak valid',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                // Format ke nomor internasional (Indonesia = +62)
                                String formattedNumber = noTelpSupplier
                                    .replaceFirst('0', '62');
                                String message = Uri.encodeComponent(
                                  "Halo, saya ingin bertanya mengenai stok obat.",
                                );
                                String whatsappUrl =
                                    "https://wa.me/$formattedNumber?text=$message";

                                // Buka link
                                launchUrl(
                                  Uri.parse(whatsappUrl),
                                  mode: LaunchMode.externalApplication,
                                );
                              },
                              child: Text('Hubungi Supplier'),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        TambahStokObat(obatId: medicine!['id']),
                                  ),
                                );
                              },
                              child: Text('Update Stok Obat'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          const SizedBox(width: 8),
          Expanded(
            // ⬅️ penting agar value tidak overflow
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
