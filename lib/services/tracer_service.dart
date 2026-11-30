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

    if (lama != null && lama.idTracer != null) {
      // sudah ada, timpa data lama supaya tidak dobel
      await _db
          .from('tracer_study')
          .update(_dataTracer(tracer))
          .eq('id_tracer', lama.idTracer!)
          .eq('id_user', tracer.idUser);
    } else {
      // belum ada, buat baru
      await _db
          .from('tracer_study')
          .insert(_dataTracer(tracer));
    }

    final dataAlumni = {
      ...biodata,
      ..._dataTracerAlumni(tracer),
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