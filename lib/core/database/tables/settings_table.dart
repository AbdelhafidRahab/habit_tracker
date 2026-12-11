import 'package:drift/drift.dart';

/// Key-value store for user preferences (theme accent, first weekday,
/// reminder defaults, etc.).
///
/// Named [AppSettings] to avoid colliding with Flutter's built-in
/// `Settings` widget.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
