import 'package:delfos_web/features/credentials/data/dto/credential_dto.dart';
import 'package:delfos_web/features/credentials/data/mappers/credential_mappers.dart';
import 'package:delfos_web/features/credentials/domain/credential.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapper keeps only safe credential response fields', () {
    final credential = CredentialDto.fromJson({
      'id': 'credential-1',
      'credentialRef': 'cred_credential-1',
      'tenantId': 'tenant-1',
      'type': 'api_key',
      'provider': 'customer-api',
      'name': 'Primary',
      'status': 'active',
      'maskedPreview': '********1234',
      'secretValue': 'real-value-must-not-render',
      'protectedSecretValue': 'encrypted-value-must-not-render',
      'metadata': {'apiKey': 'real-value-must-not-render'},
    }).toDomain();

    expect(credential.name, 'Primary');
    expect(credential.maskedPreview, '********1234');
    expect(credential.hasProtectedSecret, isTrue);
    expect(
      credential.toString(),
      isNot(contains('real-value-must-not-render')),
    );
    expect(credential.toString(), isNot(contains('protectedSecretValue')));
  });

  test('mapper drops unsafe unmasked preview and sensitive provider text', () {
    final credential = CredentialDto.fromJson({
      'id': 'credential-1',
      'credentialRef': 'cred_credential-1',
      'tenantId': 'tenant-1',
      'type': 'api_key',
      'provider': 'clientSecret',
      'name': 'Primary',
      'status': 'active',
      'maskedPreview': 'plain-value',
    }).toDomain();

    expect(credential.provider, isNull);
    expect(credential.maskedPreview, isNull);
  });

  test('sensitive key detector covers common secret names', () {
    expect(isSensitiveCredentialKey('apiKey'), isTrue);
    expect(isSensitiveCredentialKey('clientSecret'), isTrue);
    expect(isSensitiveCredentialKey('authorization'), isTrue);
    expect(isSensitiveCredentialKey('provider'), isFalse);
  });
}
