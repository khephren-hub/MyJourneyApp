import 'export_service_stub.dart'
    if (dart.library.io) 'export_service_io.dart'
    if (dart.library.js_interop) 'export_service_web.dart'
    as impl;

/// Cross-platform GDPR JSON export service (100 % offline):
/// - Mobile / IO: writes `myjourney_export.json` to the temporary directory
///   via `path_provider` and invokes the native share sheet (`share_plus`).
/// - Web: creates a JSON `Blob` via `package:web` and triggers a browser
///   download of `myjourney_export.json`.
abstract interface class ExportService {
  static const String defaultFileName = 'myjourney_export.json';

  Future<void> exportJson(
    String jsonContent, {
    String fileName = defaultFileName,
  });
}

/// Returns the platform-appropriate [ExportService] implementation.
ExportService createExportService() => impl.createPlatformExportService();
