import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:serve_to_be_free/core/services/mqtt_service_native.dart';

/// The MQTT service has no built-in broker account: without configured
/// credentials it must not open a connection at all. Until 2026-12 it fell
/// back to a shared account whose password was published in this repository.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Stands in for the broker on a free loopback port and records every
  // connection made to it, so the test proves that nothing connects.
  late ServerSocket broker;
  late List<Socket> accepted;

  setUp(() async {
    broker = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    accepted = <Socket>[];
    broker.listen(accepted.add);
  });

  tearDown(() async {
    for (final socket in accepted) {
      socket.destroy();
    }
    await broker.close();
  });

  test('without stored credentials nothing connects, and the log says why',
      () async {
    FlutterSecureStorage.setMockInitialValues({
      'mqtt_host': '127.0.0.1',
      'mqtt_port': '${broker.port}',
    });
    final records = <LogRecord>[];
    Logger.root.level = Level.ALL;
    final subscription = Logger.root.onRecord.listen(records.add);
    addTearDown(subscription.cancel);

    final service = MqttService();
    await service.initialize();
    final reconnected = await service.reconnect();
    // Long enough for a TCP connect to loopback to be accepted.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(accepted, isEmpty,
        reason: 'no connection may be opened without credentials');
    expect(reconnected, isFalse);
    expect(service.isConnected, isFalse);
    expect(
      records.where(
          (r) => r.message.contains('MQTT credentials are not configured')),
      isNotEmpty,
    );
  });

  test('a stored user name without a password does not connect either',
      () async {
    FlutterSecureStorage.setMockInitialValues({
      'mqtt_host': '127.0.0.1',
      'mqtt_port': '${broker.port}',
      'mqtt_username': 'someone',
    });

    final service = MqttService();
    await service.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(accepted, isEmpty);
    expect(service.isConnected, isFalse);
  });
}
