import 'dart:js_interop';

import 'package:web/web.dart' as web;

void downloadBackup(String json, String filename) {
  final blob = web.Blob(
    <JSAny>[json.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  try {
    link.click();
  } finally {
    Future<void>.delayed(const Duration(seconds: 1), () {
      web.URL.revokeObjectURL(url);
    });
  }
}
