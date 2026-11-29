//menjadi pengaman jika platform tidak didukung.
Future<void> downloadPdfPlatform(
  List<int> bytes,
  String namaFile,
) async {
  throw UnsupportedError('Platform tidak didukung');
}
