import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/messaging_models.dart';
import 'messaging_api_service.dart';

/// Persists an opaque app installation ID and binds it to the authenticated
/// user only after the backend accepts a platform registration token.
class MessagingInstallationService {
  MessagingInstallationService({
    MessagingApiService? api,
    FlutterSecureStorage? storage,
  }) : _api = api ?? MessagingApiService(),
       _storage = storage ?? const FlutterSecureStorage();

  static const _idKey = 'messaging_installation_id';
  static const _registeredKey = 'messaging_installation_registered';
  final MessagingApiService _api;
  final FlutterSecureStorage _storage;

  Future<String> installationId() async {
    final existing = await _storage.read(key: _idKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final value = _newUuid();
    await _storage.write(key: _idKey, value: value);
    return value;
  }

  Future<String?> registeredInstallationId() async {
    final isRegistered = await _storage.read(key: _registeredKey) == 'true';
    return isRegistered ? _storage.read(key: _idKey) : null;
  }

  Future<RegisteredDevice> register({
    required String token,
    required bool isIos,
  }) async {
    if (token.trim().isEmpty)
      throw ArgumentError.value(token, 'token', 'Must not be empty');
    final id = await installationId();
    final device = await _api.registerDevice(
      installationId: id,
      token: token,
      isIos: isIos,
    );
    await _storage.write(key: _registeredKey, value: 'true');
    return device;
  }

  Future<String?> currentUserId() async {
    try {
      // ConversationParticipant.id is the backend profile userId. JWT subject
      // claims are not guaranteed to use the same ID representation, so using
      // one as a fallback can make every direct header include the wrong peer.
      return await _api.currentUserId();
    } catch (_) {
      return null;
    }
  }

  String _newUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex =
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
