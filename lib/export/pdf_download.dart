//menjadi penghubung yang otomatis memilih kode sesuai platform.
import 'package:flutter/foundation.dart';

import 'pdf_download_stub.dart'
    if (dart.library.html) 'pdf_download_web.dart'
    if (dart.library.io) 'pdf_download_mobile.dart';

Future<void> downloadPdf(List<int> bytes, String namaFile) {
  return downloadPdfPlatform(bytes, namaFile);
}
