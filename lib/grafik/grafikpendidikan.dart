import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Grafikpendidikan extends StatefulWidget {
  const Grafikpendidikan({super.key});

  @override
  State<Grafikpendidikan> createState() => _GrafikpendidikanState();
}

class _GrafikpendidikanState extends State<Grafikpendidikan> {
  final supabase = Supabase.instance.client;
  late Future<List<int>> _data;

  // nama di database sama dengan label tampilan
  static const jenjang = ['D1', 'D2', 'D3', 'S1'];
  static const warna = [
    Color.fromARGB(255, 217, 230, 252),
    Color.fromARGB(255, 240, 240, 225),
    Color.fromARGB(255, 214, 229, 205),
    Color.fromARGB(255, 163, 175, 195),
  ];
  static const garis = Color(0xFF8FA8C8);

  @override
  void initState() {
    super.initState();
    _data = _ambilData();
  }

  // hasil: [D1, D2, D3, S1]
  Future<List<int>> _ambilData() async {
    try {
      final rows = await supabase
          .from('tracer_study')
          .select('jenjang_pendidikan')
          .eq('status_aktif', 'Kuliah')
          .not('jenjang_pendidikan', 'is', null)
          .range(0, 4999);

      String norm(dynamic v) => (v ?? '').toString().trim().toLowerCase();

      return jenjang
          .map((j) => rows
              .where((r) => norm(r['jenjang_pendidikan']) == norm(j))
              .length)
          .toList();
    } catch (e) {
      return [0, 0, 0, 0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<int>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data ?? [0, 0, 0, 0];
        final total = data.fold<int>(0, (a, b) => a + b);

        return Row(
          children: [
            // Donut
            SizedBox(
              height: 150,
              width: 150,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sectionsSpace: 0,
                  sections: total == 0
                      ? [
                          PieChartSectionData(
                            value: 1,
                            color: Colors.grey.shade200,
                            title: '',
                            radius: 30,
                          ),
                        ]
                      : List.generate(data.length, (i) {
                          return PieChartSectionData(
                            value: data[i].toDouble(),
                            color: warna[i],
                            title: '',
                            radius: 30,
                            borderSide:
                                const BorderSide(color: garis, width: 0.8),
                          );
                        }),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Legenda
            Expanded(
              child: Column(
                children: List.generate(data.length, (i) {
                  final persen = total == 0 ? 0.0 : data[i] / total * 100;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: i == data.length - 1
                          ? null
                          : const Border(
                              bottom: BorderSide(color: Color(0xFFD5DEEA))),
                    ),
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
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(jenjang[i],
                              style: const TextStyle(fontSize: 12)),
                        ),
                        Text('${data[i]}',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 8),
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
        );
      },
    );
  }
}