import 'package:flutter/material.dart';
import 'package:hogar_ya/router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bwaskaedlkoebslffgpl.supabase.co',
    anonKey: 'sb_publishable_5kk6OKo-m6aj8QhYngy8eQ_d3OzV93j',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}