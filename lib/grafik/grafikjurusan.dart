import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Grafikjurusan extends StatefulWidget {
  const Grafikjurusan({super.key});

  @override
  State<Grafikjurusan> createState() => _GrafikjurusanState();
}

class _GrafikjurusanState extends State<Grafikjurusan> {
  final supabase = Supabase.instance.client;
  late Future<List<List<int>>> _data;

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
  static const warna = [
    Color.fromARGB(255, 163, 202, 238),
    Color.fromARGB(255, 246, 244, 217),
    Color.fromARGB(255, 201, 231, 206),
    Color.fromARGB(255, 129, 166, 210),
  ];
  static const garis = Color(0xFF8FA8C8);

  @override
  void initState() {
    super.initState();
    _data = _ambilData();
  }

  // hasil: [[bekerja, kuliah, wirausaha, lainnya] untuk tiap jurusan]
  Future<List<List<int>>> _ambilData() async {
    final rows = await supabase
        .from('alumni')
        .select('jurusan, status_aktif')
        .range(0, 4999);

    String norm(dynamic v) => (v ?? '').toString().trim().toLowerCase();

    return jurusan.map((j) {
      return status.map((s) {
        return rows
            .where((r) =>
                norm(r['jurusan']) == norm(j) &&
                norm(r['status_aktif']) == norm(s))
            .length;
      }).toList();
    }).toList();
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
            borderSide: const BorderSide(color: garis, width: 0.8),
          ),
        );
      }
      groups.add(BarChartGroupData(x: i, barsSpace: 3, barRods: batang));
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<int>>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text('Gagal mengambil data grafik: ${snapshot.error}');
        }

        final data = snapshot.data!;

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(singkatan[value.toInt()],
                              style: const TextStyle(fontSize: 12)),
                        ),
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