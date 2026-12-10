import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'export_service.dart';

ExportService createPlatformExportService() => const WebExportService();

/// Web / PWA implementation: creates an in-memory JSON [web.Blob] and
/// triggers a browser file download of `myjourney_export.json` (100 % offline).
final class WebExportService implements ExportService {
  const WebExportService();

  @override
  Future<void> exportJson(
    String jsonContent, {
    String fileName = ExportService.defaultFileName,
  }) async {
    final parts = <JSAny>[jsonContent.toJS].toJS;
    final blob = web.Blob(
      parts,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName
      ..style.display = 'none';
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }
}
