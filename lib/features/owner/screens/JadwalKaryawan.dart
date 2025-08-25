import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/owner/screens/TambahShiftKaryawan.dart';
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Jadwalkaryawan extends StatefulWidget {
  const Jadwalkaryawan({super.key});

  @override
  State<Jadwalkaryawan> createState() => _JadwalkaryawanState();
}

class _JadwalkaryawanState extends State<Jadwalkaryawan> {
  List<Map<String, dynamic>> _schedules = [];
  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  void _showEditDialog(BuildContext context, Map<String, dynamic> jadwal) {
    final TextEditingController namaController = TextEditingController(
      text: jadwal['nama_karyawan'],
    );
    final TextEditingController tanggalController = TextEditingController(
      text: jadwal['tanggal'],
    );
    final TextEditingController jamMasukController = TextEditingController(
      text: jadwal['jam_masuk'],
    );
    final TextEditingController jamKeluarController = TextEditingController(
      text: jadwal['jam_keluar'],
    );

    Future<void> _selectTime(
      BuildContext context,
      TextEditingController controller,
    ) async {
      final timeParts = controller.text.split(':');
      final initialTime = TimeOfDay(
        hour: int.tryParse(timeParts[0]) ?? 8,
        minute: int.tryParse(timeParts[1]) ?? 0,
      );

      final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );

      if (picked != null) {
        final formatted =
            picked.hour.toString().padLeft(2, '0') +
            ':' +
            picked.minute.toString().padLeft(2, '0');
        controller.text = formatted;
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Jadwal Karyawan'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Karyawan'),
                ),
                TextField(
                  controller: tanggalController,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal (YYYY-MM-DD)',
                  ),
                ),
                TextField(
                  controller: jamMasukController,
                  readOnly: true,
                  onTap: () => _selectTime(context, jamMasukController),
                  decoration: const InputDecoration(
                    labelText: 'Jam Masuk (HH:MM)',
                  ),
                ),
                TextField(
                  controller: jamKeluarController,
                  readOnly: true,
                  onTap: () => _selectTime(context, jamKeluarController),
                  decoration: const InputDecoration(
                    labelText: 'Jam Keluar (HH:MM)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedData = <String, dynamic>{};

                if (namaController.text != jadwal['nama_karyawan']) {
                  updatedData['nama_karyawan'] = namaController.text;
                }
                if (tanggalController.text != jadwal['tanggal']) {
                  updatedData['tanggal'] = tanggalController.text;
                }
                if (jamMasukController.text != jadwal['jam_masuk']) {
                  updatedData['jam_masuk'] = jamMasukController.text;
                }
                if (jamKeluarController.text != jadwal['jam_keluar']) {
                  updatedData['jam_keluar'] = jamKeluarController.text;
                }

                if (updatedData.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tidak ada perubahan data')),
                  );
                  return;
                }

                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('token');
                final response = await http.put(
                  Uri.parse('$baseUrl/api/owner/jadwal/${jadwal['id']}'),
                  headers: {
                    'Accept': 'application/json',
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $token',
                  },
                  body: jsonEncode(updatedData),
                );

                if (response.statusCode == 200) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jadwal berhasil diperbarui')),
                  );
                  fetchSchedules();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Gagal memperbarui jadwal\n${response.body}',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> fetchSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.get(
      Uri.parse('$baseUrl/api/owner/jadwal'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        _schedules = data
            .map(
              (item) => {
                'nama_karyawan': item['nama_karyawan'],
                'tanggal': item['tanggal'],
                'jam_masuk': item['jam_masuk'],
                'jam_keluar': item['jam_keluar'],
                'id': item['id'],
              },
            )
            .toList();
      });
    } else {
      print('Gagal mengambil data jadwal');
    }
  }

  Future<void> deleteSchedule(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.delete(
      Uri.parse('$baseUrl/api/owner/jadwal/$id'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      setState(() {
        _schedules.removeWhere((item) => item['id'] == id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Jadwal berhasil dihapus')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus jadwal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Jadwal Karyawan',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Column(
          children: [
            SizedBox(
              width: 150,
              height: 45,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TambahShiftKaryawan(),
                    ),
                  );
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text(
                  'Tambah',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 8, 142, 137),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Menampilkan data jadwal dalam bentuk tabel dengan scroll horizontal
            _schedules.isEmpty
                ? const Center(child: Text('Tidak ada jadwal'))
                : Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal, // Scroll horizontal
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Nama')),
                          DataColumn(label: Text('Tanggal')),
                          DataColumn(label: Text('Jam Masuk')),
                          DataColumn(label: Text('Jam Keluar')),
                          DataColumn(label: Text('Aksi')),
                        ],
                        rows: _schedules.map((schedule) {
                          return DataRow(
                            cells: [
                              DataCell(Text(schedule['nama_karyawan'])),
                              DataCell(Text(schedule['tanggal'])),
                              DataCell(Text(schedule['jam_masuk'])),
                              DataCell(Text(schedule['jam_keluar'])),
                              DataCell(
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditDialog(context, schedule);
                                    } else if (value == 'delete') {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: Text('Konfirmasi Hapus'),
                                            content: Text(
                                              'Apakah kamu yakin ingin menghapus jadwal ini?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                child: Text('Batal'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                  deleteSchedule(
                                                    schedule['id'],
                                                  );
                                                },
                                                child: Text(
                                                  'Hapus',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'edit',

                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, color: Colors.blue),
                                          SizedBox(width: 8),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',

                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('Hapus'),
                                        ],
                                      ),
                                    ),
                                  ],
                                  icon: Icon(Icons.more_vert),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
