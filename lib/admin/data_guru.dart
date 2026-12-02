
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DataGuru extends StatefulWidget {
  final VoidCallback onBack;

  const DataGuru({
    super.key,
    required this.onBack,
  });

  @override
  State<DataGuru> createState() => _DataGuruState();
}

class _DataGuruState extends State<DataGuru> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> _guruFuture;

  @override
  void initState() {
    super.initState();
    // Otomatis mengambil data saat halaman dibuka
    _guruFuture = _ambilDataGuru();
  }

  Future<List<Map<String, dynamic>>> _ambilDataGuru() async {
    final data = await supabase
        .from('guru')
        .select('id_guru, nama_guru, NIP, email_guru, jabatan')
        .order('nama_guru', ascending: true);

    return List<Map<String, dynamic>>.from(data);
  }

  Widget _informasiGuru(String judul, String isi, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: const Color(0xFF28527A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
                children: [
                  TextSpan(
                    text: '$judul: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: isi),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuGuru(Map<String, dynamic> guru, int nomor) {
    final nama = guru['nama_guru']?.toString() ?? '-';
    final nip = guru['NIP']?.toString() ?? '-';
    final email = guru['email_guru']?.toString() ?? '-';
    final jabatan = guru['jabatan']?.toString() ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: const Color(0xFFE5EFF8),
                child: Text(
                  nomor.toString(),
                  style: const TextStyle(
                    color: Color(0xFF28527A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _informasiGuru('NIP', nip, Icons.badge_outlined),
          _informasiGuru('Email', email, Icons.email_outlined),
          _informasiGuru('Jabatan', jabatan, Icons.work_outline),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF28527A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: const Text(
          'Data Guru',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _guruFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal mengambil data guru',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final dataGuru = snapshot.data ?? [];

          if (dataGuru.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada data guru',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Guru: ${dataGuru.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF28527A),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: dataGuru.length,
                    itemBuilder: (context, index) {
                      return _kartuGuru(
                        dataGuru[index],
                        index + 1,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
