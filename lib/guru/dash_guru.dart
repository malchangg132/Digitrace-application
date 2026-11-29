
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../grafik/grafikperkembangan.dart';

class DashGuru extends StatefulWidget {
  const DashGuru({super.key});

  @override
  State<DashGuru> createState() => _DashGuruState();
}

class _DashGuruState extends State<DashGuru> {
  SupabaseClient get supabase => Supabase.instance.client;

  static const _biruTua = Color(0xFF28527A);

  late Future<Map<String, int>> _statistikFuture;
  late Future<String> _namaGuru;

  @override
  void initState() {
    super.initState();
    _statistikFuture = _ambilStatistik();
    _namaGuru = _ambilNamaGuru();
  }

  // Mengambil nama guru
  Future<String> _ambilNamaGuru() async {
    try {
      final uid = supabase.auth.currentUser?.id;

      if (uid == null) return '';

      final data = await supabase
          .from('guru')
          .select('nama')
          .eq('id_user', uid)
          .maybeSingle();

      return data?['nama']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  // Mengambil statistik dashboard
  Future<Map<String, int>> _ambilStatistik() async {
final guruData = await supabase
    .from('guru')
    .select('NIP');

    final totalData = await supabase
        .from('user')
        .select('id_user');

    final alumniData = await supabase
        .from('alumni')
        .select('status_aktif')
        .range(0, 4999);

    int hitung(String s) => alumniData
        .where((r) =>
            (r['status_aktif'] ?? '')
                .toString()
                .trim()
                .toLowerCase() ==
            s.toLowerCase())
        .length;

    final total = totalData.length;
    final sudah = alumniData.length;
    final belum = total > sudah ? total - sudah : 0;

    return {
      'guru': guruData.length,
      'total': total,
      'sudah': sudah,
      'belum': belum,
      'bekerja': hitung('Bekerja'),
      'kuliah': hitung('Kuliah'),
      'wirausaha': hitung('Wirausaha'),
      'lainnya': hitung('Lainnya'),
    };
  }

  // Statistik utama
  Widget _statistikItem(String judul, int jumlah) {
    return Column(
      children: [
        Text(
          judul,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$jumlah',
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _garisPemisah() {
    return Container(
      width: 1,
      height: 55,
      color: Colors.white54,
    );
  }

  // Kartu status
  Widget _kartuStatus(
    IconData icon,
    int jumlah,
    String judul,
    Color warna,
  ) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 25, color: _biruTua),
            const SizedBox(height: 8),
            Text(
              '$jumlah',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _biruTua,
              ),
            ),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 12,
                color: _biruTua,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<String>(
                        future: _namaGuru,
                        builder: (context, snapshot) {
                          final nama = snapshot.data ?? '';

                          return Text(
                            nama.isEmpty ? 'Halo Bu' : ' $nama',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _biruTua,
                            ),
                          );
                        },
                      ),
                      const Text(
                        'Selamat datang di halaman guru',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: _biruTua,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // Statistik
              FutureBuilder<Map<String, int>>(
                future: _statistikFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Gagal mengambil statistik: ${snapshot.error}',
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Text('Data tidak ditemukan');
                  }

                  final data = snapshot.data!;

                  return Column(
                    children: [
                      // Kartu statistik utama
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _biruTua,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _statistikItem(
                                'Total Guru',
                                data['guru']!,
                              ),
                            ),
                            _garisPemisah(),
                            Expanded(
                              child: _statistikItem(
                                'Total Alumni',
                                data['total']!,
                              ),
                            ),
                            _garisPemisah(),
                            Expanded(
                              child: _statistikItem(
                                'Sudah Mengisi',
                                data['sudah']!,
                              ),
                            ),
                            _garisPemisah(),
                            Expanded(
                              child: _statistikItem(
                                'Belum Mengisi',
                                data['belum']!,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Bekerja dan Kuliah
                      Row(
                        children: [
                          Expanded(
                            child: _kartuStatus(
                              Icons.work,
                              data['bekerja']!,
                              'Bekerja',
                              const Color.fromARGB(255, 163, 202, 238),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _kartuStatus(
                              Icons.school,
                              data['kuliah']!,
                              'Kuliah',
                              const Color.fromARGB(255, 246, 244, 217),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // Wirausaha dan Lainnya
                      Row(
                        children: [
                          Expanded(
                            child: _kartuStatus(
                              Icons.business,
                              data['wirausaha']!,
                              'Berwirausaha',
                              const Color.fromARGB(255, 201, 231, 206),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _kartuStatus(
                              Icons.more_horiz,
                              data['lainnya']!,
                              'Lainnya',
                              const Color.fromARGB(255, 129, 166, 210),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              // Grafik
              const SizedBox(height: 25),

              const Text(
                'Statistik Status Alumni',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _biruTua,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 213, 239, 255),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: const Grafik(),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
