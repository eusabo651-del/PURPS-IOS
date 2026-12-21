# Purpou cheats — compilação e configuração

## Identidade do app

- Nome de exibição: `Purpou cheats`.
- Tela de autenticação: `PURPOU CHEATS`, `SYSTEM KEY PURPOU` e `Digite sua key para acessar o cheat.`

## Integração de keys

A API usada pelo app é `https://keysauthapeyp.discloud.dev/`, com `POST /v1/activate` na primeira ativação e `POST /v1/validate` nas validações seguintes. Cada chamada envia o JSON `{"key":"...","device_id":"..."}` e não usa header `Authorization` nem requer `PURPOU_PROJECT_CREDENTIAL`.

A key lembrada e o `device_id` UUID permanecem armazenados no Keychain. Não é necessária configuração de secret para ativar ou validar keys.

## Compilar localmente

Requisitos: macOS com Xcode. Execute no diretório do projeto:

```bash
chmod +x build_unsigned.sh
./build_unsigned.sh
```

O arquivo gerado é `build/PurpouCheats.ipa`.

## Compilar no GitHub Actions

O workflow `.github/workflows/build.yml` compila em macOS e publica o artefato `PurpouCheats-unsigned-ipa`. A compilação não depende de `PURPOU_PROJECT_CREDENTIAL`.
