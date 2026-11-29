
class TracerStudy {
  final int idUser;
  final int? idTracer;
  final DateTime? createdAt;

  final String? statusAktif;
  final String? jenjangPendidikan;
  final String? statusPendidikan;
  final String? namaUniversitas;
  final String? programStudy;
  final int? tahunMasuk;

  final String? statusPekerjaan;
  final String? namaPerusahaan;
  final String? posisiJabatan;
  final String? bidangPekerjaan;
  final String? lokasiPekerjaan;

  TracerStudy({
    required this.idUser,
    this.idTracer,
    this.createdAt,
    this.statusAktif,
    this.jenjangPendidikan,
    this.statusPendidikan,
    this.namaUniversitas,
    this.programStudy,
    this.tahunMasuk,
    this.statusPekerjaan,
    this.namaPerusahaan,
    this.posisiJabatan,
    this.bidangPekerjaan,
    this.lokasiPekerjaan,
  });

  factory TracerStudy.fromJson(Map<String, dynamic> json) {
    return TracerStudy(
      idUser: (json['id_user'] as num).toInt(),
      idTracer: json['id_tracer'] == null
          ? null
          : (json['id_tracer'] as num).toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'].toString()),
      statusAktif: json['status_aktif'] as String?,
      jenjangPendidikan: json['jenjang_pendidikan'] as String?,
      statusPendidikan: json['status_pendidikan'] as String?,
      namaUniversitas: json['nama_universitas'] as String?,
      programStudy: json['program_study'] as String?,
      tahunMasuk: json['tahun_masuk'] == null
          ? null
          : (json['tahun_masuk'] as num).toInt(),
      statusPekerjaan: json['status_pekerjaan'] as String?,
      namaPerusahaan: json['nama_perusahaan'] as String?,
      posisiJabatan: json['posisi_jabatan'] as String?,
      bidangPekerjaan: json['bidang_pekerjaan'] as String?,
      lokasiPekerjaan: json['lokasi_pekerjaan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': idUser,
      'status_aktif': statusAktif,
      'jenjang_pendidikan': jenjangPendidikan,
      'status_pendidikan': statusPendidikan,
      'nama_universitas': namaUniversitas,
      'program_study': programStudy,
      'tahun_masuk': tahunMasuk,
      'status_pekerjaan': statusPekerjaan,
      'nama_perusahaan': namaPerusahaan,
      'posisi_jabatan': posisiJabatan,
      'bidang_pekerjaan': bidangPekerjaan,
      'lokasi_pekerjaan': lokasiPekerjaan,
    };
  }
}
