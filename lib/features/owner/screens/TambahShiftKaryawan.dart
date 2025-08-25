import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TambahShiftKaryawan extends StatefulWidget {
  const TambahShiftKaryawan({super.key});

  @override
  State<TambahShiftKaryawan> createState() => _TambahShiftKaryawanState();
}

class _TambahShiftKaryawanState extends State<TambahShiftKaryawan> {
  final _namaController = TextEditingController();
  TimeOfDay? _jamMasuk;
  TimeOfDay? _jamKeluar;

  final _formKey = GlobalKey<FormState>();
  DateTime? _tanggal;

  @override
  String? _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return null;
    return DateFormat('yyyy-MM-dd').format(tanggal); // Format sesuai backend
  }

  String? _formatJam(TimeOfDay? time) {
    if (time == null) return null;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm').format(dt);
  }

  Future<void> _pickTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _tanggal = picked;
      });
    }
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate() ||
        _jamMasuk == null ||
        _jamKeluar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua data')),
      );
      return;
    }

    final data = {
      'nama_karyawan': _namaController.text,
      'tanggal': _formatTanggal(_tanggal),
      'jam_masuk': _formatJam(_jamMasuk),
      'jam_keluar': _formatJam(_jamKeluar),
    };

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await Dio().post(
        '$baseUrl/api/owner/jadwal', // Ganti sesuai server
        data: data,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(response.data['message'])));

      // Kosongkan form setelah berhasil
      _namaController.clear();
      setState(() {
        _jamMasuk = null;
        _jamKeluar = null;
      });
    } on DioException catch (e) {
      String errorMsg = "Gagal menyimpan data.";
      if (e.response?.data != null && e.response?.data['message'] != null) {
        errorMsg = e.response!.data['message'];
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMsg)));
    }
  }

  Future<void> _pickJamMasuk() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _jamMasuk = picked);
  }

  Future<void> _pickJamKeluar() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _jamKeluar = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tambah Jadwal',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Karyawan'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _pickJamMasuk,
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Jam Masuk',
                        hintText: _jamMasuk != null
                            ? _formatJam(_jamMasuk)
                            : 'Pilih jam masuk',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _pickJamKeluar,
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Jam Keluar',
                        hintText: _jamKeluar != null
                            ? _formatJam(_jamKeluar)
                            : 'Pilih jam keluar',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: _pickTanggal,
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Tanggal',
                        hintText: _tanggal != null
                            ? DateFormat(
                                'dd MMMM yyyy',
                                'id_ID',
                              ).format(_tanggal!)
                            : 'Pilih tanggal',
                      ),
                      validator: (value) =>
                          _tanggal == null ? 'Tanggal harus diisi' : null,
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _submitData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 40,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
