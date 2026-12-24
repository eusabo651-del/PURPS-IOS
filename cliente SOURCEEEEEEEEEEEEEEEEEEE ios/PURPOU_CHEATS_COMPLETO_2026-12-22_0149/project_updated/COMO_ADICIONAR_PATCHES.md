# ⚠️ IMPORTANTE: Como Adicionar os Patches no Xcode

## Problema
Os arquivos `.3105` (patches) precisam estar incluídos no app bundle para funcionar.

## Solução Rápida

### Opção 1: Adicionar no Xcode (Recomendado)

1. Abra o projeto `ThreeOneOSFive.xcodeproj` no Xcode
2. No navegador lateral esquerdo, clique com botão direito em `ThreeOneOSFive`
3. Escolha **"Add Files to ThreeOneOSFive..."**
4. Selecione os 6 arquivos `.3105`:
   - `Cryptroic File (6).3105`
   - `Cryptroic File (8).3105`
   - `Cryptroic File (12).3105`
   - `OGIOS File (6).3105`
   - `OGIOS File (8).3105`
   - `OGIOS File (12).3105`
5. **IMPORTANTE:** Marque a opção **"Copy items if needed"**
6. **IMPORTANTE:** Marque o target **"Cryptroic"**
7. Clique em **Add**

### Opção 2: Verificar se estão incluídos

1. No Xcode, clique no projeto (ícone azul no topo)
2. Selecione o target **"Cryptroic"**
3. Vá na aba **"Build Phases"**
4. Expanda **"Copy Bundle Resources"**
5. Verifique se os 6 arquivos `.3105` estão na lista
6. Se não estiverem, clique no **"+"** e adicione eles

## Como Testar

1. Compile e instale o app no iPhone
2. Abra o app
3. Se os patches aparecerem na lista = **funcionou!**
4. Se aparecer "PACKAGE NOT FOUND" = patches não estão no bundle

## GitHub Actions

No GitHub Actions, o problema é automaticamente resolvido porque o script `build_unsigned.sh` move os arquivos `.3105` para dentro do bundle durante a compilação.

## Localização dos Patches

Os patches devem estar em:
- `ThreeOneOSFive/*.3105` (raiz do projeto)
- OU `ThreeOneOSFive/Patches/*.3105` (pasta Patches)

**Patches atuais:**
- Cryptroic File (6).3105 → **Aim Head** (FF Normal)
- Cryptroic File (12).3105 → **Aim Body** (FF Normal)
- Cryptroic File (8).3105 → **Dress Hologram** (FF Normal)
- OGIOS File (6).3105 → **Aim Head** (FF MAX)
- OGIOS File (12).3105 → **Aim Body** (FF MAX)
- OGIOS File (8).3105 → **Dress Hologram** (FF MAX)

Ambos funcionam desde que estejam **adicionados ao target** no Xcode.
