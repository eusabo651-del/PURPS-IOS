# Purpou cheats — compilação e configuração

## Identidade do app

- Nome de exibição: `Purpou cheats`.
- Tela de autenticação: `PURPOU CHEATS`, `SYSTEM KEY PURPOU` e `Digite sua key para acessar o cheat.`
- A credencial `PURPOU_PROJECT_CREDENTIAL` não está incluída no ZIP nem no código-fonte.

## Configurar a integração de keys

A API usada pelo app é `https://keysauthapeyp.discloud.dev/`, com `POST /v1/activate` na primeira ativação e `POST /v1/validate` nas validações seguintes. O cliente envia a key, um `device_id` UUID armazenado no Keychain e o header `Authorization: Bearer <credencial do projeto>`.

A configuração do secret ainda está pendente. No repositório GitHub, abra **Settings → Secrets and variables → Actions → New repository secret** e crie `PURPOU_PROJECT_CREDENTIAL` com a credencial do projeto `PURPOU CHEATS`. O valor não deve ser colocado em arquivo versionado. Sem esse secret, o build compila, mas a tela de autenticação informa que falta configurar a credencial.

A credencial é incorporada ao `Info.plist` do IPA durante o build e pode ser extraída do app instalado; guardar o valor como secret protege o código-fonte, não o binário distribuído.

## Compilar localmente

Requisitos: macOS com Xcode. Execute no diretório do projeto:

```bash
chmod +x build_unsigned.sh
./build_unsigned.sh
```

O arquivo gerado é `build/PurpouCheats.ipa`. Para incluir a credencial numa compilação local, disponibilize `PURPOU_PROJECT_CREDENTIAL` apenas no ambiente do processo que executa o script.

## Compilar no GitHub Actions

O workflow raiz `.github/workflows/build-ios.yml` compila em macOS e publica o artefato `PurpouCheats-unsigned-ipa`. Ele lê o secret opcional `PURPOU_PROJECT_CREDENTIAL`; se estiver ausente, o IPA é produzido com a configuração pendente e exibe essa condição na tela de autenticação.
