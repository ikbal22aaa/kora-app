import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  try {
    await DatabaseService.instance.seedDataIfNeeded();
  } catch (e) {
    debugPrint('Seed data error: $e');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: const KoraJobApp(),
    ),
  );
}
