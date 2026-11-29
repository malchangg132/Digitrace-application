import 'package:flutter/material.dart';
import '../grafik/grafikperkembangan.dart';
import '../grafik/grafikjurusan.dart';
import '../grafik/grafikpendidikan.dart';
import '../export/exportpdf.dart';

class Laporan extends StatelessWidget {
  const Laporan({super.key});

  // Kartu putih dengan border: judul + subjudul + grafik
  Widget _kartu(String judul, String subjudul, Widget grafik) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF28527A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF28527A),
            ),
          ),
          Text(
            subjudul,
            style: const TextStyle(fontSize: 14, color: Color.fromARGB(255, 90, 135, 176)),
          ),
          const SizedBox(height: 15),
          grafik,
        ],
      ),
    );
  }

  // Kartu Export Laporan (latar krem)
  Widget _kartuExport(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6E3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9D2A8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(Icons.ios_share, size: 32, color: Color(0xFF28527A)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Laporan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF28527A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _tombolExport(
                  label: 'Export PDF',
                  ikon: Icons.picture_as_pdf,
                  warna: const Color(0xFFF4A3A3),
                  warnaTeks: const Color(0xFF4A2A2A),
                  onTap: () async {
                    try {
                      await exportPdf();
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal export PDF: $e')),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Tombol pill
  Widget _tombolExport({
    required String label,
    required IconData ikon,
    required Color warna,
    required Color warnaTeks,
    required VoidCallback onTap,
  }) {
    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ikon, size: 20, color: warnaTeks),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: warnaTeks,
                  ),
                ),
              ),
            ],
          ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Laporan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF28527A),
                ),
              ),
              const SizedBox(height: 16),

              _kartu(
                'Status Alumni',
                'Persentase status alumni saat ini',
                const Grafik(),
              ),
              const SizedBox(height: 22),

              _kartu(
                'Laporan Per Jurusan',
                'Jumlah alumni berdasarkan status',
                const Grafikjurusan(),
              ),
              const SizedBox(height: 22),

              _kartu(
                'Laporan Pendidikan',
                'Data alumni yang melanjutkan pendidikan',
                const Grafikpendidikan(),
              ),
              const SizedBox(height: 22),

              _kartuExport(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}