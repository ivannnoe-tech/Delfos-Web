const connectionTypes = ['customer_api'];
const connectionAuthTypes = [
  'none',
  'api_key_header',
  'bearer_token',
  'basic',
  'oauth2_client_credentials',
];
const connectionStatuses = ['draft', 'inactive', 'active'];

class ConnectionFormResult {
  const ConnectionFormResult({
    required this.name,
    required this.status,
    required this.allowedHeaders,
    required this.metadata,
    this.type,
    this.baseUrl,
    this.authType,
    this.credentialRef,
  });

  final String name;
  final String? type;
  final String? baseUrl;
  final String? authType;
  final String? credentialRef;
  final List<String> allowedHeaders;
  final Map<String, Object?> metadata;
  final String status;
}
