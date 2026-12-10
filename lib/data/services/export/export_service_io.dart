import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'export_service.dart';

ExportService createPlatformExportService() => const IoExportService();

/// Mobile / IO implementation: writes JSON to a temporary file and shares it
/// natively (100 % offline).
final class IoExportService implements ExportService {
  const IoExportService();

  @override
  Future<void> exportJson(
    String jsonContent, {
    String fileName = ExportService.defaultFileName,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(jsonContent, flush: true);
    await Share.shareXFiles([
      XFile(file.path, mimeType: 'application/json'),
    ], subject: 'MyJourney — Export RGPD');
  }
}
