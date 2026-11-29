//mengunduh PDF melalui Chrome

import 'dart:typed_data';
import 'dart:html' as html;

Future<void> downloadPdfPlatform(
  List<int> bytes,
  String namaFile,
) async {
  final blob = html.Blob(
    [Uint8List.fromList(bytes)],
    'application/pdf',
  );

  final url = html.Url.createObjectUrlFromBlob(blob);

  html.AnchorElement(href: url)
    ..setAttribute('download', namaFile)
    ..click();

  html.Url.revokeObjectUrl(url);
}
