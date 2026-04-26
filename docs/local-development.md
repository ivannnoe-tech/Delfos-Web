# Desenvolvimento local

Fluxo curto para executar o `delfos-web` apontando para o `delfos-api` local.

## Pré-requisitos

- Flutter stable conforme a versão do projeto.
- Edge ou Chrome.

## Configuração local usada

O Flutter pode estar instalado localmente em:

```text
D:\Delfos_Analytics_Project\.local-tools\.tools\flutter
```

Caches e dados locais usados para evitar escrita em diretórios globais:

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

## Validação

1. Abra `http://localhost:5173`.
2. Acesse `Status da API`.
3. Confirme `Base URL` como `http://localhost:3000` e `Health path` como `/health`.

## Troubleshooting

- Se `flutter` não for reconhecido, use o caminho completo:

```powershell
D:\Delfos_Analytics_Project\.local-tools\.tools\flutter\bin\flutter.bat
```

- Se aparecer erro de `safe.directory`, registre o SDK local como seguro:

```powershell
git config --global --add safe.directory D:/Delfos_Analytics_Project/.local-tools/.tools/flutter
```

- Se build ou teste procurar caminhos antigos como `../.tools` ou `../.pub-cache`, remova `.dart_tool` e `build`, depois rode `flutter pub get` novamente com `PUB_CACHE` correto.
- Se houver erro de CORS, rode o Flutter na porta fixa `5173`.
