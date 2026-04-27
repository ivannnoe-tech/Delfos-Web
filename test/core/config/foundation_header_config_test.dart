import 'package:delfos_web/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds temporary foundation headers when values are configured', () {
    const config = FoundationHeaderConfig(
      adminKey: 'dev-only-admin-key',
      tenantId: '662d4f6e7a1c2b00124f0001',
      actorId: 'dev-actor-001',
      actorRole: 'owner',
    );

    final headers = config.toHeaders();

    expect(headers['x-delfos-admin-key'], 'dev-only-admin-key');
    expect(headers['x-delfos-tenant-id'], '662d4f6e7a1c2b00124f0001');
    expect(headers['x-delfos-actor-id'], 'dev-actor-001');
    expect(headers['x-delfos-actor-role'], 'owner');
  });

  test('omits empty values and invalid temporary role', () {
    const config = FoundationHeaderConfig(
      adminKey: '',
      tenantId: 'tenant-1',
      actorId: '',
      actorRole: 'super-admin',
    );

    final headers = config.toHeaders();

    expect(headers.containsKey('x-delfos-admin-key'), isFalse);
    expect(headers['x-delfos-tenant-id'], 'tenant-1');
    expect(headers.containsKey('x-delfos-actor-id'), isFalse);
    expect(headers.containsKey('x-delfos-actor-role'), isFalse);
  });
}
