import 'package:habit_tracker/core/database/app_database.dart';

/// Persists user preferences as key-value pairs.
///
/// All values are stored as strings; callers are responsible for
/// parsing to the appropriate type (int, bool, enum, etc.).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// Reads a setting by [key]. Returns `null` if the key has not been set.
  Future<String?> get(String key) async {
    final row = await (_db.select(_db.appSettings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  /// Reads every persisted setting as a key-value map.
  Future<Map<String, String>> getAll() async {
    final rows = await _db.select(_db.appSettings).get();
    return {for (final row in rows) row.key: row.value};
  }

  /// Watches all settings reactively as a key-value map.
  Stream<Map<String, String>> watchAll() {
    return _db.select(_db.appSettings).watch().map(
          (rows) => {for (final row in rows) row.key: row.value},
        );
  }

  /// Writes a setting. Performs an upsert — inserts the key if it does not
  /// exist, or updates the value if it does.
  Future<void> set(String key, String value) {
    return _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: key, value: value),
        );
  }

  /// Removes a setting by [key]. No-op if the key does not exist.
  Future<void> remove(String key) {
    return (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
  }

  /// Watches a single setting reactively. Emits `null` when the key is unset.
  Stream<String?> watch(String key) {
    return (_db.select(_db.appSettings)
          ..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }
}
