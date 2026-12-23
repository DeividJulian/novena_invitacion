#!/usr/bin/env python3
"""
Genera iconos PWA básicos usando solo Pillow (sin Cairo)
Crea iconos de colores navideños con el diseño de la app
"""

from PIL import Image, ImageDraw, ImageFont
from pathlib import Path

# Tamaños necesarios para PWA
ICON_SIZES = [72, 96, 128, 144, 152, 192, 384, 512]

# Colores navideños
VERDE_OSCURO = "#1B5E20"
VERDE_MEDIO = "#2E7D32"
ROJO_NAVIDAD = "#C62828"
DORADO = "#FFD700"
BLANCO = "#FFFFFF"
ROJO_CLARO = "#EF5350"

def create_christmas_icon(size):
    """Crea un icono navideño simple pero bonito"""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Fondo circular con gradiente simulado
    margin = max(2, size // 20)
    circle_bbox = [margin, margin, size - margin, size - margin]
    
    # Sombra suave
    shadow_offset = max(1, size // 50)
    draw.ellipse(
        [margin + shadow_offset, margin + shadow_offset, size - margin + shadow_offset, size - margin + shadow_offset],
        fill=(0, 0, 0, 50)
    )
    
    # Círculo principal - verde navideño
    draw.ellipse(circle_bbox, fill=VERDE_OSCURO)
    
    # Borde dorado
    border_width = max(1, size // 60)
    draw.ellipse(circle_bbox, outline=DORADO, width=border_width)
    
    # Árbol de navidad simple en el centro
    tree_size = size * 0.55
    tree_x = size // 2
    tree_y = size // 2 + size * 0.05
    
    # Copa del árbol (3 triángulos)
    for i in range(3):
        layer_size = tree_size * (0.8 - i * 0.15)
        layer_y = tree_y - i * (layer_size * 0.4)
        
        points = [
            (tree_x, layer_y - layer_size // 2),  # Punta
            (tree_x - layer_size // 2, layer_y + layer_size // 3),  # Izq
            (tree_x + layer_size // 2, layer_y + layer_size // 3),  # Der
        ]
        draw.polygon(points, fill=VERDE_MEDIO, outline=VERDE_OSCURO, width=max(1, size // 100))
    
    # Tronco
    trunk_width = max(2, size // 30)
    trunk_height = max(4, size // 20)
    trunk_x = tree_x - trunk_width // 2
    trunk_y = tree_y + tree_size * 0.35
    draw.rectangle(
        [trunk_x, trunk_y, trunk_x + trunk_width, trunk_y + trunk_height],
        fill="#8D6E63"
    )
    
    # Estrella arriba
    star_size = max(4, size // 25)
    star_y = tree_y - tree_size * 0.5
    draw_star(draw, tree_x, star_y, star_size, DORADO)
    
    # Bolas decorativas
    for dx, dy, color in [
        (-size*0.12, -size*0.1, ROJO_NAVIDAD),
        (size*0.15, -size*0.05, DORADO),
        (-size*0.08, size*0.08, "#2196F3"),
        (size*0.1, size*0.12, "#4CAF50"),
    ]:
        ball_r = max(2, size // 40)
        draw.ellipse(
            [tree_x + dx - ball_r, tree_y + dy - ball_r, tree_x + dx + ball_r, tree_y + dy + ball_r],
            fill=color
        )
    
    # Copos de nieve sutiles
    for sx, sy in [
        (size * 0.15, size * 0.15),
        (size * 0.85, size * 0.2),
        (size * 0.2, size * 0.8),
        (size * 0.8, size * 0.85),
    ]:
        draw_snowflake(draw, sx, sy, max(2, size // 50), (255, 255, 255, 100))
    
    return img

def draw_star(draw, cx, cy, size, color):
    """Dibuja una estrella de 5 puntas"""
    import math
    points = []
    for i in range(10):
        angle = i * math.pi / 5 - math.pi / 2
        r = size if i % 2 == 0 else size * 0.4
        x = cx + r * math.cos(angle)
        y = cy + r * math.sin(angle)
        points.append((x, y))
    draw.polygon(points, fill=color)

def draw_snowflake(draw, cx, cy, size, color):
    """Dibuja un copo de nieve simple"""
    import math
    for i in range(8):
        angle = i * math.pi / 4
        x1 = cx + math.cos(angle) * size * 0.4
        y1 = cy + math.sin(angle) * size * 0.4
        x2 = cx + math.cos(angle) * size
        y2 = cy + math.sin(angle) * size
        draw.line([(x1, y1), (x2, y2)], fill=color, width=max(1, size // 10))

def create_maskable_icon(base_img, size):
    """Crea versión maskable con padding seguro (80% área central)"""
    safe_size = int(size * 0.8)
    offset = (size - safe_size) // 2
    
    # Crear base transparente
    maskable = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    
    # Redimensionar icono base al área segura
    base_resized = base_img.resize((safe_size, safe_size), Image.Resampling.LANCZOS)
    
    # Pegar en el centro
    maskable.paste(base_resized, (offset, offset), base_resized)
    
    return maskable

def create_apple_touch_icon(size=180):
    """Crea apple-touch-icon específico"""
    return create_christmas_icon(size)

def create_og_image():
    """Crea imagen Open Graph 1200x630"""
    width, height = 1200, 630
    img = Image.new('RGB', (width, height), VERDE_OSCURO)
    draw = ImageDraw.Draw(img)
    
    # Gradiente de fondo simulado
    for y in range(height):
        ratio = y / height
        r = int(27 * (1 - ratio) + 46 * ratio)
        g = int(94 * (1 - ratio) + 125 * ratio)
        b = int(32 * (1 - ratio) + 60 * ratio)
        draw.line([(0, y), (width, y)], fill=(r, g, b))
    
    # Copos de nieve decorativos
    import random
    random.seed(42)
    for _ in range(30):
        x = random.randint(0, width)
        y = random.randint(0, height)
        s = random.randint(3, 12)
        draw_snowflake(draw, x, y, s, (255, 255, 255, 60))
    
    # Icono central grande
    center_icon = create_christmas_icon(280)
    icon_x = (width - 280) // 2
    icon_y = (height - 280) // 2 - 40
    img.paste(center_icon, (icon_x, icon_y), center_icon)
    
    # Textos
    try:
        font_title = ImageFont.truetype("arial.ttf", 56)
        font_sub = ImageFont.truetype("arial.ttf", 32)
    except:
        font_title = ImageFont.load_default()
        font_sub = ImageFont.load_default()
    
    # Título
    title = "Novena de Aguinaldos"
    title_bbox = draw.textbbox((0, 0), title, font=font_title)
    title_w = title_bbox[2] - title_bbox[0]
    draw.text(((width - title_w) // 2, icon_y + 280 + 30), title, fill=BLANCO, font=font_title)
    
    # Subtítulo
    sub = "Invitación Familiar"
    sub_bbox = draw.textbbox((0, 0), sub, font=font_sub)
    sub_w = sub_bbox[2] - sub_bbox[0]
    draw.text(((width - sub_w) // 2, icon_y + 280 + 30 + 70), sub, fill=DORADO, font=font_sub)
    
    # Detalle inferior
    detail = "23 Diciembre • 7:30 PM • Casa de Abuelita Marina"
    try:
        font_detail = ImageFont.truetype("arial.ttf", 24)
    except:
        font_detail = ImageFont.load_default()
    det_bbox = draw.textbbox((0, 0), detail, font=font_detail)
    det_w = det_bbox[2] - det_bbox[0]
    draw.text(((width - det_w) // 2, height - 80), detail, fill=(255, 255, 255, 180), font=font_detail)
    
    return img

def main():
    print("[+] Generador de Iconos PWA - Novena de Aguinaldos (Solo Pillow)")
    print("=" * 60)
    
    output_dir = Path("assets/images")
    output_dir.mkdir(parents=True, exist_ok=True)
    
    # Generar iconos principales
    print("\n[+] Generando iconos principales...")
    for size in ICON_SIZES:
        icon = create_christmas_icon(size)
        icon.save(output_dir / f"icon-{size}.png", "PNG", optimize=True)
        print(f"  [OK] icon-{size}.png")
    
    # Generar versiones maskable (192 y 512)
    print("\n[+] Generando versiones maskable...")
    for size in [192, 512]:
        base = create_christmas_icon(size)
        maskable = create_maskable_icon(base, size)
        maskable.save(output_dir / f"icon-{size}-maskable.png", "PNG", optimize=True)
        print(f"  [OK] icon-{size}-maskable.png")
    
    # Apple touch icon
    print("\n[+] Generando apple-touch-icon...")
    apple_icon = create_apple_touch_icon(180)
    apple_icon.save(output_dir / "apple-touch-icon.png", "PNG", optimize=True)
    print(f"  [OK] apple-touch-icon.png")
    
    # OG Image
    print("\n[+] Generando og-image.png (para redes sociales)...")
    og_img = create_og_image()
    og_img.save(output_dir / "og-image.png", "PNG", optimize=True)
    print(f"  [OK] og-image.png")
    
    print("\n" + "=" * 60)
    print("[OK] ¡Todos los iconos generados exitosamente!")
    print(f"[+] Ubicación: {output_dir.absolute()}")
    print("\nArchivos creados:")
    for f in sorted(output_dir.glob("*.png")):
        print(f"  - {f.name}")

if __name__ == "__main__":
    main()