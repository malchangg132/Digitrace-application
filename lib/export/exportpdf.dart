import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> exportPdf() async {
  final supabase = Supabase.instance.client;

  String norm(dynamic v) => (v ?? '').toString().trim().toLowerCase();

  const status = ['Bekerja', 'Kuliah', 'Wirausaha', 'Lainnya'];
  const jurusan = [
    'Rekayasa Perangkat Lunak',
    'Teknik Komputer dan Jaringan',
    'Mekatronika',
    'Elektronika Industri',
  ];
  const singkatan = ['RPL', 'TKJ', 'METRO', 'ELIN'];
  const jenjang = ['D1', 'D2', 'D3', 'S1'];

  // 1. Ambil data
  final rows = await supabase
      .from('alumni')
      .select('jurusan, status_aktif')
      .range(0, 4999);

  final rowsPendidikan = await supabase
      .from('tracer_study')
      .select('jenjang_pendidikan')
      .eq('status_aktif', 'Kuliah')
      .not('jenjang_pendidikan', 'is', null)
      .range(0, 4999);

  final total = rows.length;

  // 2. Status alumni
  final tabelStatus = status.map((s) {
    final n = rows.where((r) => norm(r['status_aktif']) == norm(s)).length;
    final persen = total == 0 ? 0 : n / total * 100;
    return [s, '$n', '${persen.toStringAsFixed(1)}%'];
  }).toList();

  // 3. Per jurusan
  final tabelJurusan = List.generate(jurusan.length, (i) {
    final dataJurusan =
        rows.where((r) => norm(r['jurusan']) == norm(jurusan[i])).toList();
    final angka = status
        .map((s) => dataJurusan
            .where((r) => norm(r['status_aktif']) == norm(s))
            .length)
        .toList();
    return [singkatan[i], ...angka.map((a) => '$a'), '${dataJurusan.length}'];
  });

  // 4. Pendidikan: D1, D2, D3, S1
  final jumlahJenjang = jenjang
      .map((j) => rowsPendidikan
          .where((r) => norm(r['jenjang_pendidikan']) == norm(j))
          .length)
      .toList();
  final totalPendidikan = jumlahJenjang.fold<int>(0, (a, b) => a + b);

  final tabelPendidikan = List.generate(jenjang.length, (i) {
    final persen =
        totalPendidikan == 0 ? 0 : jumlahJenjang[i] / totalPendidikan * 100;
    return [jenjang[i], '${jumlahJenjang[i]}', '${persen.toStringAsFixed(1)}%'];
  });

  // 5. Susun PDF
  final pdf = pw.Document();
  final t = DateTime.now();

  pw.TextStyle judul() =>
      pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold);

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Text('LAPORAN TRACER STUDY ALUMNI',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text('Dicetak: ${t.day}/${t.month}/${t.year}'),
        pw.Text('Total alumni: $total'),
        pw.SizedBox(height: 20),

        pw.Text('1. Status Alumni', style: judul()),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['Status', 'Jumlah', 'Persentase'],
          data: tabelStatus,
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blue100),
          cellAlignment: pw.Alignment.centerLeft,
        ),
        pw.SizedBox(height: 20),

        pw.Text('2. Laporan Per Jurusan', style: judul()),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['Jurusan', ...status, 'Total'],
          data: tabelJurusan,
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blue100),
          cellAlignment: pw.Alignment.centerLeft,
        ),
        pw.SizedBox(height: 20),

        pw.Text('3. Laporan Pendidikan', style: judul()),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['Jenjang', 'Jumlah', 'Persentase'],
          data: tabelPendidikan,
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blue100),
          cellAlignment: pw.Alignment.centerLeft,
        ),
      ],
    ),
  );

  // 6. Tampilkan pratinjau (simpan, bagikan, atau cetak)
  await Printing.layoutPdf(
    name: 'laporan_alumni.pdf',
    onLayout: (format) async => pdf.save(),
  );
}