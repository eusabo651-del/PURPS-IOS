# Purpou cheats — projeto iOS

Projeto Xcode iOS 16+ para o app Purpou cheats. O repositório mantém as telas, serviços, recursos, patches e o script `build_unsigned.sh` para gerar um IPA não assinado em macOS com Xcode.

## Sistema de keys

O app usa a API PURPOU EXTERNAL em `https://keysauthapeyp.discloud.dev/`. A tela envia a key e um `device_id` UUID persistido no Keychain. A primeira validação usa `POST /v1/activate`; sessões posteriores usam `POST /v1/validate`. Ambas enviam `Authorization: Bearer <credencial do projeto>` e JSON `{"key":"...","device_id":"..."}`. O app não contém nem solicita a senha administrativa.

A configuração do secret está pendente. Para habilitá-la no repositório GitHub, crie um Actions repository secret chamado `PURPOU_PROJECT_CREDENTIAL` com a credencial de projeto correspondente a `PURPOU CHEATS`. A credencial não é incluída neste ZIP nem no código-fonte. Sem ela, o app abre a tela de key e informa que a configuração está pendente.

Quando definido, o workflow injeta o valor no `Info.plist` do IPA durante a compilação. Como qualquer credencial usada por um cliente iOS, esse valor pode ser extraído do aplicativo compilado; o secret evita colocá-lo no repositório, mas não o transforma em um segredo impossível de obter no dispositivo.

## Compilar

Em macOS com Xcode:

```bash
./build_unsigned.sh
```

O IPA será gerado em `build/PurpouCheats.ipa`. Para uma compilação local com autenticação, defina `PURPOU_PROJECT_CREDENTIAL` no ambiente antes de executar o script. No GitHub Actions, o workflow raiz lê o secret de mesmo nome.
