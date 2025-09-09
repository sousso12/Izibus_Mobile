import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';  // Import pour l'initialisation des données de locale
import 'package:izibus/processus/formulaire.dart';
import 'package:izibus/splash/splash.dart';

import 'Helper/SharedPrefsHelper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null); // Initialisation pour la locale "fr_FR"
  await SharedPrefsHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        // Ton thème ici
      ),
      home: // Formulaire(),
      Splash(),
    );
  }
}
