"""Сохранение двух массивов яркости в PNG без внешних библиотек."""
from datetime import datetime
from struct import pack
from zlib import compress, crc32
from model import MODEL_DIR, WIDTH, HEIGHT


def chunk(tag, data):
    return pack(">I", len(data)) + tag + data + pack(">I", crc32(tag + data))


def export(path):
    pixels = bytes.fromhex(path.read_text(encoding="ascii"))
    width, height = WIDTH - 2, HEIGHT - 2
    if len(pixels) != width * height:
        raise ValueError(f"Неполный кадр в {path}")
    rows = b"".join(b"\0" + pixels[i:i+width] for i in range(0, len(pixels), width))
    header = pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0)
    output_dir = MODEL_DIR.parent / "output_data"
    output_dir.mkdir(exist_ok=True)
    destination = output_dir / f"{path.stem}.png"
    destination.write_bytes(
        b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
        + chunk(b"IDAT", compress(rows)) + chunk(b"IEND", b"")
    )
    modified = datetime.fromtimestamp(destination.stat().st_mtime)
    print(f"PNG saved {modified:%Y-%m-%d %H:%M:%S}  {destination}")


if __name__ == "__main__":
    export(MODEL_DIR / "expected_pixels.hex")
    export(MODEL_DIR.parent / "modelsim" / "rtl_pixels.hex")
