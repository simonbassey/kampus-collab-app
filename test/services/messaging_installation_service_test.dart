import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkstryq/models/messaging_models.dart';
import 'package:inkstryq/services/messaging_api_service.dart';
import 'package:inkstryq/services/messaging_installation_service.dart';

class _Storage extends FlutterSecureStorage {
  final values = <String, String>{};
  @override
  Future<String?> read({required String key, AppleOptions? iOptions, AndroidOptions? aOptions, LinuxOptions? lOptions, WebOptions? webOptions, AppleOptions? mOptions, WindowsOptions? wOptions}) async => values[key];
  @override
  Future<void> write({required String key, required String? value, AppleOptions? iOptions, AndroidOptions? aOptions, LinuxOptions? lOptions, WebOptions? webOptions, AppleOptions? mOptions, WindowsOptions? wOptions}) async { if (value == null) { values.remove(key); } else { values[key] = value; } }
}

class _Api extends MessagingApiService {
  String? registeredId;
  @override
  Future<RegisteredDevice> registerDevice({required String installationId, required String token, required bool isIos}) async {
    registeredId = installationId;
    return RegisteredDevice(id: 1, installationId: installationId, type: 'Mobile', platform: isIos ? 'iOS' : 'Android', registeredAt: DateTime.utc(2026), isOnline: false);
  }
}

void main() {
  test('keeps a stable installation ID and stores it after successful registration', () async {
    final storage = _Storage();
    final api = _Api();
    final service = MessagingInstallationService(api: api, storage: storage);
    final first = await service.installationId();
    expect(first, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(await service.installationId(), first);
    final device = await service.register(token: 'platform-token', isIos: false);
    expect(api.registeredId, first);
    expect(device.installationId, first);
    expect(await service.registeredInstallationId(), first);
  });
}
