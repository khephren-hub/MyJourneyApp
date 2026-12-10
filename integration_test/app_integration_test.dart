import 'package:integration_test/integration_test.dart';

import '../test/integration/end_to_end_flows_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerEndToEndFlows();
}
