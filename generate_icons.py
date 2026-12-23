#!/usr/bin/env python3
"""
Genera iconos PWA a partir del favicon.svg
Requiere: pip install cairosvg pillow
"""

import os
import subprocess
import sys
from pathlib import Path

# Tamaños necesarios para PWA
ICON_SIZES = [72, 96, 128, 144, 152, 192, 384, 512]

def check_dependencies():
    """Verifica si las dependencias están instaladas"""
    try:
        import cairosvg
        from PIL import Image
        return True
    except ImportError:
        return False

def install_dependencies():
    """Instala las dependencias necesarias"""
    print("📦 Instalando dependencias...")
    subprocess.run([sys.executable, "-m", "pip", "install", "cairosvg", "pillow"], check=True)

def generate_icons():
    """Genera los iconos PNG a partir del SVG"""
    svg_path = Path("assets/images/favicon.svg")
    output_dir = Path("assets/images")
    
    if not svg_path.exists():
        print(f"[X] No se encuentra {svg_path}")
        return False
    
    try:
        import cairosvg
        from PIL import Image
        import io
        
        print(f"[+] Generando iconos desde {svg_path}...")
        
        for size in ICON_SIZES:
            # Convertir SVG a PNG en memoria
            png_data = cairosvg.svg2png(
                url=str(svg_path),
                output_width=size,
                output_height=size,
                background_color='white'
            )
            
            # Guardar con Pillow para mejor calidad
            img = Image.open(io.BytesIO(png_data))
            
            # Crear versión maskable (con padding seguro)
            maskable_img = Image.new('RGBA', (size, size), (255, 255, 255, 0))
            # El área segura es el 80% central (40% padding cada lado)
            safe_size = int(size * 0.8)
            offset = (size - safe_size) // 2
            img_resized = img.resize((safe_size, safe_size), Image.Resampling.LANCZOS)
            maskable_img.paste(img_resized, (offset, offset), img_resized if img_resized.mode == 'RGBA' else None)
            
            # Guardar icono normal
            icon_path = output_dir / f"icon-{size}.png"
            img.save(icon_path, 'PNG', optimize=True)
            print(f"  [OK] icon-{size}.png")
            
            # Guardar versión maskable (solo para 192 y 512 que son los críticos)
            if size in [192, 512]:
                maskable_path = output_dir / f"icon-{size}-maskable.png"
                maskable_img.save(maskable_path, 'PNG', optimize=True)
                print(f"  [OK] icon-{size}-maskable.png (maskable)")
        
        # Crear apple-touch-icon (180x180)
        png_data = cairosvg.svg2png(url=str(svg_path), output_width=180, output_height=180, background_color='white')
        img = Image.open(io.BytesIO(png_data))
        img.save(output_dir / "apple-touch-icon.png", 'PNG', optimize=True)
        print(f"  [OK] apple-touch-icon.png")
        
        # Crear og-image para redes sociales (1200x630)
        png_data = cairosvg.svg2png(url=str(svg_path), output_width=1200, output_height=630, background_color='white')
        img = Image.open(io.BytesIO(png_data))
        # Agregar fondo navideño
        from PIL import ImageDraw, ImageFont
        bg = Image.new('RGB', (1200, 630), '#1B5E20')
        # Centrar el icono
        icon_size = 200
        icon_img = img.resize((icon_size, icon_size), Image.Resampling.LANCZOS)
        bg.paste(icon_img, ((1200 - icon_size) // 2, (630 - icon_size) // 2), icon_img if icon_img.mode == 'RGBA' else None)
        
        # Agregar texto
        draw = ImageDraw.Draw(bg)
        try:
            font_title = ImageFont.truetype("arial.ttf", 48)
            font_sub = ImageFont.truetype("arial.ttf", 28)
        except:
            font_title = ImageFont.load_default()
            font_sub = ImageFont.load_default()
        
        draw.text((600, 400), "Novena de Aguinaldos", fill='white', font=font_title, anchor='mm')
        draw.text((600, 460), "Invitación Familiar", fill='#FFD700', font=font_sub, anchor='mm')
        
        bg.save(output_dir / "og-image.png", 'PNG', optimize=True)
        print(f"  [OK] og-image.png (para redes sociales)")
        
        print("\n[OK] Iconos generados exitosamente!")
        return True
        
    except Exception as e:
        print(f"❌ Error generando iconos: {e}")
        return False

def main():
    print("[+] Generador de Iconos PWA - Novena de Aguinaldos")
    print("=" * 50)
    
    if not check_dependencies():
        print("[!] Dependencias faltantes. Instalando...")
        try:
            install_dependencies()
        except Exception as e:
            print(f"[X] Error instalando dependencias: {e}")
            print("\n[!] Instala manualmente:")
            print("   pip install cairosvg pillow")
            return
    
    if generate_icons():
        print("\n[OK] Iconos generados exitosamente!")
        print("\n[+] Iconos listos en assets/images/")
        print("   - icon-72.png a icon-512.png")
        print("   - icon-192-maskable.png, icon-512-maskable.png")
        print("   - apple-touch-icon.png")
        print("   - og-image.png")

if __name__ == "__main__":
    main()