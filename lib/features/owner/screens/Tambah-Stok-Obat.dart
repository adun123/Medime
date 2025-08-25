import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/widgets/TextFieldCustom.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TambahStokObat extends StatefulWidget {
  final int obatId;
  const TambahStokObat({super.key, required this.obatId});

  @override
  State<TambahStokObat> createState() => _TambahStokObatState();
}

class _TambahStokObatState extends State<TambahStokObat> {
  final TextEditingController stokObatController = TextEditingController();
  final TextEditingController TglMasukController = TextEditingController();
  final TextEditingController KadaluarsaController = TextEditingController();
  void submitStokObat() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse('$baseUrl/api/owner/stok-obat');
    if (stokObatController.text.isEmpty ||
        TglMasukController.text.isEmpty ||
        KadaluarsaController.text.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Validasi Gagal'),
          content: Text('Semua kolom wajib diisi.'),
        ),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'obat_id': widget.obatId,
          'stok_obat': int.tryParse(stokObatController.text),
          'tanggal_masuk_obat': TglMasukController.text,
          'kadaluarsa': KadaluarsaController.text,
        }),
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        final body = jsonDecode(response.body);
        String errorMessage = body['message'];

        // Tambahkan detail error spesifik kalau ada
        if (body['errors'] != null) {
          body['errors'].forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorMessage += '\n- ${value[0]}';
            }
          });
        }

        showDialog(
          context: context,
          builder: (_) =>
              AlertDialog(title: Text('Gagal'), content: Text(errorMessage)),
        );
      }
    } catch (e) {
      print('Error: $e');
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Error'),
          content: Text('Terjadi kesalahan saat mengirim data.'),
        ),
      );
    }
  }

  // Tambah method ini di dalam _TambahStokObatState
  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text = picked
            .toIso8601String()
            .split('T')
            .first; // Format: yyyy-MM-dd
      });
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Stock Obat', style: GoogleFonts.poppins(fontSize: 20)),
              CustomTextField(
                label: 'Stok Obat',
                controller: stokObatController,
              ),
              CustomTextField(
                label: 'Tanggal Masuk',
                controller: TglMasukController,
                onTap: () => _selectDate(context, TglMasukController),
              ),
              CustomTextField(
                label: 'Kadaluarsa',
                controller: KadaluarsaController,

                onTap: () => _selectDate(context, KadaluarsaController),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: submitStokObat,
                    child: Text(
                      'Update Stok Obat',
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
    );
  }
}
