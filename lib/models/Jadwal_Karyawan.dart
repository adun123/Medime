class JadwalKaryawan {
  final int id;
  final String nama;
  final String hari;
  final String jamMasuk;
  final String jamKeluar;

  JadwalKaryawan({
    required this.id,
    required this.nama,
    required this.hari,
    required this.jamMasuk,
    required this.jamKeluar,
  });

  factory JadwalKaryawan.fromJson(Map<String, dynamic> json) {
    return JadwalKaryawan(
      id: int.parse(json['id'].toString()),
      nama: json['nama'].toString(),
      hari: json['hari'].toString(),
      jamMasuk: json['jam_masuk'].toString(),
      jamKeluar: json['jam_keluar'].toString(),
    );
  }
}
