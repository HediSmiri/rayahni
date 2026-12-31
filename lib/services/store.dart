import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the app keeps its data: one JSON text.
abstract interface class Store {
  Future<String?> read();
  Future<void> write(String data);
  Future<void> clear();
}

/// Encrypted with a key held by the Android Keystore or the iOS Keychain.
class SecureStore implements Store {
  static const _key = 'rayahni';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String data) => _storage.write(key: _key, value: data);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class MemoryStore implements Store {
  MemoryStore([this.data]);

  String? data;

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String data) async => this.data = data;

  @override
  Future<void> clear() async => data = null;
}
