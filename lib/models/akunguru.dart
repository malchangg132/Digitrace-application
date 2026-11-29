// bentuk data guru dari tabel guru, password tidak ikut
class AkunGuru {
  final int id;
  final String nama;
  final String email;
  final String jabatan;
  final String nip;

  AkunGuru({
    required this.id,
    required this.nama,
    required this.email,
    required this.jabatan,
    required this.nip,
  });

  factory AkunGuru.fromJson(Map<String, dynamic> json) {
    return AkunGuru(
      id: (json['id_guru'] as num).toInt(),
      nama: json['nama_guru']?.toString() ?? '',
      email: json['email_guru']?.toString() ?? '',
      jabatan: json['jabatan']?.toString() ?? '',
      nip: json['NIP']?.toString() ?? '',
    );
  }
}