"""Генерация иконок VOID из исходного изображения «чёрная дыра».

Использование:
    python tools/make_icons.py [path/to/source.jpg]
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw

DEFAULT_SOURCE = r"C:\Users\user\Desktop\fe616a252adb5227b3a6f5934f209e64.jpg"
RES = Path(__file__).resolve().parents[1] / "android" / "app" / "src" / "main" / "res"
DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}


def save(img: Image.Image, folder: str, name: str) -> None:
    target = RES / f"mipmap-{folder}"
    target.mkdir(parents=True, exist_ok=True)
    img.save(target / name)


def main() -> None:
    source = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(DEFAULT_SOURCE)
    image = Image.open(source).convert("RGBA")

    # Приближаем кольцо: вырезаем центральную область исходного кадра.
    w, h = image.size
    side = min(w, h)
    crop = image.crop(
        ((w - side) // 2, (h - side) // 2, (w + side) // 2, (h + side) // 2)
    )

    for folder, scale in DENSITIES.items():
        size = max(1, round(48 * scale))
        legacy = crop.resize((size, size), Image.LANCZOS)
        save(legacy, folder, "ic_launcher.png")

        # Круглая legacy-иконка.
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
        round_icon = Image.new("RGBA", (size, size), (0, 0, 0, 255))
        round_icon.paste(legacy, (0, 0), mask)
        save(round_icon, folder, "ic_launcher_round.png")

        # Adaptive foreground: 108dp, кольцо укладывается в безопасную зону 66dp.
        adaptive = max(1, round(108 * scale))
        inner = round(adaptive * 0.72)
        foreground = Image.new("RGBA", (adaptive, adaptive), (0, 0, 0, 255))
        ring = crop.resize((inner, inner), Image.LANCZOS)
        foreground.alpha_composite(ring, ((adaptive - inner) // 2, (adaptive - inner) // 2))
        save(foreground, folder, "ic_launcher_foreground.png")

    print(f"Icons generated from {source} -> {RES}")


if __name__ == "__main__":
    main()
