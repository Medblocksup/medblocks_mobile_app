
import 'package:flutter/material.dart';

import 'app.dart';
import 'localization/app_language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locale = await AppLanguage.load(
    deviceLocale: WidgetsBinding.instance.platformDispatcher.locale,
  );
  runApp(Medblocks(locale: locale));
}
// nettoyage du point d'entrée
