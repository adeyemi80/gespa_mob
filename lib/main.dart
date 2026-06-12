import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation Hive
  await Hive.initFlutter();

  // Ouverture des boîtes Hive (cache local)
  await Hive.openBox('enfants');
  await Hive.openBox('notes');
  await Hive.openBox('bulletins');
  await Hive.openBox('paiements');
  await Hive.openBox('profil');

  runApp(
    const ProviderScope(
      child: GespaApp(),
    ),
  );
}

class GespaApp extends StatelessWidget {
  const GespaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GESPA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}