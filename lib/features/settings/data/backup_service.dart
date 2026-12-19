import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// How an imported backup should be applied to local data.
enum BackupImportMode {
  /// Keeps existing habits and completions, merging new habits and missing
  /// completion dates without duplicates.
  merge,

  /// Atomically replaces all local habits, completions, and settings with the
  /// backup contents.
  replace,
}

/// Thrown when a backup file cannot be parsed or fails schema validation.
final class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validated, in-memory representation of a Habit Tracker JSON backup.
final class BackupBundle {
  const BackupBundle({
    required this.formatVersion,
    required this.exportedAt,
    required this.settings,
    required this.habits,
    required this.completions,
  });

  static const String appIdentifier = 'habit_tracker';
  static const int currentFormatVersion = 1;

  final int formatVersion;
  final DateTime exportedAt;
  final Map<String, String> settings;
  final List<BackupHabitRecord> habits;
  final List<BackupCompletionRecord> completions;
}

final class BackupHabitRecord {
  const BackupHabitRecord({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.scheduleMask,
    required this.reminderMinutes,
    required this.archivedAt,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String icon;
  final int color;
  final int scheduleMask;
  final int? reminderMinutes;
  final DateTime? archivedAt;
  final DateTime createdAt;
}

final class BackupCompletionRecord {
  const BackupCompletionRecord({
    required this.habitId,
    required this.date,
    required this.completedAt,
  });

  final int habitId;
  final DateTime date;
  final DateTime completedAt;
}

/// Summary returned after an import completes.
final class BackupImportReport {
  const BackupImportReport({
    required this.habitsImported,
    required this.completionsImported,
  });

  final int habitsImported;
  final int completionsImported;
}

/// Serializes, validates, exports, and imports full offline JSON backups.
class BackupService {
  BackupService(
    this._db, {
    this._reminderScheduler = const NoopReminderScheduler(),
  });

  final AppDatabase _db;
  final ReminderScheduler _reminderScheduler;

  static const MethodChannel _fileSaverChannel =
      MethodChannel('io.github.abdelhafidrahab.habit_tracker/file_saver');

  static const XTypeGroup _jsonTypeGroup = XTypeGroup(
    label: 'JSON',
    extensions: <String>['json'],
    mimeTypes: <String>['application/json', 'text/plain'],
  );

  /// Exports all habits, completions, and settings into a formatted JSON
  /// string.
  Future<String> createBackupJson({DateTime? now}) async {
    final exportedAt = now ?? DateTime.now();
    final habits = await (_db.select(_db.habits)
          ..orderBy([(h) => OrderingTerm.asc(h.id)]))
        .get();
    final completions = await (_db.select(_db.completions)
          ..orderBy([
            (c) => OrderingTerm.asc(c.habitId),
            (c) => OrderingTerm.asc(c.date),
          ]))
        .get();
    final settingsRows = await _db.select(_db.appSettings).get();

    final payload = <String, Object?>{
      'app': BackupBundle.appIdentifier,
      'formatVersion': BackupBundle.currentFormatVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'settings': {
        for (final row in settingsRows) row.key: row.value,
      },
      'habits': [
        for (final h in habits)
          {
            'id': h.id,
            'name': h.name,
            'icon': h.icon,
            'color': h.color,
            'scheduleMask': h.scheduleMask,
            'reminderMinutes': h.reminderMinutes,
            'archivedAt': h.archivedAt?.toIso8601String(),
            'createdAt': h.createdAt.toIso8601String(),
          },
      ],
      'completions': [
        for (final c in completions)
          {
            'habitId': c.habitId,
            'date': StreakCalculator.normalizeDate(c.date).toIso8601String(),
            'completedAt': c.completedAt.toIso8601String(),
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses and validates [jsonSource] without modifying the database.
  ///
  /// Throws [BackupFormatException] with a user-readable message if invalid.
  BackupBundle parseAndValidate(String jsonSource) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonSource);
    } on FormatException {
      throw const BackupFormatException(
        'This file is not a valid JSON document.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFormatException('Backup root must be a JSON object.');
    }

    if (decoded['app'] != BackupBundle.appIdentifier) {
      throw const BackupFormatException(
        'This JSON file was not created by Habit Tracker.',
      );
    }

    final version = decoded['formatVersion'];
    if (version is! int ||
        version < 1 ||
        version > BackupBundle.currentFormatVersion) {
      throw const BackupFormatException(
        'Unsupported backup version. Please update Habit Tracker.',
      );
    }

    final exportedAt =
        _tryParseDate(decoded['exportedAt']) ?? DateTime.now();

    final rawSettings = decoded['settings'];
    final settings = <String, String>{};
    if (rawSettings is Map) {
      for (final entry in rawSettings.entries) {
        if (entry.key is String && entry.value != null) {
          settings[entry.key as String] = '${entry.value}';
        }
      }
    }

    final rawHabits = decoded['habits'];
    if (rawHabits is! List) {
      throw const BackupFormatException('Backup is missing the habits list.');
    }

    final habits = <BackupHabitRecord>[];
    final seenHabitIds = <int>{};
    for (final item in rawHabits) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Malformed habit entry in backup.');
      }
      final id = item['id'];
      final rawName = item['name'];
      if (id is! int || rawName is! String) {
        throw const BackupFormatException(
          'Each habit must have an integer id and a name.',
        );
      }
      final name = rawName.trim();
      if (name.isEmpty || name.length > 100) {
        throw const BackupFormatException(
          'Habit names in backup must be between 1 and 100 characters.',
        );
      }
      if (!seenHabitIds.add(id)) {
        throw const BackupFormatException('Duplicate habit id in backup.');
      }

      final icon = item['icon'] is String && (item['icon'] as String).isNotEmpty
          ? item['icon'] as String
          : HabitIcons.defaultName;
      final color =
          item['color'] is int ? item['color'] as int : HabitPalette.defaultColor;
      final mask = item['scheduleMask'];
      final scheduleMask = mask is int && mask >= 0 && mask <= Schedule.everyDay
          ? (mask == 0 ? Schedule.everyDay : mask)
          : Schedule.everyDay;

      final rawReminder = item['reminderMinutes'];
      int? reminderMinutes;
      if (rawReminder != null) {
        if (rawReminder is! int || !ReminderTime.isValid(rawReminder)) {
          throw const BackupFormatException(
            'Invalid reminder time in backup.',
          );
        }
        reminderMinutes = rawReminder;
      }

      final archivedAt = item['archivedAt'] == null
          ? null
          : (_tryParseDate(item['archivedAt']) ??
              (throw const BackupFormatException(
                'Invalid archivedAt timestamp in backup.',
              )));
      final createdAt = _tryParseDate(item['createdAt']) ?? exportedAt;

      habits.add(
        BackupHabitRecord(
          id: id,
          name: name,
          icon: icon,
          color: color,
          scheduleMask: scheduleMask,
          reminderMinutes: reminderMinutes,
          archivedAt: archivedAt,
          createdAt: createdAt,
        ),
      );
    }

    final rawCompletions = decoded['completions'];
    if (rawCompletions is! List) {
      throw const BackupFormatException(
        'Backup is missing the completions list.',
      );
    }

    final completions = <BackupCompletionRecord>[];
    for (final item in rawCompletions) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException(
          'Malformed completion entry in backup.',
        );
      }
      final habitId = item['habitId'];
      final date = _tryParseDate(item['date']);
      if (habitId is! int || !seenHabitIds.contains(habitId) || date == null) {
        throw const BackupFormatException(
          'Completion entry references an unknown habit or invalid date.',
        );
      }
      final normalizedDate = StreakCalculator.normalizeDate(date);
      final completedAt = _tryParseDate(item['completedAt']) ?? normalizedDate;
      completions.add(
        BackupCompletionRecord(
          habitId: habitId,
          date: normalizedDate,
          completedAt: completedAt,
        ),
      );
    }

    return BackupBundle(
      formatVersion: version,
      exportedAt: exportedAt,
      settings: settings,
      habits: habits,
      completions: completions,
    );
  }

  /// Imports a validated [bundle] into SQLite inside an atomic transaction,
  /// then reconciles scheduled reminders.
  Future<BackupImportReport> applyBackup(
    BackupBundle bundle, {
    required BackupImportMode mode,
  }) async {
    late final BackupImportReport report;

    await _db.transaction(() async {
      if (mode == BackupImportMode.replace) {
        await _db.delete(_db.completions).go();
        await _db.delete(_db.habits).go();
        await _db.delete(_db.appSettings).go();

        final idMap = <int, int>{};
        for (final h in bundle.habits) {
          final insertedId = await _db.into(_db.habits).insert(
                HabitsCompanion.insert(
                  name: h.name,
                  icon: Value(h.icon),
                  color: Value(h.color),
                  scheduleMask: Value(h.scheduleMask),
                  reminderMinutes: Value(h.reminderMinutes),
                  archivedAt: Value(h.archivedAt),
                  createdAt: Value(h.createdAt),
                ),
              );
          idMap[h.id] = insertedId;
        }

        final seenPairs = <(int, DateTime)>{};
        var completionsAdded = 0;
        for (final c in bundle.completions) {
          final mappedHabitId = idMap[c.habitId]!;
          final key = (mappedHabitId, c.date);
          if (!seenPairs.add(key)) continue;
          await _db.into(_db.completions).insert(
                CompletionsCompanion.insert(
                  habitId: mappedHabitId,
                  date: c.date,
                  completedAt: Value(c.completedAt),
                ),
              );
          completionsAdded += 1;
        }

        for (final entry in bundle.settings.entries) {
          await _db.into(_db.appSettings).insertOnConflictUpdate(
                AppSettingsCompanion.insert(key: entry.key, value: entry.value),
              );
        }

        report = BackupImportReport(
          habitsImported: bundle.habits.length,
          completionsImported: completionsAdded,
        );
      } else {
        final existingHabits = await _db.select(_db.habits).get();
        final existingByName = <String, Habit>{
          for (final h in existingHabits) h.name.trim(): h,
        };

        final idMap = <int, int>{};
        var habitsAdded = 0;

        for (final h in bundle.habits) {
          final match = existingByName[h.name];
          if (match != null) {
            idMap[h.id] = match.id;
          } else {
            final insertedId = await _db.into(_db.habits).insert(
                  HabitsCompanion.insert(
                    name: h.name,
                    icon: Value(h.icon),
                    color: Value(h.color),
                    scheduleMask: Value(h.scheduleMask),
                    reminderMinutes: Value(h.reminderMinutes),
                    archivedAt: Value(h.archivedAt),
                    createdAt: Value(h.createdAt),
                  ),
                );
            idMap[h.id] = insertedId;
            habitsAdded += 1;
          }
        }

        final existingCompletions = await _db.select(_db.completions).get();
        final existingPairs = <(int, DateTime)>{
          for (final c in existingCompletions)
            (c.habitId, StreakCalculator.normalizeDate(c.date)),
        };

        var completionsAdded = 0;
        for (final c in bundle.completions) {
          final targetHabitId = idMap[c.habitId]!;
          final key = (targetHabitId, c.date);
          if (!existingPairs.add(key)) continue;
          await _db.into(_db.completions).insert(
                CompletionsCompanion.insert(
                  habitId: targetHabitId,
                  date: c.date,
                  completedAt: Value(c.completedAt),
                ),
              );
          completionsAdded += 1;
        }

        final existingSettings = await _db.select(_db.appSettings).get();
        final existingKeys = {for (final s in existingSettings) s.key};
        for (final entry in bundle.settings.entries) {
          if (!existingKeys.contains(entry.key)) {
            await _db.into(_db.appSettings).insert(
                  AppSettingsCompanion.insert(
                    key: entry.key,
                    value: entry.value,
                  ),
                );
          }
        }

        report = BackupImportReport(
          habitsImported: habitsAdded,
          completionsImported: completionsAdded,
        );
      }
    });

    await _resyncReminders();
    return report;
  }

  /// Saves a JSON backup to a user-chosen location on the device.
  ///
  /// Uses Android's native Storage Access Framework "Save As" dialog on
  /// Android, a native save dialog on desktop, and the app's Documents folder
  /// on iOS. Returns `true` if saved, `false` if the user cancelled.
  Future<bool> saveBackupToDevice() async {
    final now = DateTime.now();
    final json = await createBackupJson(now: now);
    final stamp = DateFormat('yyyy-MM-dd').format(now);
    final suggestedName = 'habit_tracker_backup_$stamp.json';

    if (Platform.isAndroid) {
      final saved = await _fileSaverChannel.invokeMethod<bool>(
        'saveFile',
        <String, String>{
          'fileName': suggestedName,
          'mimeType': 'application/json',
          'content': json,
        },
      );
      return saved ?? false;
    }

    if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
      final location = await getSaveLocation(
        suggestedName: suggestedName,
        acceptedTypeGroups: const <XTypeGroup>[_jsonTypeGroup],
      );
      if (location == null) return false;
      await File(location.path).writeAsString(json);
      return true;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final targetFile = File(p.join(docsDir.path, suggestedName));
    await targetFile.writeAsString(json);
    return true;
  }

  /// Opens the OS share sheet with a temporary JSON backup file.
  Future<bool> shareBackup() async {
    final now = DateTime.now();
    final json = await createBackupJson(now: now);
    final stamp = DateFormat('yyyy-MM-dd').format(now);
    final suggestedName = 'habit_tracker_backup_$stamp.json';

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, suggestedName));
    await tempFile.writeAsString(json);
    await Share.shareXFiles(
      <XFile>[XFile(tempFile.path, mimeType: 'application/json')],
      subject: 'Habit Tracker Backup ($stamp)',
    );
    return true;
  }

  /// Exports a JSON backup directly to a user-chosen file on the device.
  Future<bool> exportToUserFile() => saveBackupToDevice();

  /// Opens the native file picker and parses the selected JSON backup, or
  /// returns `null` if the user dismissed the picker.
  Future<BackupBundle?> pickAndValidateBackupFile() async {
    final file = await openFile(
      acceptedTypeGroups: const <XTypeGroup>[_jsonTypeGroup],
    );
    if (file == null) return null;
    final contents = await file.readAsString();
    return parseAndValidate(contents);
  }

  Future<void> _resyncReminders() async {
    try {
      final settingsRows = await _db.select(_db.appSettings).get();
      final prefs = AppPreferences.fromMap({
        for (final r in settingsRows) r.key: r.value,
      });
      final allHabits = await _db.select(_db.habits).get();
      await _reminderScheduler.syncAll(
        preferences: prefs,
        habits: allHabits,
      );
    } catch (_) {
      // Never fail a completed database import on notification plugin issues.
    }
  }

  static DateTime? _tryParseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
