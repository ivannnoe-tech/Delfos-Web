# Desenvolvimento local

Fluxo curto para executar o `delfos-web` apontando para o `delfos-api` local.

## Pre-requisitos

- Flutter stable conforme a versao do projeto.
- Edge ou Chrome.

## Configuracao local usada

O Flutter pode estar instalado localmente em:

```text
D:\Delfos_Analytics_Project\.local-tools\.tools\flutter
```

Caches e dados locais usados para evitar escrita em diretorios globais:

```text
PUB_CACHE: D:\Delfos_Analytics_Project\.local-tools\.pub-cache
LOCALAPPDATA: D:\Delfos_Analytics_Project\.local-tools\.appdata
```

## Comandos PowerShell

```powershell
cd D:\Delfos_Analytics_Project\delfos-web
$env:Path = "D:\Delfos_Analytics_Project\.local-tools\.tools\flutter\bin;$env:Path"
$env:PUB_CACHE = "D:\Delfos_Analytics_Project\.local-tools\.pub-cache"
$env:LOCALAPPDATA = "D:\Delfos_Analytics_Project\.local-tools\.appdata"
flutter pub get
flutter run -d edge --web-port=5173 --dart-define=API_URL=http://localhost:3000
```

## Catalogos foundation

As telas administrativas de catalogo consomem endpoints temporarios da foundation do
`delfos-api`. Para listagens locais, informe os valores por `--dart-define`:

```powershell
flutter run -d edge --web-port=5173 --dart-define=API_URL=http://localhost:3000 --dart-define=DELFOS_ADMIN_KEY=dev-only-admin-key-for-local-foundation --dart-define=DELFOS_TENANT_ID=<tenantId local> --dart-define=DELFOS_ACTOR_ID=<actorId local> --dart-define=DELFOS_ACTOR_ROLE=owner
```

Variaveis suportadas:

| Variavel | Uso |
|---|---|
| `API_URL` | Base URL do `delfos-api`. |
| `DELFOS_ADMIN_KEY` | Chave administrativa temporaria da foundation. Nunca use valor real em arquivo versionado. |
| `DELFOS_TENANT_ID` | Tenant usado nas query strings dos catalogos. |
| `DELFOS_ACTOR_ID` | Contexto tecnico temporario de ator. |
| `DELFOS_ACTOR_ROLE` | Role temporaria: `owner`, `admin`, `operator` ou `viewer`. |

## Validacao

1. Abra `http://localhost:5173`.
2. Acesse `Status da API`.
3. Confirme `Base URL` como `http://localhost:3000` e `Health path` como `/health`.

## Troubleshooting

- Se `flutter` nao for reconhecido, use o caminho completo:

```powershell
D:\Delfos_Analytics_Project\.local-tools\.tools\flutter\bin\flutter.bat
```

- Se aparecer erro de `safe.directory`, registre o SDK local como seguro:

```powershell
git config --global --add safe.directory D:/Delfos_Analytics_Project/.local-tools/.tools/flutter
```

- Se build ou teste procurar caminhos antigos como `../.tools` ou `../.pub-cache`, remova `.dart_tool` e `build`, depois rode `flutter pub get` novamente com `PUB_CACHE` correto.
- Se houver erro de CORS, rode o Flutter na porta fixa `5173`.
