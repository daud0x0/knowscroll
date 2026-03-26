import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/onboarding/splash_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: KnowledgeScrollApp(),
    ),
  );
}

class KnowledgeScrollApp extends StatelessWidget {
  const KnowledgeScrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knowledge Scroll',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

