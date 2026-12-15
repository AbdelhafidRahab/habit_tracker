import 'package:drift/drift.dart';

/// Tracks user-defined habits with scheduling and lifecycle metadata.
///
/// Each habit has a weekly [scheduleMask] bitmask controlling which days
/// of the week it appears on, and an optional [archivedAt] timestamp for
/// soft-deletion.
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// Material icon name stored as text (e.g. `'check_circle'`).
  TextColumn get icon => text().withDefault(const Constant('check_circle'))();

  /// ARGB color value. Defaults to Emerald (#1B7A4E).
  IntColumn get color => integer().withDefault(const Constant(0xFF1B7A4E))();

  /// Bitmask for the weekly schedule: bit 0 = Monday … bit 6 = Sunday.
  /// A value of `0x7F` (127) means every day.
  IntColumn get scheduleMask => integer().withDefault(const Constant(0x7F))();

  /// Optional local reminder time stored as minutes since midnight (`0..1439`).
  /// `null` means no per-habit reminder is configured.
  IntColumn get reminderMinutes => integer().nullable()();

  /// Non-null when the habit has been archived (soft-deleted).
  DateTimeColumn get archivedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
