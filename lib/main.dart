import 'package:flutter/material.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/my_app.dart';

/// App entry — ensure bindings, register DI, then mount [MyApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencyInjection();
  runApp(const MyApp());
}
