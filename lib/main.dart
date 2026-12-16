import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/my_app.dart';

/// App entry — enforces offline font loading, registers open-source font
/// attribution, wires dependencies, mounts [MyApp], and reconciles enabled
/// local reminders in the background.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Never make outbound network requests for typography at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['plus_jakarta_sans'], license);
  });

  await setupDependencyInjection();
  runApp(const MyApp());
  unawaited(syncRemindersOnStartup());
}
