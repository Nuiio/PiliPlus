"""Bake the bundled Touhou artwork into a soft ambient background.

Run with Python and Pillow: python tool/generate_garb_background.py
The app only loads the resulting small texture; it does no live blur.
"""

from pathlib import Path

from PIL import Image, ImageEnhance, ImageFilter


ROOT = Path(__file__).resolve().parents[1] / "assets" / "garb" / "touhou"
SIZE = 512


def artwork(name: str) -> Image.Image:
    with Image.open(ROOT / name) as source:
        # Flatten transparent parts against the header's pale cyan sky.
        image = Image.new("RGBA", source.size, (177, 222, 230, 255))
        image.alpha_composite(source.convert("RGBA"))
        return image.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main() -> None:
    background = artwork("head_bg.png")
    portrait = artwork("head_myself_squared_bg.png")
    navigation = artwork("tail_bg.png")

    # Broad, feathered regions retain the artwork's pink, cyan and lavender
    # without leaving any recognizable silhouettes or seams.
    portrait_mask = Image.new("L", (SIZE, SIZE))
    navigation_mask = Image.new("L", (SIZE, SIZE))
    portrait_mask.putdata([
        round(210 * (1 - x / (SIZE - 1)) * y / (SIZE - 1))
        for y in range(SIZE) for x in range(SIZE)
    ])
    navigation_mask.putdata([
        round(230 * (x / (SIZE - 1)) * y / (SIZE - 1))
        for y in range(SIZE) for x in range(SIZE)
    ])
    background = Image.composite(portrait, background, portrait_mask)
    background = Image.composite(navigation, background, navigation_mask)
    background = ImageEnhance.Color(background).enhance(1.8)
    background = ImageEnhance.Contrast(background).enhance(1.12)
    background = background.filter(ImageFilter.GaussianBlur(60))
    background.save(ROOT / "ambient_bg.webp", lossless=True, method=6)


if __name__ == "__main__":
    main()
