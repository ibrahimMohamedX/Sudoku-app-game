import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';

class CredentialStore {
  CredentialStore(this.store);

  final KeyValueStore store;

  String? get accessToken => store.readString(StorageKeys.accessToken);

  String? get refreshToken => store.readString(StorageKeys.refreshToken);

  String? get role => store.readString(StorageKeys.role);

  DateTime? get expiresAt {
    final raw = store.readString(StorageKeys.accessTokenExpiry);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw);
  }

  Future<void> save({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    String? role,
  }) async {
    await store.write(StorageKeys.accessToken, accessToken);
    if (role != null) {
      await store.write(StorageKeys.role, role);
    }
    if (refreshToken != null) {
      await store.write(StorageKeys.refreshToken, refreshToken);
    }
    if (expiresAt != null) {
      await store.write(
        StorageKeys.accessTokenExpiry,
        expiresAt.toIso8601String(),
      );
    }
  }

  Future<void> clearExpiry() async {
    await store.remove(StorageKeys.accessTokenExpiry);
  }

  Future<void> saveRole(String? role) async {
    if (role == null || role.isEmpty) {
      await store.remove(StorageKeys.role);
      return;
    }
    await store.write(StorageKeys.role, role);
  }

  Future<void> clear() async {
    await store.remove(StorageKeys.role);
    await store.remove(StorageKeys.accessToken);
    await store.remove(StorageKeys.refreshToken);
    await store.remove(StorageKeys.accessTokenExpiry);
  }
}
