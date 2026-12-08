import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_shell.dart';
import 'services/advisory_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase init fallback: $e');
  }

  final repository = AdvisoryRepository(firebaseEnabled: firebaseReady);
  // Start syncing without blocking first frame.
  repository.initialize();

  runApp(AccordAdvisoryApp(repository: repository));
}

class AccordAdvisoryApp extends StatelessWidget {
  const AccordAdvisoryApp({
    super.key,
    required this.repository,
  });

  final AdvisoryRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Accord Advisory Group',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: HomeShell(repository: repository),
    );
  }
}
