# Integração — System Key PURPOU

O app usa o serviço PURPOU EXTERNAL (`https://keysauthapeyp.discloud.dev/`). A ativação envia `POST /v1/activate`; as validações posteriores enviam `POST /v1/validate`. Ambas as chamadas enviam `key` e `device_id` no corpo JSON, sem header `Authorization`.

Não é necessário criar ou configurar o secret `PURPOU_PROJECT_CREDENTIAL`. A key lembrada e o UUID do dispositivo continuam armazenados no Keychain. O app apresenta as respostas de erro devolvidas pela API e informa falhas de conexão.
