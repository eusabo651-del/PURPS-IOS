# Configuração pendente — System Key PURPOU

O app está ligado ao serviço PURPOU EXTERNAL (`https://keysauthapeyp.discloud.dev/`). O projeto `PURPOU CHEATS` já existe no painel, mas o secret GitHub Actions ainda não foi gravado.

1. No GitHub, abra `eusabo651-del/PURPS-IOS` → **Settings** → **Secrets and variables** → **Actions**.
2. Crie um repository secret chamado `PURPOU_PROJECT_CREDENTIAL`.
3. Use a credencial de projeto `proj_...` correspondente a `PURPOU CHEATS`.
4. Execute o workflow **Build unsigned iOS IPA**. O artefato gerado será `PurpouCheats-unsigned-ipa`.

O ZIP não contém a credencial. Até o secret ser configurado, o app mostrará a mensagem de configuração pendente e não fará chamadas de ativação. A API exige `POST /v1/activate` para a primeira ativação e `POST /v1/validate` depois, com `Authorization: Bearer ...`, `key` e `device_id`.

O projeto credencial é usado pelo cliente iOS e, portanto, fica presente no `Info.plist` dentro do IPA resultante. Um secret do GitHub mantém o valor fora do código-fonte, mas não impede sua extração do app distribuído.
