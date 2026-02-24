"""Generate app icon for JLPT Word Learning App."""

from PIL import Image, ImageDraw, ImageFont
import os
import sys

def generate_app_icon(output_path: str, size: int = 1024):
    """Generate main app icon: indigo background with 日本語 themed design."""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Background: rounded rectangle with indigo gradient
    bg_color = (26, 35, 126)  # #1A237E (indigo 900)
    draw.rounded_rectangle(
        [(0, 0), (size - 1, size - 1)],
        radius=size // 5,
        fill=bg_color,
    )

    # Inner decorative circle (subtle lighter indigo)
    circle_color = (40, 53, 147)  # slightly lighter indigo
    center = size // 2
    circle_r = int(size * 0.35)
    draw.ellipse(
        [center - circle_r, center - circle_r, center + circle_r, center + circle_r],
        fill=circle_color,
    )

    # Draw 日 kanji in the center (large)
    kanji = '日'
    # Try to use a Japanese-capable font
    font_size = int(size * 0.45)
    font = None
    font_paths = [
        # Windows Japanese fonts
        'C:/Windows/Fonts/msgothic.ttc',
        'C:/Windows/Fonts/meiryo.ttc',
        'C:/Windows/Fonts/YuGothM.ttc',
        'C:/Windows/Fonts/YuGothR.ttc',
        # Fallback
        'C:/Windows/Fonts/arial.ttf',
    ]
    for fp in font_paths:
        if os.path.exists(fp):
            try:
                font = ImageFont.truetype(fp, font_size)
                break
            except Exception:
                continue
    if font is None:
        font = ImageFont.load_default()

    # Center the kanji
    bbox = draw.textbbox((0, 0), kanji, font=font)
    text_w = bbox[2] - bbox[0]
    text_h = bbox[3] - bbox[1]
    text_x = (size - text_w) // 2 - bbox[0]
    text_y = (size - text_h) // 2 - bbox[1] - int(size * 0.02)
    draw.text((text_x, text_y), kanji, fill='white', font=font)

    # Draw "JLPT" text below the kanji
    label = 'JLPT'
    label_size = int(size * 0.1)
    label_font = None
    bold_fonts = [
        'C:/Windows/Fonts/arialbd.ttf',
        'C:/Windows/Fonts/calibrib.ttf',
        'C:/Windows/Fonts/segoeui.ttf',
    ]
    for fp in bold_fonts:
        if os.path.exists(fp):
            try:
                label_font = ImageFont.truetype(fp, label_size)
                break
            except Exception:
                continue
    if label_font is None:
        label_font = ImageFont.load_default()

    lbbox = draw.textbbox((0, 0), label, font=label_font)
    lw = lbbox[2] - lbbox[0]
    lx = (size - lw) // 2 - lbbox[0]
    ly = text_y + text_h + int(size * 0.04)
    draw.text((lx, ly), label, fill=(187, 222, 251), font=label_font)  # light blue

    img.save(output_path, 'PNG')
    print(f'Generated: {output_path} ({size}x{size})')


def generate_foreground_icon(output_path: str, size: int = 1024):
    """Generate adaptive icon foreground (transparent background, icon content only)."""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Adaptive icons need padding (~25% on each side for safe zone)
    # Content should be centered in inner 66% area
    safe_inset = int(size * 0.17)
    content_size = size - 2 * safe_inset

    center = size // 2

    # Draw 日 kanji
    kanji = '日'
    font_size = int(content_size * 0.5)
    font = None
    font_paths = [
        'C:/Windows/Fonts/msgothic.ttc',
        'C:/Windows/Fonts/meiryo.ttc',
        'C:/Windows/Fonts/YuGothM.ttc',
        'C:/Windows/Fonts/YuGothR.ttc',
    ]
    for fp in font_paths:
        if os.path.exists(fp):
            try:
                font = ImageFont.truetype(fp, font_size)
                break
            except Exception:
                continue
    if font is None:
        font = ImageFont.load_default()

    bbox = draw.textbbox((0, 0), kanji, font=font)
    text_w = bbox[2] - bbox[0]
    text_h = bbox[3] - bbox[1]
    text_x = (size - text_w) // 2 - bbox[0]
    text_y = (size - text_h) // 2 - bbox[1] - int(content_size * 0.04)
    draw.text((text_x, text_y), kanji, fill='white', font=font)

    # Draw "JLPT" label
    label = 'JLPT'
    label_size = int(content_size * 0.12)
    label_font = None
    for fp in ['C:/Windows/Fonts/arialbd.ttf', 'C:/Windows/Fonts/calibrib.ttf']:
        if os.path.exists(fp):
            try:
                label_font = ImageFont.truetype(fp, label_size)
                break
            except Exception:
                continue
    if label_font is None:
        label_font = ImageFont.load_default()

    lbbox = draw.textbbox((0, 0), label, font=label_font)
    lw = lbbox[2] - lbbox[0]
    lx = (size - lw) // 2 - lbbox[0]
    ly = text_y + text_h + int(content_size * 0.05)
    draw.text((lx, ly), label, fill=(187, 222, 251), font=label_font)

    img.save(output_path, 'PNG')
    print(f'Generated: {output_path} ({size}x{size})')


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')

    base_dir = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icon')
    os.makedirs(base_dir, exist_ok=True)

    icon_path = os.path.join(base_dir, 'app_icon.png')
    fg_path = os.path.join(base_dir, 'app_icon_foreground.png')

    generate_app_icon(icon_path, size=1024)
    generate_foreground_icon(fg_path, size=1024)

    print('\nDone! To apply icons, run:')
    print('  flutter pub run flutter_launcher_icons')
    print('  flutter pub run flutter_native_splash:create')
