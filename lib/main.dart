import 'package:flutter/material.dart';
import 'app.dart';
import 'core/di/injection.dart' as di;

import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await di.init(); // register services
  runApp(const App());
}
