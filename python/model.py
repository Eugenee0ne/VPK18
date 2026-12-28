"""Эталонная свёртка Sharpen 3x3 без дополнения границ."""
from pathlib import Path

MODEL_DIR = Path(__file__).resolve().parent
WIDTH = HEIGHT = 256


def read_bytes(name, count):
    path = MODEL_DIR.parent / "input_data" / name
    lines = path.read_text(encoding="utf-8-sig").splitlines()
    values = [int(token, 16) for line in lines for token in line.split("//")[0].split()]
    if len(values) != count or any(not 0 <= v <= 255 for v in values):
        raise ValueError(f"{name}: ожидается {count} байт")
    return values


def main():
    pixels = read_bytes("pixels.hex", WIDTH * HEIGHT)
    weights = read_bytes("sharpen.hex", 9)
    kernel = [v if v < 128 else v - 256 for v in weights]
    if sum(kernel) != 1:
        raise ValueError("Компенсация смещения в RTL требует суммы весов 1")

    rows = []
    for y in range(HEIGHT - 2):
        row = []
        for x in range(WIDTH - 2):
            total = sum(
                pixels[(y + r) * WIDTH + x + c] * kernel[3 * r + c]
                for r in range(3) for c in range(3)
            )
            row.append(f"{max(0, min(255, total)):02X}")
        rows.append(" ".join(row))

    output = MODEL_DIR / "expected_pixels.hex"
    output.write_text("\n".join(rows) + "\n", encoding="ascii")


if __name__ == "__main__":
    main()
