from PIL import Image
import sys

# Caminho da imagem original
input_path = r"C:\Users\Administrator\Downloads\injectD.png"
output_path = r"c:\Users\Administrator\Downloads\Zeroms IOS\azzzzzzzzzzzzzzzz\project_updated\ThreeOneOSFive\Assets.xcassets\AppIcon.appiconset\AppIcon-1024.png"

try:
    # Abrir a imagem
    img = Image.open(input_path)
    print(f"Imagem original: {img.size}")
    
    # Converter para RGBA se necessário
    if img.mode != 'RGBA':
        img = img.convert('RGBA')
    
    # Redimensionar para 1024x1024 (tamanho do ícone do iOS)
    img_resized = img.resize((1024, 1024), Image.Resampling.LANCZOS)
    
    # Salvar como PNG
    img_resized.save(output_path, 'PNG')
    print(f"✅ Ícone salvo em: {output_path}")
    print(f"Novo tamanho: {img_resized.size}")
    
except Exception as e:
    print(f"❌ Erro: {e}")
    sys.exit(1)
