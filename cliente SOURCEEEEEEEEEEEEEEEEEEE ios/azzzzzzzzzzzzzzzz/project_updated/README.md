# Purpou cheats — projeto iOS

Projeto Xcode iOS 16+ para o app Purpou cheats. O repositório mantém as telas, serviços, recursos, patches e o script `build_unsigned.sh` para gerar um IPA não assinado em macOS com Xcode.

## Sistema de keys

O app usa a API PURPOU EXTERNAL em `https://keysauthapeyp.discloud.dev/`. A tela envia a key e um `device_id` UUID persistido no Keychain. A primeira validação usa `POST /v1/activate`; sessões posteriores usam `POST /v1/validate`. Ambos enviam apenas o JSON `{"key":"...","device_id":"..."}`, sem header `Authorization` e sem depender de `PURPOU_PROJECT_CREDENTIAL`. O app não contém nem solicita a senha administrativa.

A key lembrada e o identificador do dispositivo continuam armazenados no Keychain. As respostas e falhas da API continuam sendo apresentadas na tela de autenticação.

## Compilar

Em macOS com Xcode:

```bash
./build_unsigned.sh
```

O IPA será gerado em `build/PurpouCheats.ipa`. Não é necessária variável ou secret de credencial para compilar ou usar a tela de ativação.
