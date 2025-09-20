import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/presentation/app.dart';
import 'core/presentation/dependency_injection/dependency_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure dependency injection
  await setupDependencyInjection();

  runApp(
    const ProviderScope(
      child: AIChatApp(),
    ),
  );
}
