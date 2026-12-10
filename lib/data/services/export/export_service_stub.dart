import 'export_service.dart';

ExportService createPlatformExportService() => const _StubExportService();

final class _StubExportService implements ExportService {
  const _StubExportService();

  @override
  Future<void> exportJson(
    String jsonContent, {
    String fileName = ExportService.defaultFileName,
  }) async {
    throw UnsupportedError('JSON export is not supported on this platform.');
  }
}
