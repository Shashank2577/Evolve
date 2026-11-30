// Host side of the end-to-end run (`flutter drive`): saves the screenshots the
// test takes on the phone into build/e2e/<platform>/.
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final dir = Platform.environment['E2E_SHOTS'] ?? 'build/e2e';
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    return true;
  },
);
