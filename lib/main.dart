import 'package:flutter/material.dart';

import 'app/app.dart';
import 'screens/result_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguageStore.load();
  await HistoryStore.load();
  runApp(const ReelPilotApp());
}
