import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What the app remembers on the phone after it is closed.
abstract class LocalStore {
  Future<String?> read(String key);

  /// A null value removes the entry.
  Future<void> write(String key, String? value);
}

/// Forgets everything when the app closes. Used by the tests.
class MemoryStore implements LocalStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    value == null ? _values.remove(key) : _values[key] = value;
  }
}

/// The encrypted storage of the phone. A storage problem never stops the app:
/// the value is only forgotten.
class SecureStore implements LocalStore {
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) async {
    try {
      value == null
          ? await _storage.delete(key: key)
          : await _storage.write(key: key, value: value);
    } catch (_) {}
  }
}
