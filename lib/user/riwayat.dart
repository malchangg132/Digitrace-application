import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:digitrace/services/sesi.dart';
import 'package:digitrace/services/tracer_service.dart';
import 'package:digitrace/services/user_service.dart';
import 'package:digitrace/models/tracer_study.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final _db = Supabase.instance.client;

  List<TracerStudy> _daftarRiwayat = [];
  Map<String, dynamic>? _biodata;
  String? _namaAkun;
  String? _emailAkun;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  String _isi(String? teks) {
    if (teks == null || teks.isEmpty) return '-';
    return teks;
  }

  // Mengambil biodata dan semua riwayat
  Future<void> _ambilData() async {
    final sesi = Sesi.akun;

    if (sesi == null) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
      return;
    }

    try {
      final daftarTracer =
          await TracerService().ambilSemua(sesi.id);

      final dataBiodata = await _db
          .from('alumni')
          .select()
          .eq('id_user', sesi.id)
          .maybeSingle();

      // nama dan email diambil dari akun, sama seperti halaman profil
      final akun = await UserService().ambilAkun(sesi.id);

      if (!mounted) return;

      setState(() {
        _daftarRiwayat = daftarTracer;
        _biodata = dataBiodata;
        _namaAkun = akun?.namaUser;
        _emailAkun = akun?.emailUser;
        _loading = false;
      });
    } catch (e) {
      debugPrint('ERROR AMBIL RIWAYAT: $e');

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data: $e')),
      );
    }
  }

  // EDIT BIODATA
  Future<void> _editBiodata() async {
    final sesi = Sesi.akun;
    if (sesi == null || _biodata == null) return;

    final nama = TextEditingController(
      text: _biodata!['nama']?.toString() ?? '',
    );
    final email = TextEditingController(
      text: _biodata!['email']?.toString() ?? '',
    );
    final ttl = TextEditingController(
      text: _biodata!['tempattanggal_lahir']?.toString() ?? '',
    );
    final tahunLulus = TextEditingController(
      text: _biodata!['tahun_lulus']?.toString() ?? '',
    );
    final jurusan = TextEditingController(
      text: _biodata!['jurusan']?.toString() ?? '',
    );
    final noHp = TextEditingController(
      text: _biodata!['no_hp']?.toString() ?? '',
    );
    final alamat = TextEditingController(
      text: _biodata!['alamat_lengkap']?.toString() ?? '',
    );

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Biodata'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(nama, 'Nama'),
              _field(email, 'Email'),
              _field(ttl, 'Tempat, tanggal lahir'),
              _field(tahunLulus, 'Tahun lulus'),
              _field(jurusan, 'Jurusan'),
              _field(noHp, 'Nomor HP'),
              _field(alamat, 'Alamat lengkap', maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == true) {
      try {
        final tahun = int.tryParse(tahunLulus.text.trim());

        if (tahunLulus.text.trim().isNotEmpty && tahun == null) {
          throw Exception('Tahun lulus harus berupa angka');
        }

        await _db.from('alumni').update({
          'nama': nama.text.trim(),
          'email': email.text.trim(),
          'tempattanggal_lahir': ttl.text.trim(),
          'tahun_lulus': tahun,
          'jurusan': jurusan.text.trim(),
          'no_hp': noHp.text.trim(),
          'alamat_lengkap': alamat.text.trim(),
        }).eq('id_user', sesi.id);

        await _ambilData();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biodata berhasil diperbarui'),
          ),
        );
      } catch (e) {
        debugPrint('ERROR EDIT BIODATA: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah biodata: $e')),
        );
      }
    }

    nama.dispose();
    email.dispose();
    ttl.dispose();
    tahunLulus.dispose();
    jurusan.dispose();
    noHp.dispose();
    alamat.dispose();
  }

  // EDIT RIWAYAT PENDIDIKAN (hanya data pendidikan) 
  Future<void> _editPendidikan(TracerStudy tracer) async {
    final sesi = Sesi.akun;
    if (sesi == null) return;

    final jenjang = TextEditingController(
      text: tracer.jenjangPendidikan ?? '',
    );
    final statusPendidikan = TextEditingController(
      text: tracer.statusPendidikan ?? '',
    );
    final universitas = TextEditingController(
      text: tracer.namaUniversitas ?? '',
    );
    final prodi = TextEditingController(
      text: tracer.programStudy ?? '',
    );
    final tahunMasuk = TextEditingController(
      text: tracer.tahunMasuk?.toString() ?? '',
    );

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Riwayat Pendidikan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dropdown(
                jenjang,
                'Jenjang pendidikan',
                const ['D1', 'D2', 'D3', 'S1'],
              ),
              _dropdown(
                statusPendidikan,
                'Status Pendidikan',
                const ['Aktif', 'Cuti', 'Sudah Lulus'],
              ),
              _field(universitas, 'Nama universitas'),
              _field(prodi, 'Program studi'),
              _field(tahunMasuk, 'Tahun masuk'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == true) {
      try {
        final tahun = int.tryParse(tahunMasuk.text.trim());

        if (tahunMasuk.text.trim().isNotEmpty && tahun == null) {
          throw Exception('Tahun masuk harus berupa angka');
        }

        // data pekerjaan dibawa apa adanya, yang berubah cuma pendidikan
        final tracerBaru = TracerStudy(
          idUser: sesi.id,
          idTracer: tracer.idTracer,
          statusAktif: tracer.statusAktif,
          jenjangPendidikan: jenjang.text.trim(),
          statusPendidikan: statusPendidikan.text.trim(),
          namaUniversitas: universitas.text.trim(),
          programStudy: prodi.text.trim(),
          tahunMasuk: tahun,
          statusPekerjaan: tracer.statusPekerjaan,
          namaPerusahaan: tracer.namaPerusahaan,
          posisiJabatan: tracer.posisiJabatan,
          bidangPekerjaan: tracer.bidangPekerjaan,
          lokasiPekerjaan: tracer.lokasiPekerjaan,
        );

        await TracerService().editRiwayat(tracerBaru);
        await _ambilData();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat pendidikan berhasil diperbarui'),
          ),
        );
      } catch (e) {
        debugPrint('ERROR EDIT PENDIDIKAN: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah riwayat: $e')),
        );
      }
    }

    jenjang.dispose();
    statusPendidikan.dispose();
    universitas.dispose();
    prodi.dispose();
    tahunMasuk.dispose();
  }

  // EDIT RIWAYAT PEKERJAAN (hanya data pekerjaan) 
  Future<void> _editPekerjaan(TracerStudy tracer) async {
    final sesi = Sesi.akun;
    if (sesi == null) return;

    final status = TextEditingController(
      text: tracer.statusAktif ?? '',
    );
    final perusahaan = TextEditingController(
      text: tracer.namaPerusahaan ?? '',
    );
    final posisi = TextEditingController(
      text: tracer.posisiJabatan ?? '',
    );
    final bidang = TextEditingController(
      text: tracer.bidangPekerjaan ?? '',
    );
    final lokasi = TextEditingController(
      text: tracer.lokasiPekerjaan ?? '',
    );

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Riwayat Pekerjaan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dropdown(
                status,
                'Status Alumni',
                const ['Kuliah', 'Bekerja', 'Wirausaha', 'Lainnya'],
              ),
              _field(perusahaan, 'Nama perusahaan'),
              _field(posisi, 'Posisi/jabatan'),
              _field(bidang, 'Bidang pekerjaan'),
              _field(lokasi, 'Lokasi pekerjaan'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == true) {
      try {
        // data pendidikan dibawa apa adanya, yang berubah cuma pekerjaan
        final tracerBaru = TracerStudy(
          idUser: sesi.id,
          idTracer: tracer.idTracer,
          statusAktif: status.text.trim(),
          jenjangPendidikan: tracer.jenjangPendidikan,
          statusPendidikan: tracer.statusPendidikan,
          namaUniversitas: tracer.namaUniversitas,
          programStudy: tracer.programStudy,
          tahunMasuk: tracer.tahunMasuk,
          statusPekerjaan: tracer.statusPekerjaan,
          namaPerusahaan: perusahaan.text.trim(),
          posisiJabatan: posisi.text.trim(),
          bidangPekerjaan: bidang.text.trim(),
          lokasiPekerjaan: lokasi.text.trim(),
        );

        await TracerService().editRiwayat(tracerBaru);
        await _ambilData();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat pekerjaan berhasil diperbarui'),
          ),
        );
      } catch (e) {
        debugPrint('ERROR EDIT PEKERJAAN: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah riwayat: $e')),
        );
      }
    }

    status.dispose();
    perusahaan.dispose();
    posisi.dispose();
    bidang.dispose();
    lokasi.dispose();
  }

  // HAPUS RIWAYAT PENDIDIKAN (hanya mengosongkan data pendidikan) 
  Future<void> _hapusPendidikan(TracerStudy tracer) async {
    final sesi = Sesi.akun;

    if (sesi == null || tracer.idTracer == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat Pendidikan'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus data pendidikan ini?',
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

    if (konfirmasi == true) {
      try {
        final tracerBaru = TracerStudy(
          idUser: sesi.id,
          idTracer: tracer.idTracer,
          statusAktif: tracer.statusAktif,
          jenjangPendidikan: null,
          statusPendidikan: null,
          namaUniversitas: null,
          programStudy: null,
          tahunMasuk: null,
          statusPekerjaan: tracer.statusPekerjaan,
          namaPerusahaan: tracer.namaPerusahaan,
          posisiJabatan: tracer.posisiJabatan,
          bidangPekerjaan: tracer.bidangPekerjaan,
          lokasiPekerjaan: tracer.lokasiPekerjaan,
        );

        await TracerService().editRiwayat(tracerBaru);
        await _ambilData();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat pendidikan berhasil dihapus'),
          ),
        );
      } catch (e) {
        debugPrint('ERROR HAPUS PENDIDIKAN: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus riwayat: $e')),
        );
      }
    }
  }

  // HAPUS RIWAYAT PEKERJAAN (hanya mengosongkan data pekerjaan) 
  Future<void> _hapusPekerjaan(TracerStudy tracer) async {
    final sesi = Sesi.akun;

    if (sesi == null || tracer.idTracer == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat Pekerjaan'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus data pekerjaan ini?',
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

    if (konfirmasi == true) {
      try {
        final tracerBaru = TracerStudy(
          idUser: sesi.id,
          idTracer: tracer.idTracer,
          statusAktif: null,
          jenjangPendidikan: tracer.jenjangPendidikan,
          statusPendidikan: tracer.statusPendidikan,
          namaUniversitas: tracer.namaUniversitas,
          programStudy: tracer.programStudy,
          tahunMasuk: tracer.tahunMasuk,
          statusPekerjaan: null,
          namaPerusahaan: null,
          posisiJabatan: null,
          bidangPekerjaan: null,
          lokasiPekerjaan: null,
        );

        await TracerService().editRiwayat(tracerBaru);
        await _ambilData();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat pekerjaan berhasil dihapus'),
          ),
        );
      } catch (e) {
        debugPrint('ERROR HAPUS PEKERJAAN: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus riwayat: $e')),
        );
      }
    }
  }

  // FIELD DIALOG
  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // DROPDOWN DI DIALOG (dipakai untuk status pendidikan, jenjang, status alumni) 
  Widget _dropdown(
    TextEditingController controller,
    String label,
    List<String> pilihan,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        // kalau isi lama tidak ada di pilihan, dropdown dikosongkan dulu
        initialValue:
            pilihan.contains(controller.text) ? controller.text : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final p in pilihan)
            DropdownMenuItem(value: p, child: Text(p)),
        ],
        onChanged: (value) {
          controller.text = value ?? '';
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 46),

                    const Padding(
                      padding: EdgeInsets.only(left: 24),
                      child: Text(
                        'Riwayat',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF244B73),
                        ),
                      ),
                    ),

                    const SizedBox(height: 2),

                    const Padding(
                      padding: EdgeInsets.only(left: 24),
                      child: Text(
                        'Perjalanan data alumni',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF9AA8BD),
                        ),
                      ),
                    ),

                    // BIODATA ALUMNI
                    const SizedBox(height: 30),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: _SectionTitle(
                        icon: Icons.person_outline,
                        text: 'Biodata Alumni',
                      ),
                    ),

                    const SizedBox(height: 16),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _InfoCard(
                        icon: Icons.person_outline,
                        action: IconButton(
                          tooltip: 'Edit biodata',
                          onPressed: _editBiodata,
                          icon: const Icon(
                            Icons.edit,
                            color: Color(0xFF244B73),
                          ),
                        ),
                        rows: [
                          (
                            'Nama',
                            _isi(_namaAkun),
                          ),
                          (
                            'Email',
                            _isi(_emailAkun),
                          ),
                          (
                            'Tempat, tanggal lahir',
                            _isi(
                              _biodata?['tempattanggal_lahir']?.toString(),
                            ),
                          ),
                          (
                            'Tahun lulus',
                            _isi(_biodata?['tahun_lulus']?.toString()),
                          ),
                          (
                            'Jurusan',
                            _isi(_biodata?['jurusan']?.toString()),
                          ),
                          (
                            'Nomor HP',
                            _isi(_biodata?['no_hp']?.toString()),
                          ),
                          (
                            'Alamat',
                            _isi(_biodata?['alamat_lengkap']?.toString()),
                          ),
                        ],
                      ),
                    ),

                    // RIWAYAT PENDIDIKAN
                    const SizedBox(height: 30),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: _SectionTitle(
                        icon: Icons.menu_book_outlined,
                        text: 'Riwayat Pendidikan',
                      ),
                    ),

                    if (_daftarRiwayat.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Belum ada riwayat tracer study',
                          ),
                        ),
                      ),

                    // <-- UBAH: Pendidikan cuma nampilin 1 data (yang paling baru)
                    if (_daftarRiwayat.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: _InfoCard(
                          icon: Icons.menu_book_outlined,
                          action: _aksiRiwayat(
                            onEdit: () => _editPendidikan(_daftarRiwayat.first), 
                            onHapus: () => _hapusPendidikan(_daftarRiwayat.first), 
                          ),
                          rows: [
                            (
                              'Jenjang pendidikan',
                              _isi(_daftarRiwayat.first.jenjangPendidikan),
                            ),
                            (
                              'Status Pendidikan',
                              _isi(_daftarRiwayat.first.statusPendidikan),
                            ),
                            (
                              'Nama Universitas',
                              _isi(_daftarRiwayat.first.namaUniversitas),
                            ),
                            (
                              'Program Studi',
                              _isi(_daftarRiwayat.first.programStudy),
                            ),
                            (
                              'Tahun Masuk',
                              _isi(_daftarRiwayat.first.tahunMasuk?.toString()),
                            ),
                          ],
                        ),
                      ),

                    // RIWAYAT PEKERJAAN
                    const SizedBox(height: 30),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: _SectionTitle(
                        icon: Icons.work_outline,
                        text: 'Riwayat Pekerjaan',
                      ),
                    ),

                    ..._daftarRiwayat.map((tracer) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: _InfoCard(
                          icon: Icons.work_outline,
                          action: _aksiRiwayat(
                            onEdit: () => _editPekerjaan(tracer), 
                            onHapus: () => _hapusPekerjaan(tracer), 
                          ),
                          rows: [
                            (
                              'Status Alumni',
                              _isi(tracer.statusAktif),
                            ),
                            // baris "Status Pekerjaan" dihapus 
                            (
                              'Nama Perusahaan',
                              _isi(tracer.namaPerusahaan),
                            ),
                            (
                              'Posisi/Jabatan',
                              _isi(tracer.posisiJabatan),
                            ),
                            (
                              'Bidang Pekerjaan',
                              _isi(tracer.bidangPekerjaan),
                            ),
                            (
                              'Lokasi Perusahaan',
                              _isi(tracer.lokasiPekerjaan),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
      ),
    );
  }

  // TOMBOL EDIT DAN HAPUS (sekarang dipakai tiap card) 
  Widget _aksiRiwayat({
    required VoidCallback onEdit,
    required VoidCallback onHapus,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Edit riwayat',
          onPressed: onEdit,
          icon: const Icon(
            Icons.edit,
            color: Color(0xFF244B73),
            size: 20,
          ),
        ),
        IconButton(
          tooltip: 'Hapus riwayat',
          onPressed: onHapus,
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.red,
            size: 20,
          ),
        ),
      ],
    );
  }
}

// JUDUL BAGIAN
class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionTitle({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFD3DFF5),
          ),
          child: Icon(
            icon,
            size: 24,
            color: const Color(0xFF244B73),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF244B73),
          ),
        ),
      ],
    );
  }
}

// KARTU INFORMASI
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final List<(String, String)> rows;
  final Widget? action;

  const _InfoCard({
    required this.icon,
    required this.rows,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF8A93A3),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: const Color(0xFF244B73),
              ),
              const Spacer(),
              if (action != null) action!,
            ],
          ),

          const SizedBox(height: 4),

          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 54,
                    child: Text(
                      r.$1,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF244B73),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 46,
                    child: Text(
                      r.$2,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF244B73),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}