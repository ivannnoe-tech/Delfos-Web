const credentialTypes = [
  'api_key',
  'bearer_token',
  'basic_auth',
  'oauth_client',
  'database_connection_string',
  'custom',
];

class CredentialFormResult {
  const CredentialFormResult({
    required this.name,
    required this.type,
    required this.secretValue,
    this.provider,
    this.connectionId,
  });

  final String name;
  final String type;
  final String? provider;
  final String? connectionId;
  final String secretValue;
}

class CredentialSecretResult {
  const CredentialSecretResult({
    required this.secretValue,
  });

  final String secretValue;
}
