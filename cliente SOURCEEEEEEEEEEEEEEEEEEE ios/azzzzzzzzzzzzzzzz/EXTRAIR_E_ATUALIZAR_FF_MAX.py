"""
╔══════════════════════════════════════════════════════════════╗
║  CRYPTROIC - EXTRATOR AUTOMÁTICO FREE FIRE MAX               ║
║  Extrai arquivos do IPA e gera patches automaticamente       ║
╚══════════════════════════════════════════════════════════════╝

COMO USAR:
1. Baixa o Free Fire Max.ipa atualizado
2. Coloca o .ipa na pasta "ipa_input"
3. Roda este script
4. Escolhe quais patches quer gerar
5. Arquivos são copiados e patches gerados automaticamente
"""

import os
import sys
import zipfile
import shutil
import subprocess
from pathlib import Path

sys.stdout.reconfigure(encoding='utf-8')

# ═══════════════════════════════════════════════════════════════
# CONFIGURAÇÕES
# ═══════════════════════════════════════════════════════════════

BASE_DIR = Path(__file__).parent
IPA_INPUT = BASE_DIR / "ipa_input"
EXTRACT_DIR = BASE_DIR / "ipa_extracted"

# Caminhos dos scripts de patch
FF_MAX_DIR = BASE_DIR / "ff max"
CACHE_SCRIPT = FF_MAX_DIR / "atualiza cache"
OPTIONALAB_SCRIPT = FF_MAX_DIR / "atualiza optionalab"
SHADERS_SCRIPT = FF_MAX_DIR / "atualiza shaders"

# Caminhos dentro do IPA do Free Fire
IPA_PATHS = {
    "cache": "Documents/contentcache/Compulsory/ios/gameassetbundles/",
    "optionalab": "Documents/contentcache/Optional/ios/optionalavatarres/gameassetbundles/",
    "shaders": "Documents/contentcache/Optional/ios/gameassetbundles/"
}

# ═══════════════════════════════════════════════════════════════
# FUNÇÕES AUXILIARES
# ═══════════════════════════════════════════════════════════════

def print_header():
    print("\n" + "="*70)
    print("  CRYPTROIC - EXTRATOR AUTOMÁTICO FREE FIRE MAX")
    print("="*70)

def print_step(step, msg):
    print(f"\n[PASSO {step}] {msg}")
    print("-" * 70)

def find_ipa():
    """Procura arquivo .ipa na pasta ipa_input"""
    if not IPA_INPUT.exists():
        IPA_INPUT.mkdir(parents=True)
        raise FileNotFoundError(
            f"❌ Pasta 'ipa_input' criada!\n"
            f"   Coloca o Free Fire Max.ipa lá e roda de novo."
        )
    
    ipa_files = list(IPA_INPUT.glob("*.ipa"))
    
    if not ipa_files:
        raise FileNotFoundError(
            f"❌ Nenhum arquivo .ipa encontrado em: {IPA_INPUT}\n"
            f"   Baixa o Free Fire Max.ipa e coloca nessa pasta."
        )
    
    if len(ipa_files) > 1:
        print(f"⚠️  Múltiplos IPAs encontrados, usando: {ipa_files[0].name}")
    
    return ipa_files[0]

def extract_ipa(ipa_path):
    """Extrai o IPA (renomeia para .zip e descompacta)"""
    print(f"📦 Extraindo: {ipa_path.name}")
    
    # Limpa diretório de extração
    if EXTRACT_DIR.exists():
        shutil.rmtree(EXTRACT_DIR)
    EXTRACT_DIR.mkdir(parents=True)
    
    # Extrai o IPA (é um ZIP)
    try:
        with zipfile.ZipFile(ipa_path, 'r') as zip_ref:
            zip_ref.extractall(EXTRACT_DIR)
        print("✅ IPA extraído com sucesso!")
        return True
    except Exception as e:
        print(f"❌ Erro ao extrair IPA: {e}")
        return False

def find_app_folder():
    """Localiza a pasta .app dentro do Payload"""
    payload_dir = EXTRACT_DIR / "Payload"
    
    if not payload_dir.exists():
        raise FileNotFoundError("❌ Pasta 'Payload' não encontrada no IPA!")
    
    app_folders = list(payload_dir.glob("*.app"))
    
    if not app_folders:
        raise FileNotFoundError("❌ Nenhuma pasta .app encontrada no Payload!")
    
    return app_folders[0]

def copy_files(app_folder, file_type):
    """Copia arquivos do IPA para as pastas corretas"""
    source_path = app_folder / IPA_PATHS[file_type]
    
    if not source_path.exists():
        print(f"⚠️  Caminho não encontrado: {IPA_PATHS[file_type]}")
        return False
    
    # Define destino baseado no tipo
    if file_type == "cache":
        dest_dir = CACHE_SCRIPT / "cache_novo"
    elif file_type == "optionalab":
        dest_dir = OPTIONALAB_SCRIPT / "optionalab_novo"
    elif file_type == "shaders":
        dest_dir = SHADERS_SCRIPT / "shaders_novo"
    
    # Limpa pasta destino
    if dest_dir.exists():
        shutil.rmtree(dest_dir)
    dest_dir.mkdir(parents=True)
    
    # Copia todos os arquivos
    files_copied = 0
    for file in source_path.iterdir():
        if file.is_file():
            shutil.copy2(file, dest_dir / file.name)
            files_copied += 1
    
    print(f"✅ {files_copied} arquivo(s) copiado(s) para: {dest_dir.name}")
    return files_copied > 0

def run_patch_generator(script_type, slot_number):
    """Executa o gerador de patch automaticamente"""
    if script_type == "cache":
        script_dir = CACHE_SCRIPT
        bat_file = "GERAR PATCH.bat"
    elif script_type == "optionalab":
        script_dir = OPTIONALAB_SCRIPT
        bat_file = "GERAR PATCH.bat"
    elif script_type == "shaders":
        script_dir = SHADERS_SCRIPT
        bat_file = "GERAR PATCH.bat"
    
    bat_path = script_dir / bat_file
    
    if not bat_path.exists():
        print(f"❌ Script não encontrado: {bat_path}")
        return False
    
    print(f"🔧 Gerando patch {script_type.upper()} no slot {slot_number}...")
    
    try:
        # Executa o BAT com input automático
        process = subprocess.Popen(
            [str(bat_path)],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            cwd=str(script_dir),
            text=True,
            shell=True
        )
        
        # Envia o número do slot
        stdout, stderr = process.communicate(input=f"{slot_number}\n")
        
        if "OK" in stdout or "gerado" in stdout:
            print("✅ Patch gerado com sucesso!")
            return True
        else:
            print(f"⚠️  Resultado: {stdout}")
            return False
            
    except Exception as e:
        print(f"❌ Erro ao gerar patch: {e}")
        return False

def choose_patches():
    """Menu para escolher quais patches gerar"""
    print("\n" + "="*70)
    print("  QUAIS PATCHES VOCÊ QUER GERAR?")
    print("="*70)
    print("\n  1 = Cache (Compulsory)")
    print("  2 = OptionalAB (Avatar Resources)")
    print("  3 = Shaders (Optional)")
    print("  4 = TODOS (Cache + OptionalAB + Shaders)")
    print("="*70)
    
    while True:
        choice = input("\nDigita o número (1-4): ").strip()
        if choice in ["1", "2", "3", "4"]:
            return choice
        print("❌ Opção inválida!")

def choose_slot():
    """Menu para escolher o slot do patch"""
    print("\n" + "="*70)
    print("  ESCOLHE O SLOT DO PATCH")
    print("="*70)
    print("\n  1 = Hs Alto       (File 6)")
    print("  2 = Hs pescoco    (File 7)")
    print("  3 = Holograma     (File 8)")
    print("  4 = Magic         (File 10)")
    print("  5 = Skin Mendela  (File 12)")
    print("  6 = Skin V1       (File 14)")
    print("="*70)
    
    while True:
        choice = input("\nDigita o número do slot (1-6): ").strip()
        if choice in ["1", "2", "3", "4", "5", "6"]:
            return choice
        print("❌ Slot inválido!")

# ═══════════════════════════════════════════════════════════════
# FLUXO PRINCIPAL
# ═══════════════════════════════════════════════════════════════

def main():
    try:
        print_header()
        
        # PASSO 1: Encontrar IPA
        print_step(1, "Procurando arquivo IPA")
        ipa_path = find_ipa()
        print(f"✅ IPA encontrado: {ipa_path.name}")
        
        # PASSO 2: Extrair IPA
        print_step(2, "Extraindo IPA")
        if not extract_ipa(ipa_path):
            return
        
        # PASSO 3: Localizar pasta .app
        print_step(3, "Localizando arquivos do jogo")
        app_folder = find_app_folder()
        print(f"✅ App encontrado: {app_folder.name}")
        
        # PASSO 4: Escolher patches
        print_step(4, "Configuração dos patches")
        patch_choice = choose_patches()
        slot_choice = choose_slot()
        
        # PASSO 5: Copiar arquivos e gerar patches
        print_step(5, "Copiando arquivos e gerando patches")
        
        patches_to_generate = []
        
        if patch_choice == "1":
            patches_to_generate = ["cache"]
        elif patch_choice == "2":
            patches_to_generate = ["optionalab"]
        elif patch_choice == "3":
            patches_to_generate = ["shaders"]
        elif patch_choice == "4":
            patches_to_generate = ["cache", "optionalab", "shaders"]
        
        success_count = 0
        
        for patch_type in patches_to_generate:
            print(f"\n{'='*70}")
            print(f"  Processando: {patch_type.upper()}")
            print(f"{'='*70}")
            
            # Copia arquivos
            if copy_files(app_folder, patch_type):
                # Gera patch
                if run_patch_generator(patch_type, slot_choice):
                    success_count += 1
        
        # PASSO 6: Resumo final
        print("\n" + "="*70)
        print("  PROCESSO CONCLUÍDO!")
        print("="*70)
        print(f"\n✅ {success_count}/{len(patches_to_generate)} patch(es) gerado(s) com sucesso!")
        print(f"\n📁 Patches salvos em:")
        print(f"   {BASE_DIR / 'project_updated' / 'ThreeOneOSFive' / 'Patches'}")
        print(f"\n🚀 PRÓXIMOS PASSOS:")
        print(f"   1. Acessa: https://github.com/emathuesantonioffc-boop/cryptroic/upload/main/ThreeOneOSFive/Patches")
        print(f"   2. Faz upload dos arquivos .3105")
        print(f"   3. Aguarda o build automático (~2 min)")
        print(f"   4. Baixa o IPA em Actions > Artifacts")
        print(f"   5. Instala com Sideloadly no iPhone")
        
        # Limpa extração
        print(f"\n🧹 Limpando arquivos temporários...")
        if EXTRACT_DIR.exists():
            shutil.rmtree(EXTRACT_DIR)
        print(f"✅ Limpeza concluída!")
        
    except FileNotFoundError as e:
        print(f"\n{e}")
    except Exception as e:
        print(f"\n❌ ERRO: {e}")
        import traceback
        traceback.print_exc()
    
    input("\n\nPressiona Enter para fechar...")

if __name__ == "__main__":
    main()
