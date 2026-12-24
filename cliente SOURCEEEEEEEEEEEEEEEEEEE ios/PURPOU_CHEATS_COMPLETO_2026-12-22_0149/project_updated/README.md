# 🎮 PURPOU CHEATS - iOS

App de patches para Free Fire iOS com tema preto e branco.

## ✨ Características

- 🎨 **Design:** Tema preto e branco moderno
- 🔐 **Autenticação:** Sistema de validação de chaves via API
- ⚡ **Patches Disponíveis:** 
  - Aim Head
  - Aim Body  
  - Dress Hologram
- 📱 **Compatibilidade:** Free Fire Normal e Free Fire MAX

## 🚀 Como Usar no GitHub Actions

### 1. Crie seu repositório no GitHub
- Vá em https://github.com/new
- Crie um repositório **privado**
- Nome sugerido: `purpou-cheats-ios`

### 2. Faça upload do código
- Use o arquivo `push_to_github.bat` 
- Ou faça upload manual dos arquivos

### 3. Compile automaticamente
- Vá em **Actions** no seu repositório
- Clique em **Build IPA**
- Clique em **Run workflow**
- Aguarde ~3-5 minutos

### 4. Baixe o IPA compilado
- Após a compilação, vá em **Actions**
- Clique no workflow concluído
- Em **Artifacts**, baixe: `PurpouCheats-unsigned-ipa`

## 📱 Instalar no iPhone

Use **Sideloadly**, **AltStore** ou **Esign**:

1. Conecte o iPhone no PC
2. Abra o Sideloadly
3. Arraste o `PurpouCheats.ipa`
4. Coloque seu Apple ID
5. Clique em **Start**

## 🔑 Sistema de Chaves

- API: `https://keysauthapeyp.discloud.dev/`
- O app valida a chave antes de permitir acesso
- Chaves podem ser gerenciadas pela API

## 🛠️ Desenvolvimento

**Requisitos:**
- macOS com Xcode 15+
- iOS 17+ para compilar

**Compilar localmente:**
```bash
chmod +x build_unsigned.sh
./build_unsigned.sh
```

O IPA será gerado em: `build/PurpouCheats.ipa`

## 📁 Estrutura do Projeto

- `ThreeOneOSFive/views`: Interfaces do app e sistema de design
- `ThreeOneOSFive/helpers`: Serviços internos (arquivos, patches, licença)
- `ThreeOneOSFive/Assets.xcassets`: Ícones e imagens
- `ThreeOneOSFive/Patches`: Arquivos .3105 dos patches
- `.github/workflows/build.yml`: Workflow do GitHub Actions

---

**Desenvolvido por dev dntk** 🔥
