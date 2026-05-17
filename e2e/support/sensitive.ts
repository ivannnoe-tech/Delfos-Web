// Fake, non-production values injected via --dart-define for the E2E build.
// API_URL points at a dead port so no real backend is ever contacted.
export const FAKE_DART_DEFINES = {
  API_URL: 'http://127.0.0.1:3999',
  DELFOS_ADMIN_KEY: 'e2e-web-fake-admin-key-not-a-real-secret',
  DELFOS_TENANT_ID: 'e2e-web-fake-tenant',
  DELFOS_ACTOR_ID: 'e2e-web-fake-actor',
  DELFOS_ACTOR_ROLE: 'owner',
} as const;

/**
 * Patterns that must never appear in rendered UI text. These match secret
 * *values* and credential transport markers, not PT-BR UI words such as
 * "Credenciais" or "Senha", to keep the assertions stable and non-flaky.
 */
export const FORBIDDEN_PATTERNS: { name: string; pattern: RegExp }[] = [
  {
    name: 'configured admin key value',
    pattern: new RegExp(FAKE_DART_DEFINES.DELFOS_ADMIN_KEY),
  },
  { name: 'admin key header name', pattern: /x-delfos-admin-key/i },
  { name: 'admin key env var', pattern: /DELFOS_ADMIN_KEY/ },
  { name: 'bearer token', pattern: /bearer\s+[A-Za-z0-9._-]{10,}/i },
  { name: 'jwt token', pattern: /eyJ[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}/ },
  { name: 'mongodb connection string', pattern: /mongodb(\+srv)?:\/\//i },
  { name: 'sqlserver connection string', pattern: /sqlserver:\/\//i },
  { name: 'private key block', pattern: /-----BEGIN [A-Z ]*PRIVATE KEY-----/ },
  { name: 'encryption key env', pattern: /ENCRYPTION_KEY/ },
  { name: 'password assignment', pattern: /password\s*[:=]\s*\S/i },
  // A bare secret/token/credential *value* — an assignment to a non-empty
  // value. Matches transport leaks, not PT-BR UI words ("Credenciais",
  // "Senha"), keeping the assertion stable and non-flaky.
  { name: 'secret value assignment', pattern: /\bsecret\s*[:=]\s*\S/i },
  { name: 'token value assignment', pattern: /\btoken\s*[:=]\s*[A-Za-z0-9._-]{8,}/i },
  { name: 'decrypted credential marker', pattern: /decrypted/i },
];

/** Phrases implying a real connector execution actually happened. */
export const REAL_EXECUTION_PATTERNS: RegExp[] = [
  /conex(ã|a)o estabelecida/i,
  /dados reais/i,
  /resultado real/i,
  /executando consulta no conector/i,
];
