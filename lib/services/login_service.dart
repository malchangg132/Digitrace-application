import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/hasil_login.dart';

class LoginService {
  final _db = Supabase.instance.client;

  // login lewat supabase auth, lalu cari role-nya di tabel admin, guru, user
  // hasilnya null kalau email atau password salah
  Future<HasilLogin?> masuk(String email, String password) async {
    final emailBersih = email.trim(); 
      print('EMAIL: $emailBersih');

try {
  final response = await _db.auth.signInWithPassword(
    email: emailBersih,
    password: password,
  );

  print('LOGIN BERHASIL: ${response.user?.id}');
} on AuthException catch (e) {
  print('LOGIN GAGAL: ${e.message}');
  return null;
}
        // Tes apakah akun yang login dikenali sebagai admin
    try {
      final hasilCekAdmin = await _db.rpc('is_admin');
      print('HASIL CEK IS_ADMIN: $hasilCekAdmin');
    } catch (e) {
      print('ERROR CEK IS_ADMIN: $e');
    }


    //cari email itu di tabel admin dulu 
    final admin = await _db
        .from('admin')
        .select('id_admin, nama_admin')
        .eq('email_admin', emailBersih)
        .maybeSingle();
    if (admin != null) {
      return HasilLogin(
        role: 'admin',
        id: (admin['id_admin'] as num).toInt(),
        nama: admin['nama_admin'] as String? ?? '',
      );
    }

    //lalu tabel guru 
    final guru = await _db
        .from('guru')
        .select('id_guru, nama_guru')
        .eq('email_guru', emailBersih)
        .maybeSingle();
    if (guru != null) {
      return HasilLogin(
        role: 'guru',
        id: (guru['id_guru'] as num).toInt(),
        nama: guru['nama_guru'] as String? ?? '',
      );
    }

    //terakhir tabel user (alumni) 
    final user = await _db
        .from('user')
        .select('id_user, nama_user')
        .eq('email_user', emailBersih)
        .maybeSingle();
    if (user != null) {
      return HasilLogin(
        role: 'user',
        id: (user['id_user'] as num).toInt(),
        nama: user['nama_user'] as String? ?? '',
      );
    }

    //akun auth ada tapi tidak ada di tabel mana pun, keluarkan lagi 
    await _db.auth.signOut();
    return null;
  }
}