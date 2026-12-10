from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

SIZE = 1024
SCRIPT_DIR = Path(__file__).resolve().parent
OUT_DIR = SCRIPT_DIR.parent / "Motivador" / "Assets.xcassets" / "AppIcon.appiconset"
OUT_DIR.mkdir(parents=True, exist_ok=True)

background = Image.new("RGB", (1, SIZE))
for y in range(SIZE):
    t = y / (SIZE - 1)
    value = int(16 + (28 - 16) * t)
    background.putpixel((0, y), (value, value, value))
background = background.resize((SIZE, SIZE)).convert("RGBA")

glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
glow_draw = ImageDraw.Draw(glow)
glow_draw.ellipse((170, 170, 854, 854), fill=(187, 134, 252, 70))
glow = glow.filter(ImageFilter.GaussianBlur(120))
background = Image.alpha_composite(background, glow)

disk = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
disk_draw = ImageDraw.Draw(disk)
disk_draw.ellipse((212, 212, 812, 812), fill=(124, 77, 255, 255))
highlight = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
highlight_draw = ImageDraw.Draw(highlight)
highlight_draw.ellipse((262, 242, 662, 642), fill=(215, 181, 255, 110))
highlight = highlight.filter(ImageFilter.GaussianBlur(90))
disk = Image.alpha_composite(disk, highlight)
background = Image.alpha_composite(background, disk)

ring = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
ring_draw = ImageDraw.Draw(ring)
ring_draw.ellipse((212, 212, 812, 812), outline=(255, 255, 255, 28), width=4)
background = Image.alpha_composite(background, ring)

font_path = Path(r"C:\Windows\Fonts\georgiab.ttf")
if not font_path.exists():
    font_path = Path(r"C:\Windows\Fonts\arialbd.ttf")

font = ImageFont.truetype(str(font_path), 620)
glyph = "\u201C"
bbox = font.getbbox(glyph)
text_width = bbox[2] - bbox[0]
text_height = bbox[3] - bbox[1]
position = ((SIZE - text_width) // 2 - bbox[0], (SIZE - text_height) // 2 - bbox[1] + 12)

shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
shadow_draw = ImageDraw.Draw(shadow)
shadow_draw.text(position, glyph, font=font, fill=(0, 0, 0, 110))
shadow = shadow.filter(ImageFilter.GaussianBlur(18))
background = Image.alpha_composite(background, shadow)

draw = ImageDraw.Draw(background)
draw.text(position, glyph, font=font, fill=(255, 255, 255, 255))

final_image = background.convert("RGB")

sizes = {
    "AppIcon-20@2x.png": 40,
    "AppIcon-20@3x.png": 60,
    "AppIcon-29@2x.png": 58,
    "AppIcon-29@3x.png": 87,
    "AppIcon-40@2x.png": 80,
    "AppIcon-40@3x.png": 120,
    "AppIcon-60@2x.png": 120,
    "AppIcon-60@3x.png": 180,
    "AppIcon-1024.png": 1024,
}

for filename, size in sizes.items():
    if size == SIZE:
        image = final_image
    else:
        image = final_image.resize((size, size), Image.Resampling.LANCZOS)
    image.save(OUT_DIR / filename, "PNG")

print(f"Icons generated in {OUT_DIR}")
