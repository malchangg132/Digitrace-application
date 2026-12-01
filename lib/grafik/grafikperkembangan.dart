import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Grafik extends StatefulWidget {
  const Grafik({super.key});

  @override
  State<Grafik> createState() => _GrafikState();
}

class _GrafikState extends State<Grafik> {
  SupabaseClient get supabase => Supabase.instance.client;
  late Future<List<int>> _data;

  static const status = ['Bekerja', 'Kuliah', 'Wirausaha', 'Lainnya'];
  static const label = ['Bekerja', 'Kuliah', 'Berwirausaha', 'Lainnya'];
  // warna mencolok
  static const warna = [
    Color(0xFFFFC107), // Bekerja
    Color(0xFFE53935), // Kuliah
    Color(0xFF43A047), // Berwirausaha
    Color(0xFF1E88E5), // Lainnya
  ];
  static const garis = Color(0xFF8FA8C8);

  @override
  void initState() {
    super.initState();
    _data = _ambilData();
  }

  // hasil: [bekerja, kuliah, wirausaha, lainnya]
  Future<List<int>> _ambilData() async {
    final rows = await supabase
        .from('alumni')
        .select('status_aktif')
        .range(0, 4999);

    String norm(dynamic v) => (v ?? '').toString().trim().toLowerCase();

    return status
        .map((s) => rows.where((r) => norm(r['status_aktif']) == norm(s)).length)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<int>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 150,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text('Gagal mengambil data grafik: ${snapshot.error}');
        }

        final data = snapshot.data ?? [0, 0, 0, 0];
        final total = data.fold<int>(0, (a, b) => a + b);

        // Align + Row: donut dan legenda sejajar di tengah, bersebelahan
        return Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Donut
                SizedBox(
                  height: 140,
                  width: 140,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 36,
                      sectionsSpace: 0,
                      sections: total == 0
                          ? [
                              PieChartSectionData(
                                value: 1,
                                color: Colors.grey.shade200,
                                title: '',
                                radius: 28,
                              ),
                            ]
                          : List.generate(data.length, (i) {
                              return PieChartSectionData(
                                value: data[i].toDouble(),
                                color: warna[i],
                                title: '',
                                radius: 28,
                                borderSide:
                                    const BorderSide(color: garis, width: 0.8),
                              );
                            }),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Legenda: tepat di sebelah donut, rata tengah vertikal
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(data.length, (i) {
                      final persen = total == 0 ? 0.0 : data[i] / total * 100;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: warna[i],
                                border: Border.all(color: garis),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                label[i],
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Text('${data[i]}',
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 6),
                            Text(
                              '${persen.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}