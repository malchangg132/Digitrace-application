import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DataAlumniGuru extends StatefulWidget {
  final VoidCallback? onBack; // opsional

  const DataAlumniGuru({super.key, this.onBack});

  @override
  State<DataAlumniGuru> createState() => _DataAlumniGuruState();
}

class _DataAlumniGuruState extends State<DataAlumniGuru> {
  SupabaseClient get supabase => Supabase.instance.client;

  static const _biruTua = Color(0xFF28527A);

  List<Map<String, dynamic>> dataAlumni = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  bool _isLoading = true;

  int _halamanAktif = 1;
  final int _jumlahPerHalaman = 10;

  @override
  void initState() {
    super.initState();
    _cekData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _ambilDataAlumni() async {
    final data = await supabase.from('user').select('''
      id_user,
      nama_user,
      status_user,
      alumni (
        id,
        tahun_lulus,
        jurusan,
        tempattanggal_lahir,
        no_hp,
        alamat_lengkap,
        status_aktif,
        pendidikan_terakhir,
        nama_universitas,
        program_study,
        tahun_masuk,
        nama_perusahaan,
        posisi_jabatan,
        bidang_pekerjaan,
        lokasi_pekerjaan
      )
    ''');

    return data.map<Map<String, dynamic>>((item) {
      final rawAlumni = item['alumni'];
      Map<String, dynamic> biodata = {};

      if (rawAlumni is List && rawAlumni.isNotEmpty) {
        biodata = Map<String, dynamic>.from(rawAlumni.first);
      } else if (rawAlumni is Map) {
        biodata = Map<String, dynamic>.from(rawAlumni);
      }

      return {
        ...biodata,
        'id_user': item['id_user'],
        'user': {
          'nama_user': item['nama_user'],
          'status_user': item['status_user'],
        },
      };
    }).toList();
  }

  Future<void> _cekData() async {
    try {
      if (mounted) setState(() => _isLoading = true);
      final data = await _ambilDataAlumni();
      if (!mounted) return;
      setState(() {
        dataAlumni = data;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Error Supabase: $error');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // Filter status
  List<Map<String, dynamic>> get _dataAlumniFilter {
    if (_selectedFilter == 'Semua') return dataAlumni;

    if (_selectedFilter == 'Lainnya') {
      return dataAlumni.where((a) {
        final status = a['status_aktif']?.toString();
        return status == null ||
            status.isEmpty ||
            !['Bekerja', 'Kuliah', 'Wirausaha'].contains(status);
      }).toList();
    }

    return dataAlumni
        .where((a) => a['status_aktif'] == _selectedFilter)
        .toList();
  }

  // Pencarian nama
  List<Map<String, dynamic>> get _dataAlumniCari {
    final kata = _searchController.text.toLowerCase();
    return _dataAlumniFilter.where((a) {
      final nama = a['user']?['nama_user']?.toString().toLowerCase() ?? '';
      return nama.contains(kata);
    }).toList();
  }

  int get _totalHalaman =>
      (_dataAlumniCari.length / _jumlahPerHalaman).ceil();

  List<Map<String, dynamic>> get _dataAlumniPerHalaman {
    final awal = (_halamanAktif - 1) * _jumlahPerHalaman;
    if (awal >= _dataAlumniCari.length) return [];
    var akhir = awal + _jumlahPerHalaman;
    if (akhir > _dataAlumniCari.length) akhir = _dataAlumniCari.length;
    return _dataAlumniCari.sublist(awal, akhir);
  }

  List<int> get _nomorHalaman {
    if (_totalHalaman <= 3) {
      return List.generate(_totalHalaman, (i) => i + 1);
    }
    if (_halamanAktif <= 2) return [1, 2, 3];
    if (_halamanAktif >= _totalHalaman - 1) {
      return [_totalHalaman - 2, _totalHalaman - 1, _totalHalaman];
    }
    return [_halamanAktif - 1, _halamanAktif, _halamanAktif + 1];
  }

  Widget _filterItem(String title) {
    final isSelected = _selectedFilter == title;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = title;
          _halamanAktif = 1;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _biruTua : Colors.white,
          border: Border.all(color: _biruTua),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : _biruTua,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _itemAlumni(Map<String, dynamic> alumni) {
    final nama = alumni['user']?['nama_user']?.toString() ??
        'Nama tidak tersedia';
    final statusRaw = alumni['status_aktif']?.toString().trim() ?? '';
    final status = statusRaw.isNotEmpty ? statusRaw : 'Belum mengisi';
    final tahunLulus = alumni['tahun_lulus']?.toString() ?? '-';
    final jurusan = alumni['jurusan']?.toString() ?? '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailAlumniGuru(alumni: alumni),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE3E3E3)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFB4D1FF),
                child: Icon(Icons.face_3, color: Colors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 5),
                    Text('Angkatan $tahunLulus'),
                    const SizedBox(height: 3),
                    Text(jurusan),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: _biruTua, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, color: _biruTua, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: _halamanAktif > 1
                ? () => setState(() => _halamanAktif--)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (_halamanAktif > 2) ...[
                    TextButton(
                      onPressed: () => setState(() => _halamanAktif = 1),
                      child: const Text('1'),
                    ),
                    const Text('...'),
                  ],
                  for (final nomor in _nomorHalaman)
                    GestureDetector(
                      onTap: () => setState(() => _halamanAktif = nomor),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _halamanAktif == nomor
                              ? const Color(0xFF849DBB)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$nomor',
                          style: TextStyle(
                            color: _halamanAktif == nomor
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  if (_nomorHalaman.isNotEmpty &&
                      _nomorHalaman.last != _totalHalaman) ...[
                    const Text('...'),
                    TextButton(
                      onPressed: () =>
                          setState(() => _halamanAktif = _totalHalaman),
                      child: Text('$_totalHalaman'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: _halamanAktif < _totalHalaman
                ? () => setState(() => _halamanAktif++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (widget.onBack != null) ...[
                    IconButton(
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back, color: _biruTua),
                    ),
                    const SizedBox(width: 15),
                  ],
                  const Text(
                    'Data Alumni',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _biruTua,
                    ),
                  ),
                ],
              ),
            ),

            // Pencarian
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() => _halamanAktif = 1),
                decoration: InputDecoration(
                  hintText: 'Cari nama alumni',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            // Filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  _filterItem('Semua'),
                  const SizedBox(width: 8),
                  _filterItem('Bekerja'),
                  const SizedBox(width: 8),
                  _filterItem('Kuliah'),
                  const SizedBox(width: 8),
                  _filterItem('Wirausaha'),
                  const SizedBox(width: 8),
                  _filterItem('Lainnya'),
                ],
              ),
            ),

            // Daftar
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _dataAlumniCari.isEmpty
                      ? const Center(
                          child: Text(
                            'Data tidak ditemukan',
                            style:
                                TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _dataAlumniPerHalaman.length,
                          itemBuilder: (context, index) =>
                              _itemAlumni(_dataAlumniPerHalaman[index]),
                        ),
            ),

            if (!_isLoading && _totalHalaman > 0) _pagination(),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// Halaman detail: hanya menampilkan data (tanpa edit/hapus)
// =====================================================
class DetailAlumniGuru extends StatelessWidget {
  final Map<String, dynamic> alumni;

  const DetailAlumniGuru({super.key, required this.alumni});

  static const _biruTua = Color(0xFF28527A);

  String _v(String key) {
    final nilai = alumni[key]?.toString().trim() ?? '';
    return nilai.isEmpty ? '-' : nilai;
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(String judul, List<Widget> isi) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _biruTua),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _biruTua,
            ),
          ),
          const SizedBox(height: 8),
          ...isi,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama =
        alumni['user']?['nama_user']?.toString() ?? 'Nama tidak tersedia';
    final status = _v('status_aktif');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _biruTua),
        title: const Text(
          'Detail Alumni',
          style: TextStyle(
            color: _biruTua,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: Color(0xFFB4D1FF),
                    child: Icon(Icons.face_3, size: 36, color: Colors.black),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _biruTua,
                    ),
                  ),
                  Text(status,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            _kartu('Biodata', [
              _baris('Tahun Lulus', _v('tahun_lulus')),
              _baris('Jurusan', _v('jurusan')),
              _baris('Tempat, Tgl Lahir', _v('tempattanggal_lahir')),
              _baris('No. HP', _v('no_hp')),
              _baris('Alamat', _v('alamat_lengkap')),
            ]),

            if (status == 'Kuliah')
              _kartu('Pendidikan', [
                _baris('Pendidikan', _v('pendidikan_terakhir')),
                _baris('Universitas', _v('nama_universitas')),
                _baris('Program Studi', _v('program_study')),
                _baris('Tahun Masuk', _v('tahun_masuk')),
              ]),

            if (status == 'Bekerja' || status == 'Wirausaha')
              _kartu('Pekerjaan', [
                _baris('Perusahaan', _v('nama_perusahaan')),
                _baris('Posisi', _v('posisi_jabatan')),
                _baris('Bidang', _v('bidang_pekerjaan')),
                _baris('Lokasi', _v('lokasi_pekerjaan')),
              ]),
          ],
        ),
      ),
    );
  }
}