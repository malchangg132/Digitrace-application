
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:digitrace/services/tracer_service.dart';
import 'package:digitrace/models/tracer_study.dart';

class DetailAlumni extends StatefulWidget {
  final Map<String, dynamic> alumni;
  final bool hanyaLihat;

  const DetailAlumni({
    super.key,
    required this.alumni,
    this.hanyaLihat = false,
  });

  @override
  State<DetailAlumni> createState() => _DetailAlumniState();
}

class _DetailAlumniState extends State<DetailAlumni> {
  final supabase = Supabase.instance.client;
  final tracerService = TracerService();

  late Future<Map<String, dynamic>?> _tracerFuture;
  late Future<List<Map<String, dynamic>>> _riwayatFuture;

  @override
  void initState() {
    super.initState();

    _tracerFuture = _ambilTracerTerbaru();
    _riwayatFuture = _ambilSemuaTracer();

    debugPrint('Data Alumni: ${widget.alumni}');
  }

  void _refreshTracer() {
    setState(() {
      _tracerFuture = _ambilTracerTerbaru();
      _riwayatFuture = _ambilSemuaTracer();
    });
  }

  String _teks(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }
    return value.toString();
  }

  String? _nilai(String value) {
    return value.trim().isEmpty ? null : value.trim();
  }

  // EDIT BIODATA ALUMNI
  Future<void> _editBiodata() async {
    if (widget.hanyaLihat) return;

    final tempatController = TextEditingController(
      text: widget.alumni['tempattanggal_lahir']?.toString() ?? '',
    );

    final tahunController = TextEditingController(
      text: widget.alumni['tahun_lulus']?.toString() ?? '',
    );

    final kontakController = TextEditingController(
      text: widget.alumni['no_hp']?.toString() ?? '',
    );

    final alamatController = TextEditingController(
      text: widget.alumni['alamat_lengkap']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Biodata Alumni'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tempatController,
                  decoration: const InputDecoration(
                    labelText: 'Tempat, Tanggal Lahir',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tahunController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tahun Lulus',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kontakController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Kontak',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamatController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Lengkap',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final tahun = tahunController.text.trim();

                if (tahun.isNotEmpty &&
                    int.tryParse(tahun) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tahun harus berupa angka'),
                    ),
                  );
                  return;
                }

                try {
                  final tahunValue =
                      tahun.isEmpty ? null : int.parse(tahun);

                  await supabase
                      .from('alumni')
                      .update({
                    'tempattanggal_lahir':
                        tempatController.text.trim(),
                    'tahun_lulus': tahunValue,
                    'no_hp': kontakController.text.trim(),
                    'alamat_lengkap': alamatController.text.trim(),
                  }).eq('id', widget.alumni['id']);

                  widget.alumni['tempattanggal_lahir'] =
                      tempatController.text.trim();
                  widget.alumni['tahun_lulus'] = tahunValue;
                  widget.alumni['no_hp'] =
                      kontakController.text.trim();
                  widget.alumni['alamat_lengkap'] =
                      alamatController.text.trim();

                  if (!mounted) return;

                  Navigator.pop(dialogContext);

                  setState(() {});

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Biodata diperbarui'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal perbarui biodata: $e'),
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

    tempatController.dispose();
    tahunController.dispose();
    kontakController.dispose();
    alamatController.dispose();
  }

  // MENGAMBIL TRACER STUDY TERBARU
  Future<Map<String, dynamic>?> _ambilTracerTerbaru() async {
    final data = await supabase
        .from('tracer_study')
        .select()
        .eq('id_user', widget.alumni['id_user'])
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return data;
  }

  // MENGAMBIL SEMUA RIWAYAT TRACER STUDY
  Future<List<Map<String, dynamic>>> _ambilSemuaTracer() async {
    final data = await supabase
        .from('tracer_study')
        .select()
        .eq('id_user', widget.alumni['id_user'])
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  // HAPUS AKUN ALUMNI
  Future<void> _hapusAkunAlumni() async {
    if (widget.hanyaLihat) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Akun Alumni'),
        content: const Text(
          'Apakah kamu yakin menghapus akun ini?\n'
          'Penghapusan bersifat permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final idUser = widget.alumni['id_user'];

      await supabase
          .from('tracer_study')
          .delete()
          .eq('id_user', idUser);

      await supabase
          .from('alumni')
          .delete()
          .eq('id_user', idUser);

      await supabase
          .from('user')
          .delete()
          .eq('id_user', idUser);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun telah dihapus'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus akun: $e'),
        ),
      );
    }
  }

  // HAPUS SATU RIWAYAT TRACER STUDY
  Future<void> _hapusTracer(
    Map<String, dynamic> tracer,
  ) async {
    if (widget.hanyaLihat) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat'),
        content: const Text(
          'Apakah kamu yakin menghapus riwayat ini?\n'
          'Data yang dihapus tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await tracerService.hapusRiwayat(
        tracer['id_tracer'],
        widget.alumni['id_user'],
      );

      if (!mounted) return;

      _refreshTracer();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus riwayat: $e'),
        ),
      );
    }
  }

  // EDIT RIWAYAT TRACER STUDY
  Future<void> _editTracer(
    Map<String, dynamic> tracer,
  ) async {
    if (widget.hanyaLihat) return;

    final statusController = TextEditingController(
      text: tracer['status_aktif']?.toString() ?? '',
    );

    final pendidikanController = TextEditingController(
      text: tracer['jenjang_pendidikan']?.toString() ?? '',
    );

    final statusPendidikanController = TextEditingController(
      text: tracer['status_pendidikan']?.toString() ?? '',
    );

    final universitasController = TextEditingController(
      text: tracer['nama_universitas']?.toString() ?? '',
    );

    final programController = TextEditingController(
      text: tracer['program_study']?.toString() ?? '',
    );

    final tahunController = TextEditingController(
      text: tracer['tahun_masuk']?.toString() ?? '',
    );

    final statusPekerjaanController = TextEditingController(
      text: tracer['status_pekerjaan']?.toString() ?? '',
    );

    final perusahaanController = TextEditingController(
      text: tracer['nama_perusahaan']?.toString() ?? '',
    );

    final posisiController = TextEditingController(
      text: tracer['posisi_jabatan']?.toString() ?? '',
    );

    final bidangController = TextEditingController(
      text: tracer['bidang_pekerjaan']?.toString() ?? '',
    );

    final lokasiController = TextEditingController(
      text: tracer['lokasi_pekerjaan']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Riwayat'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(statusController, 'Status Alumni'),
                _field(pendidikanController, 'Jenjang Pendidikan'),
                _field(statusPendidikanController, 'Status Pendidikan'),
                _field(universitasController, 'Nama Universitas'),
                _field(programController, 'Program Studi'),
                _field(
                  tahunController,
                  'Tahun Masuk',
                  keyboardType: TextInputType.number,
                ),
                _field(statusPekerjaanController, 'Status Pekerjaan'),
                _field(perusahaanController, 'Nama Perusahaan'),
                _field(posisiController, 'Posisi/Jabatan'),
                _field(bidangController, 'Bidang Pekerjaan'),
                _field(lokasiController, 'Lokasi Pekerjaan'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final tahun = tahunController.text.trim();

                if (tahun.isNotEmpty &&
                    int.tryParse(tahun) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tahun masuk harus berupa angka'),
                    ),
                  );
                  return;
                }

                try {
                  final tracerBaru = TracerStudy(
                    idUser: widget.alumni['id_user'],
                    idTracer: tracer['id_tracer'],
                    statusAktif: _nilai(statusController.text),
                    jenjangPendidikan:
                        _nilai(pendidikanController.text),
                    statusPendidikan:
                        _nilai(statusPendidikanController.text),
                    namaUniversitas:
                        _nilai(universitasController.text),
                    programStudy:
                        _nilai(programController.text),
                    tahunMasuk: tahun.isEmpty
                        ? null
                        : int.parse(tahun),
                    statusPekerjaan:
                        _nilai(statusPekerjaanController.text),
                    namaPerusahaan:
                        _nilai(perusahaanController.text),
                    posisiJabatan:
                        _nilai(posisiController.text),
                    bidangPekerjaan:
                        _nilai(bidangController.text),
                    lokasiPekerjaan:
                        _nilai(lokasiController.text),
                  );

                  await tracerService.editRiwayat(tracerBaru);

                  if (!mounted) return;

                  Navigator.pop(dialogContext);

                  _refreshTracer();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Riwayat diperbarui'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memperbarui: $e'),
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

    statusController.dispose();
    pendidikanController.dispose();
    statusPendidikanController.dispose();
    universitasController.dispose();
    programController.dispose();
    tahunController.dispose();
    statusPekerjaanController.dispose();
    perusahaanController.dispose();
    posisiController.dispose();
    bidangController.dispose();
    lokasiController.dispose();
  }

  // FIELD INPUT DIALOG
  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // WIDGET INFORMASI BIODATA
  Widget _infoItem(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value == null || value.isEmpty ? '-' : value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF28527A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF28527A),
        ),
      ),
    );
  }

  // INFORMASI TRACER STUDY TERBARU
  Widget _tampilanTracer(Map<String, dynamic>? tracer) {
    if (tracer == null) {
      return const Text(
        'Belum ada data tracer study.',
        style: TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
      );
    }

    final status = tracer['status_aktif']?.toString() ?? '-';
    final statusLower = status.toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoItem('Status Alumni', status),

        if (statusLower == 'kuliah') ...[
          _infoItem('Jenjang Pendidikan',
              tracer['jenjang_pendidikan']?.toString()),
          _infoItem('Status Pendidikan',
              tracer['status_pendidikan']?.toString()),
          _infoItem('Nama Universitas',
              tracer['nama_universitas']?.toString()),
          _infoItem('Program Studi',
              tracer['program_study']?.toString()),
          _infoItem('Tahun Masuk',
              tracer['tahun_masuk']?.toString()),
        ],

        if (statusLower == 'bekerja' ||
            statusLower == 'wirausaha') ...[
          _infoItem('Status Pekerjaan',
              tracer['status_pekerjaan']?.toString()),
          _infoItem('Nama Instansi',
              tracer['nama_perusahaan']?.toString()),
          _infoItem('Posisi',
              tracer['posisi_jabatan']?.toString()),
          _infoItem('Bidang Pekerjaan',
              tracer['bidang_pekerjaan']?.toString()),
          _infoItem('Lokasi Pekerjaan',
              tracer['lokasi_pekerjaan']?.toString()),
        ],

        if (statusLower != 'kuliah' &&
            statusLower != 'bekerja' &&
            statusLower != 'wirausaha') ...[
          _infoItem('Status Pekerjaan',
              tracer['status_pekerjaan']?.toString()),
        ],
      ],
    );
  }

  // DAFTAR RIWAYAT TRACER STUDY
  Widget _tampilanRiwayat(
    List<Map<String, dynamic>> riwayat,
  ) {
    if (riwayat.isEmpty) {
      return const Text(
        'Belum ada riwayat tracer study.',
        style: TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
      );
    }

    return Column(
      children: riwayat.map((tracer) {
        final status = tracer['status_aktif']?.toString() ?? '-';
        final statusLower = status.toLowerCase();

        final tanggal = tracer['created_at'] != null
            ? DateTime.parse(
                tracer['created_at'].toString(),
              ).toLocal().toString().substring(0, 16)
            : '-';

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F8FC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFCCCCCC),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Status: $status',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF28527A),
                      ),
                    ),
                  ),

                  // TOMBOL HANYA UNTUK ADMIN
                  if (!widget.hanyaLihat)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _editTracer(tracer),
                          icon: const Icon(
                            Icons.edit,
                            color: Color(0xFF28527A),
                          ),
                          tooltip: 'Edit Riwayat',
                        ),
                        IconButton(
                          onPressed: () => _hapusTracer(tracer),
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          tooltip: 'Hapus Riwayat',
                        ),
                      ],
                    ),
                ],
              ),

              const SizedBox(height: 5),

              Text(
                'Tanggal pengisian: $tanggal',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),

              const Divider(),

              if (statusLower == 'kuliah') ...[
                _infoItem('Jenjang Pendidikan',
                    tracer['jenjang_pendidikan']?.toString()),
                _infoItem('Status Pendidikan',
                    tracer['status_pendidikan']?.toString()),
                _infoItem('Universitas',
                    tracer['nama_universitas']?.toString()),
                _infoItem('Program Studi',
                    tracer['program_study']?.toString()),
                _infoItem('Tahun Masuk',
                    tracer['tahun_masuk']?.toString()),
              ] else if (statusLower == 'bekerja' ||
                  statusLower == 'wirausaha') ...[
                _infoItem('Status Pekerjaan',
                    tracer['status_pekerjaan']?.toString()),
                _infoItem('Nama Instansi',
                    tracer['nama_perusahaan']?.toString()),
                _infoItem('Posisi',
                    tracer['posisi_jabatan']?.toString()),
                _infoItem('Bidang Pekerjaan',
                    tracer['bidang_pekerjaan']?.toString()),
                _infoItem('Lokasi Pekerjaan',
                    tracer['lokasi_pekerjaan']?.toString()),
              ] else ...[
                _infoItem('Status Pekerjaan',
                    tracer['status_pekerjaan']?.toString()),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama =
        widget.alumni['nama']?.toString() ??
        widget.alumni['user']?['nama_user']?.toString() ??
        '-';

    final status =
        widget.alumni['status_aktif']?.toString() ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFE8F0FA),
      appBar: AppBar(
        title: const Text(
          'Detail Alumni',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF28527A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFFB8C7DC),
                        child: Icon(
                          Icons.person,
                          size: 35,
                          color: Color(0xFF555555),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF28527A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.alumni['tahun_lulus'] ?? '-'} - '
                              '${widget.alumni['jurusan'] ?? '-'}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD5E5F7),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                status.isEmpty ? '-' : status,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF28527A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // BIODATA ALUMNI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFCCCCCC),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            _judulBagian('Biodata Alumni'),

                            // TOMBOL EDIT HANYA UNTUK ADMIN
                            if (!widget.hanyaLihat)
                              IconButton(
                                onPressed: _editBiodata,
                                icon: const Icon(
                                  Icons.edit,
                                  color: Color(0xFF28527A),
                                ),
                                tooltip: 'Edit Biodata',
                              ),
                          ],
                        ),
                        _infoItem(
                          'Tempat, Tanggal Lahir',
                          widget.alumni['tempattanggal_lahir']
                              ?.toString(),
                        ),
                        _infoItem(
                          'Tahun Lulus',
                          widget.alumni['tahun_lulus']?.toString(),
                        ),
                        _infoItem(
                          'Kontak',
                          widget.alumni['no_hp']?.toString(),
                        ),
                        _infoItem(
                          'Alamat',
                          widget.alumni['alamat_lengkap']?.toString(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // INFORMASI PEKERJAAN / PENDIDIKAN
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFCCCCCC),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _judulBagian(
                          'Informasi Pekerjaan / Pendidikan',
                        ),

                        FutureBuilder<Map<String, dynamic>?>(
                          future: _tracerFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return Text(
                                'Gagal mengambil data: ${snapshot.error}',
                                style: const TextStyle(
                                  color: Colors.red,
                                ),
                              );
                            }

                            return _tampilanTracer(snapshot.data);
                          },
                        ),

                        const SizedBox(height: 20),
                        const Divider(),

                        _judulBagian('Riwayat Tracer Study'),

                        FutureBuilder<List<Map<String, dynamic>>>(
                          future: _riwayatFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return Text(
                                'Gagal mengambil riwayat: ${snapshot.error}',
                                style: const TextStyle(
                                  color: Colors.red,
                                ),
                              );
                            }

                            return _tampilanRiwayat(
                              snapshot.data ?? [],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // TOMBOL HAPUS AKUN HANYA UNTUK ADMIN
            if (!widget.hanyaLihat)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _hapusAkunAlumni,
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus akun alumni'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
