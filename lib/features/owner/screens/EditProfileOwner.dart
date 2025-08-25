import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:medimeowner/features/config/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileOwner extends StatefulWidget {
  const EditProfileOwner({super.key});

  @override
  State<EditProfileOwner> createState() => _EditProfileOwnerState();
}

class _EditProfileOwnerState extends State<EditProfileOwner> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telpController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse('$baseUrl/api/owner/profile');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'][0];
        setState(() {
          _nameController.text = data['name'] ?? '';
          _usernameController.text = data['username'] ?? '';
          _emailController.text = data['email'] ?? '';
          _telpController.text = data['no_telp'] ?? '';
        });
      } else {
        print('Gagal mengambil data profil: ${response.body}');
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
    }
  }

  Future<void> updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse('$baseUrl/api/owner/update-profile');

    try {
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': _nameController.text,
          'username': _usernameController.text,
          'email': _emailController.text,
          'no_telp': _telpController.text,
        }),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context); // Kembali ke halaman profil
      } else {
        print('Gagal update: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Profil")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Nama'),
                      validator: (val) =>
                          val!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(labelText: 'Username'),
                      validator: (val) =>
                          val!.isEmpty ? 'Username tidak boleh kosong' : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(labelText: 'Email'),
                      validator: (val) =>
                          val!.isEmpty ? 'Email tidak boleh kosong' : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _telpController,
                      decoration: InputDecoration(labelText: 'Nomor Telepon'),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: updateProfile,
                      child: Text("Simpan Perubahan"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
