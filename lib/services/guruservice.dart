import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/akunguru.dart';

// kode yang ambil dan ubah data guru di Supabase
class GuruService {
  static final _db = Supabase.instance.client;

  // ambil 1 guru berdasarkan id, password tidak ikut diambil
  static Future<AkunGuru?> ambilAkun(int id) async {
    final data = await _db
        .from('guru')
        .select('id_guru, nama_guru, email_guru, jabatan, NIP')
        .eq('id_guru', id)
        .maybeSingle();

    if (data == null) return null;
    return AkunGuru.fromJson(data);
  }

  // ubah nama, jabatan, NIP. hasilnya false kalau gagal
  static Future<bool> perbarui({
    required int id,
    required String nama,
    required String jabatan,
    required String nip,
  }) async {
    final nipAngka = int.tryParse(nip.trim()); // kolom NIP bertipe angka
    if (nipAngka == null) return false;

    final hasil = await _db
        .from('guru')
        .update({
          'nama_guru': nama.trim(),
          'jabatan': jabatan.trim(),
          'NIP': nipAngka,
        })
        .eq('id_guru', id)
        .select();

    // kosong = tidak ada baris yang berubah (biasanya karena RLS)
    return hasil.isNotEmpty;
  }

  // ganti password akun yang sedang login (lewat Auth)
  static Future<void> ubahPassword(String passwordBaru) async {
    await _db.auth.updateUser(UserAttributes(password: passwordBaru));
  }
}