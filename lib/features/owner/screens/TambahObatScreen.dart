import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/screens/DataObatScreen.dart';
import 'package:medimeowner/features/owner/widgets/TextFieldCustom.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TambaObatScreen extends StatefulWidget {
  const TambaObatScreen({super.key});

  @override
  State<TambaObatScreen> createState() => _TambaObatScreenState();
}

class _TambaObatScreenState extends State<TambaObatScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController merkobatController = TextEditingController();
  final TextEditingController DeskripsiController = TextEditingController();
  final TextEditingController HargaController = TextEditingController();
  final TextEditingController BahanAktifController = TextEditingController();
  final TextEditingController DosisController = TextEditingController();
  final TextEditingController kategoriController = TextEditingController();

  final TextEditingController IngredientController = TextEditingController();
  final TextEditingController IndikasiController = TextEditingController();
  final TextEditingController Aturan_PakaiController = TextEditingController();
  final TextEditingController Kontra_IndikasiController =
      TextEditingController();
  final TextEditingController Efek_SampingController = TextEditingController();

  //fungsi tombol simpan
  Future<void> submitObat() async {
    if (merkobatController.text.isEmpty ||
        DeskripsiController.text.isEmpty ||
        HargaController.text.isEmpty ||
        BahanAktifController.text.isEmpty ||
        DosisController.text.isEmpty ||
        kategoriController.text.isEmpty ||
        IngredientController.text.isEmpty ||
        IndikasiController.text.isEmpty ||
        Aturan_PakaiController.text.isEmpty ||
        Kontra_IndikasiController.text.isEmpty ||
        Efek_SampingController.text.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Validasi'),
          content: Text('Semua kolom wajib diisi.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.post(
      Uri.parse('$baseUrl/api/owner/obat'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },

      body: json.encode({
        'merk_obat': merkobatController.text,
        'deskripsi': DeskripsiController.text,
        'harga': double.tryParse(HargaController.text) ?? 0,
        'bahan_aktif': BahanAktifController.text,
        'dosis': DosisController.text,
        'kategori': kategoriController.text,
        'ingredient': IngredientController.text,
        'indikasi': IndikasiController.text,
        'aturan_pakai': Aturan_PakaiController.text,
        'kontra_indikasi': Kontra_IndikasiController.text,
        'efek_samping': Efek_SampingController.text,
      }),
    );

    if (response.statusCode == 201) {
      // Sukses
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Berhasil'),
          content: Text('Data obat berhasil ditambahkan'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // tutup dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Dataobatscreen()),
                );
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    } else {
      final error = json.decode(response.body);
      String message = error['message'] ?? 'Terjadi kesalahan';

      if (error['errors'] != null) {
        error['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            // 🔽 Tambahkan pengecekan pesan error dari merk_obat
            if (key == 'merk_obat' &&
                value[0].toString().toLowerCase().contains('taken')) {
              message = 'Mohon maaf, data obat tersebut sudah ada.';
            } else {
              message += '\n- ${value[0]}';
            }
          }
        });
      }

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Gagal'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Tambah  Obat',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Stock Obat', style: GoogleFonts.poppins(fontSize: 20)),
                CustomTextField(
                  label: 'Merk Obat',
                  controller: merkobatController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Merk Obat tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Deskripsi',
                  controller: DeskripsiController,
                ),
                CustomTextField(
                  label: 'Harga',
                  controller: HargaController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harga wajib diisi';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Harga harus berupa angka';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Bahan Aktif',
                  controller: BahanAktifController,
                ),

                CustomTextField(label: 'Dosis', controller: DosisController),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Kategori',
                    style: GoogleFonts.poppins(fontSize: 15),
                  ),
                ),
                const SizedBox(height: 5),
                DropdownButtonFormField<String>(
                  value: kategoriController.text.isNotEmpty
                      ? kategoriController.text
                      : null,
                  items:
                      [
                            'Bebas',
                            'Bebas Terbatas',
                            'Keras',
                            'Narkotika',
                            'Herbal',
                          ]
                          .map(
                            (kategori) => DropdownMenuItem(
                              value: kategori,
                              child: Text(kategori),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      kategoriController.text = value!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                CustomTextField(
                  label: 'Ingredient',
                  controller: IngredientController,
                ),
                CustomTextField(
                  label: 'Indikasi',
                  controller: IndikasiController,
                ),
                CustomTextField(
                  label: 'Aturan Pakai',
                  controller: Aturan_PakaiController,
                ),
                CustomTextField(
                  label: 'Kontra Indikasi',
                  controller: Kontra_IndikasiController,
                ),
                CustomTextField(
                  label: 'Efek Samping',
                  controller: Efek_SampingController,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          submitObat();
                        }
                      },
                      child: Text(
                        'Tambah',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromRGBO(72, 187, 198, 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
