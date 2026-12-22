# 🔥 INJECT BYPASS - Guia de Compilação

## 📦 App Configurado

✅ **Logo:** INJECT (vermelho) + BYPASS (branco)  
✅ **Cores:** Vermelho + Preto  
✅ **Login:** Senha fixa `123` (sem API)  
✅ **Sistema:** 100% funcional  

---

## 🚀 OPÇÃO 1: Compilar no GitHub Actions (Recomendado)

### **Passo 1: Criar Repositório**
1. Acessa: https://github.com/new
2. Nome: `inject-bypass`
3. Tipo: **Privado** (recomendado)
4. Clica em **Create repository**

### **Passo 2: Criar Token de Acesso**
1. Vai em: https://github.com/settings/tokens
2. Clica em **Generate new token (classic)**
3. Nome: `inject-bypass-build`
4. Permissões: Marca **☑ repo** (todas)
5. Clica em **Generate token**
6. **COPIA O TOKEN** (começa com `ghp_...`)

### **Passo 3: Configurar push_to_github.bat**
Edita o arquivo `push_to_github.bat` e muda:

```batch
set GITHUB_USER=SEU_USERNAME_GITHUB
set GITHUB_REPO=inject-bypass
set GITHUB_TOKEN=COLA_SEU_TOKEN_AQUI
```

### **Passo 4: Fazer Upload**
1. Clica 2x em `push_to_github.bat`
2. Aguarda download do Git (primeira vez)
3. Aguarda upload (~30 segundos)

### **Passo 5: Baixar IPA Compilado**
1. Vai em: `https://github.com/SEU_USER/inject-bypass/actions`
2. Aguarda build terminar (~3-5 minutos)
3. Clica no build que terminou
4. Em **Artifacts**, baixa: `InjectBypass-unsigned-ipa`
5. Extrai o arquivo `.zip`

---

## 📱 OPÇÃO 2: Instalar no iPhone (Sideloadly)

### **Requisitos:**
- Sideloadly instalado → https://sideloadly.io
- iPhone conectado com cabo USB
- Apple ID (email da sua conta Apple)

### **Passos:**
1. Abre **Sideloadly**
2. Arrasta `InjectBypass.ipa` para o Sideloadly
3. Coloca teu **Apple ID** e **senha**
4. Clica em **Advanced Options**:
   - Bundle ID: `com.injectbypass.app`
5. Clica em **Start**
6. Coloca código **2FA** quando pedir
7. Aguarda instalar (~2 minutos)

### **No iPhone:**
1. **Ajustes** → **Geral** → **VPN e Gerenciamento de Dispositivo**
2. Clica no perfil do desenvolvedor
3. Clica em **Confiar**
4. Abre o app **INJECT BYPASS**
5. Digita senha: **123**
6. Aproveita! 🎮

---

## ⚠️ Notas Importantes

### **Apple ID Gratuito:**
- App funciona por **7 dias**
- Depois precisa reinstalar via Sideloadly

### **Apple Developer ($99/ano):**
- App funciona por **1 ano**
- Sem necessidade de reinstalar

### **Jailbreak:**
- Com jailbreak, instala permanente

---

## 🔐 Login no App

**Senha:** `123`

✅ Validação 100% local (sem internet)  
✅ Pode salvar no Keychain  
✅ Login instantâneo  

---

## 🎨 Design

- Logo: **INJECT** (vermelho) + **BYPASS** (branco)
- Tema: Vermelho `#FF0000` + Preto
- Interface moderna Dark Mode
- Animações suaves

---

## 📋 Patches Incluídos

### FF NORMAL:
- Hs Alto
- Hs pescoço
- Holograma
- Magic
- Skin Mendela
- Skin V1

### FF MAX:
- Hs Alto
- Hs pescoço
- Holograma
- Magic
- Skin Mendela
- Skin V1

---

## 🛠️ Suporte

**iOS Suportado:** 17.0 - 18.7.1

**Devices:** iPhone 8 ou superior

---

## ⚡ Build Local (Apenas se tiver Mac)

```bash
chmod +x build_unsigned.sh
./build_unsigned.sh
```

IPA gerado em: `build/InjectBypass.ipa`

---

**Desenvolvido por INJECT BYPASS** 🔥
