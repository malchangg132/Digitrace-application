import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tracer_study.dart';

class TracerService {
  final _db = Supabase.instance.client;

  // Mengambil tracer study terbaru milik user
  Future<TracerStudy?> ambil(int idUser) async {
    final data = await _db
        .from('tracer_study')
        .select()
        .eq('id_user', idUser)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) return null;

    return TracerStudy.fromJson(data);
  }

  // Mengambil seluruh riwayat tracer study milik user
  Future<List<TracerStudy>> ambilSemua(int idUser) async {
    final data = await _db
        .from('tracer_study')
        .select()
        .eq('id_user', idUser)
        .order('created_at', ascending: false);

    return data.map((item) => TracerStudy.fromJson(item)).toList();
  }

  // hitung persen perjalanan alumni (0.0 sampai 1.0), ada 3 bagian sama rata 
  Future<double> hitungProgress(int idUser) async {
    final data = await _db
        .from('alumni')
        .select()
        .eq('id_user', idUser)
        .maybeSingle();

    // belum ada baris alumni berarti belum isi apa-apa
    if (data == null) return 0;

    // cek apakah satu kolom ada isinya
    bool isi(String kolom) =>
        (data[kolom] ?? '').toString().trim().isNotEmpty;

    int bagian = 0; 

    //bagian 1: biodata (data diri + kontak & alamat) 
    if (isi('tempattanggal_lahir') &&
        isi('tahun_lulus') &&
        isi('jurusan') &&
        isi('no_hp') &&
        isi('alamat_lengkap')) {
      bagian++;
    }
    //bagian 2: data pekerjaan
    if (isi('nama_perusahaan')) {
      bagian++;
    }
    //bagian 3: data pendidikan
    if (isi('nama_universitas')) {
      bagian++;
    }

    return bagian / 3; 
  }

  // Data yang disimpan ke tabel tracer_study
  Map<String, dynamic> _dataTracer(TracerStudy tracer) {
    return {
      'id_user': tracer.idUser,
      'status_aktif': tracer.statusAktif,
      'jenjang_pendidikan': tracer.jenjangPendidikan,
      'status_pendidikan': tracer.statusPendidikan,
      'nama_universitas': tracer.namaUniversitas,
      'program_study': tracer.programStudy,
      'tahun_masuk': tracer.tahunMasuk,
      'status_pekerjaan': tracer.statusPekerjaan,
      'nama_perusahaan': tracer.namaPerusahaan,
      'posisi_jabatan': tracer.posisiJabatan,
      'bidang_pekerjaan': tracer.bidangPekerjaan,
      'lokasi_pekerjaan': tracer.lokasiPekerjaan,
    };
  }

  // Data tracer yang disinkronkan ke tabel alumni
  Map<String, dynamic> _dataTracerAlumni(TracerStudy? tracer) {
    return {
      'status_aktif': tracer?.statusAktif,
      'pendidikan_terakhir': tracer?.jenjangPendidikan,
      'nama_universitas': tracer?.namaUniversitas,
      'program_study': tracer?.programStudy,
      'tahun_masuk': tracer?.tahunMasuk,
      'nama_perusahaan': tracer?.namaPerusahaan,
      'posisi_jabatan': tracer?.posisiJabatan,
      'bidang_pekerjaan': tracer?.bidangPekerjaan,
      'lokasi_pekerjaan': tracer?.lokasiPekerjaan,
    };
  }

  // Menyimpan tracer study dan biodata alumni
  Future<void> simpan(
    TracerStudy tracer, {
    required Map<String, dynamic> biodata,
  }) async {
    //cek dulu apakah alumni ini sudah punya tracer study
    final lama = await ambil(tracer.idUser);

    //  gabungkan data lama dan baru supaya data yang lama tidak terhapus
    TracerStudy gabungan = tracer;
    if (lama != null) {
      gabungan = TracerStudy(
        idUser: tracer.idUser,
        idTracer: lama.idTracer,
        statusAktif: tracer.statusAktif ?? lama.statusAktif,
        jenjangPendidikan: tracer.jenjangPendidikan ?? lama.jenjangPendidikan,
        statusPendidikan: tracer.statusPendidikan ?? lama.statusPendidikan,
        namaUniversitas: tracer.namaUniversitas ?? lama.namaUniversitas,
        programStudy: tracer.programStudy ?? lama.programStudy,
        tahunMasuk: tracer.tahunMasuk ?? lama.tahunMasuk,
        statusPekerjaan: tracer.statusPekerjaan ?? lama.statusPekerjaan,
        namaPerusahaan: tracer.namaPerusahaan ?? lama.namaPerusahaan,
        posisiJabatan: tracer.posisiJabatan ?? lama.posisiJabatan,
        bidangPekerjaan: tracer.bidangPekerjaan ?? lama.bidangPekerjaan,
        lokasiPekerjaan: tracer.lokasiPekerjaan ?? lama.lokasiPekerjaan,
      );
    }

    //  cek apakah ada perubahan data (biar history-nya nambah)
    bool adaPerubahan = false;
    if (lama != null) {
      if (gabungan.statusAktif != lama.statusAktif ||
          gabungan.jenjangPendidikan != lama.jenjangPendidikan ||
          gabungan.statusPendidikan != lama.statusPendidikan ||
          gabungan.namaUniversitas != lama.namaUniversitas ||
          gabungan.programStudy != lama.programStudy ||
          gabungan.tahunMasuk != lama.tahunMasuk ||
          gabungan.statusPekerjaan != lama.statusPekerjaan ||
          gabungan.namaPerusahaan != lama.namaPerusahaan ||
          gabungan.posisiJabatan != lama.posisiJabatan ||
          gabungan.bidangPekerjaan != lama.bidangPekerjaan ||
          gabungan.lokasiPekerjaan != lama.lokasiPekerjaan) {
        adaPerubahan = true;
      }
    }

    if (lama != null && !adaPerubahan) {
      // kalau datanya sama persis (nggak ada perubahan), cukup update aja biar ga dobel
      await _db
          .from('tracer_study')
          .update(_dataTracer(gabungan))
          .eq('id_tracer', lama.idTracer!)
          .eq('id_user', tracer.idUser);
    } else {
      // kalau belum ada data, ATAU ADA PERUBAHAN (misal naik pangkat) -> INSERT baris baru!
      await _db
          .from('tracer_study')
          .insert(_dataTracer(gabungan));
    }

    final dataAlumni = {
      ...biodata,
      ..._dataTracerAlumni(gabungan), // pakai data gabungan terbaru
      'id_user': tracer.idUser,
    };

    final alumni = await _db
        .from('alumni')
        .select('id')
        .eq('id_user', tracer.idUser)
        .maybeSingle();

    if (alumni != null) {
      await _db
          .from('alumni')
          .update(dataAlumni)
          .eq('id_user', tracer.idUser);
    } else {
      await _db.from('alumni').insert(dataAlumni);
    }
  }

  // Mengedit satu riwayat tracer study
  Future<void> editRiwayat(TracerStudy tracer) async {
    if (tracer.idTracer == null) {
      throw Exception('ID tracer study tidak ditemukan.');
    }

    await _db
        .from('tracer_study')
        .update(_dataTracer(tracer))
        .eq('id_tracer', tracer.idTracer!)
        .eq('id_user', tracer.idUser);

    await _sinkronkanAlumni(tracer.idUser);
  }

  // Menghapus satu riwayat tracer study
  Future<void> hapusRiwayat(int idTracer, int idUser) async {
    await _db
        .from('tracer_study')
        .delete()
        .eq('id_tracer', idTracer)
        .eq('id_user', idUser);

    await _sinkronkanAlumni(idUser);
  }

  // Menyamakan data alumni dengan tracer study terbaru
  Future<void> _sinkronkanAlumni(int idUser) async {
    final tracerTerbaru = await ambil(idUser);

    await _db
        .from('alumni')
        .update(_dataTracerAlumni(tracerTerbaru))
        .eq('id_user', idUser);
  }
}