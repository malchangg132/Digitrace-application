import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Grafikjurusan extends StatefulWidget {
  const Grafikjurusan({super.key});

  @override
  State<Grafikjurusan> createState() => _GrafikjurusanState();
}

class _GrafikjurusanState extends State<Grafikjurusan> {
  SupabaseClient get supabase => Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _data;

  static const _biruTua = Color(0xFF28527A);

  // nama persis di database
  static const jurusan = [
    'Rekayasa Perangkat Lunak',
    'Teknik Komputer dan Jaringan',
    'Mekatronika',
    'Elektronika Industri',
  ];
  // singkatan di bawah grafik
  static const singkatan = ['RPL', 'TKJ', 'METRO', 'ELIN'];
  static const status = ['Bekerja', 'Kuliah', 'Wirausaha', 'Lainnya'];
  static const label = ['Bekerja', 'Kuliah', 'Berwirausaha', 'Lainnya'];
  // warna mencolok (sama dengan grafik status alumni)
  static const warna = [
    Color(0xFFFFC107), // Bekerja  (kuning)
    Color(0xFFE53935), // Kuliah   (merah)
    Color(0xFF43A047), // Wirausaha (hijau)
    Color(0xFF1E88E5), // Lainnya  (biru)
  ];
  static const garis = Color(0xFF8FA8C8); // border legenda dan tombol

  @override
  void initState() {
    super.initState();
    _data = _ambilData();
  }

  String _norm(dynamic v) => (v ?? '').toString().trim().toLowerCase();

  // ambil semua alumni beserta nama dari tabel user
  Future<List<Map<String, dynamic>>> _ambilData() async {
    final rows = await supabase
        .from('alumni')
        .select('jurusan, status_aktif, tahun_lulus, user(nama_user)')
        .range(0, 4999);
    return List<Map<String, dynamic>>.from(rows);
  }

  // nama dari hasil join (bisa Map atau List)
  String _nama(Map<String, dynamic> r) {
    final u = r['user'];
    if (u is Map) return u['nama_user']?.toString() ?? 'Tanpa nama';
    if (u is List && u.isNotEmpty) {
      return (u.first as Map)['nama_user']?.toString() ?? 'Tanpa nama';
    }
    return 'Tanpa nama';
  }

  List<Map<String, dynamic>> _alumniJurusan(
      List<Map<String, dynamic>> rows, int i) {
    // hanya alumni yang sudah mengisi (status_aktif tidak kosong)
    final hasil = rows
        .where((r) =>
            _norm(r['jurusan']) == _norm(jurusan[i]) &&
            _norm(r['status_aktif']).isNotEmpty)
        .toList();
    hasil.sort((a, b) =>
        _nama(a).toLowerCase().compareTo(_nama(b).toLowerCase()));
    return hasil;
  }

  // [[bekerja, kuliah, wirausaha, lainnya] untuk tiap jurusan]
  List<List<int>> _hitung(List<Map<String, dynamic>> rows) {
    return List.generate(jurusan.length, (i) {
      return status.map((s) {
        return rows
            .where((r) =>
                _norm(r['jurusan']) == _norm(jurusan[i]) &&
                _norm(r['status_aktif']) == _norm(s))
            .length;
      }).toList();
    });
  }

  // buka halaman baru berisi daftar alumni satu jurusan
  void _tampilkanDaftar(List<Map<String, dynamic>> rows, int i) {
    final daftar = _alumniJurusan(rows, i);
    final item = daftar
        .map((r) => {
              'nama': _nama(r),
              'angkatan': r['tahun_lulus']?.toString() ?? '-',
              'status': (r['status_aktif'] ?? '').toString().trim().isEmpty
                  ? 'Belum mengisi'
                  : r['status_aktif'].toString(),
            })
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DaftarAlumniJurusan(
          namaJurusan: jurusan[i],
          singkatan: singkatan[i],
          alumni: item,
        ),
      ),
    );
  }

  // tiap jurusan (i) punya 4 batang status (s)
  List<BarChartGroupData> _buatBarGroups(List<List<int>> data) {
    final groups = <BarChartGroupData>[];
    for (int i = 0; i < jurusan.length; i++) {
      final batang = <BarChartRodData>[];
      for (int s = 0; s < status.length; s++) {
        batang.add(
          BarChartRodData(
            toY: data[i][s].toDouble(),
            color: warna[s],
            width: 10,
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide.none,
          ),
        );
      }
      groups.add(BarChartGroupData(x: i, barsSpace: 3, barRods: batang));
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 260,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text('Gagal mengambil data grafik: ${snapshot.error}');
        }

        final rows = snapshot.data ?? [];
        final data = _hitung(rows);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 260,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: 100,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  // ketuk batang untuk membuka daftar jurusan itu
                  barTouchData: BarTouchData(
                    touchCallback: (event, response) {
                      if (event is FlTapUpEvent &&
                          response?.spot != null) {
                        _tampilkanDaftar(
                            rows, response!.spot!.touchedBarGroupIndex);
                      }
                    },
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    // sumbu kiri: kelipatan 10 sampai 100
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= singkatan.length) {
                            return const SizedBox();
                          }
                          // ketuk singkatan untuk membuka daftar alumni
                          return InkWell(
                            onTap: () => _tampilkanDaftar(rows, i),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                singkatan[i],
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _biruTua,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: _buatBarGroups(data),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Legenda
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: List.generate(status.length, (s) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: warna[s],
                        border: Border.all(color: garis),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(label[s], style: const TextStyle(fontSize: 12)),
                  ],
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

// =====================================================
// Halaman daftar alumni per jurusan (bisa di-back)
// =====================================================
class DaftarAlumniJurusan extends StatelessWidget {
  final String namaJurusan;
  final String singkatan;
  final List<Map<String, String>> alumni;

  const DaftarAlumniJurusan({
    super.key,
    required this.namaJurusan,
    required this.singkatan,
    required this.alumni,
  });

  static const _biruTua = Color(0xFF28527A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _biruTua),
        title: Text(
          'Alumni $singkatan',
          style: const TextStyle(
            color: _biruTua,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaJurusan,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _biruTua,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${alumni.length} alumni mengisi jurusan ini',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: alumni.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada alumni di jurusan ini',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: alumni.length,
                    itemBuilder: (_, n) {
                      final a = alumni[n];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 5),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: const Color(0xFFE3E3E3)),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 22,
                                backgroundColor: Color(0xFFB4D1FF),
                                child: Icon(Icons.face_3,
                                    color: Colors.black),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a['nama']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text('Angkatan ${a['angkatan']}'),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F0FA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  a['status']!,
                                  style: const TextStyle(
                                    color: _biruTua,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}