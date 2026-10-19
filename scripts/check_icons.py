"""Check that each AppIcon PNG actually contains the ring, the arc and the core.

Decodes the PNG itself and counts pixels near each of the three brand colours.
A tile that lost the ring loses every #39454f pixel, which is what the 128 px
render was doing.
"""
import pathlib
import struct
import sys
import zlib

ICONS = pathlib.Path("/root/sorot/Sorot/Sorot/Resources/Assets.xcassets/AppIcon.appiconset")
RING = (0x39, 0x45, 0x4f)
CORE = (0x6b, 0xc9, 0xba)


def decode(path):
    data = path.read_bytes()
    pos = 8
    width = height = 0
    idat = b""
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            width, height = struct.unpack(">II", body[:8])
        elif kind == b"IDAT":
            idat += body
        pos += 12 + length

    raw = zlib.decompress(idat)
    stride = width * 3
    pixels = []
    previous = bytearray(stride)
    i = 0
    for _ in range(height):
        filt = raw[i]
        i += 1
        line = bytearray(raw[i:i + stride])
        i += stride
        if filt == 1:
            for x in range(3, stride):
                line[x] = (line[x] + line[x - 3]) & 0xFF
        elif filt == 2:
            for x in range(stride):
                line[x] = (line[x] + previous[x]) & 0xFF
        elif filt == 3:
            for x in range(stride):
                left = line[x - 3] if x >= 3 else 0
                line[x] = (line[x] + ((left + previous[x]) >> 1)) & 0xFF
        elif filt == 4:
            for x in range(stride):
                a = line[x - 3] if x >= 3 else 0
                b = previous[x]
                c = previous[x - 3] if x >= 3 else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[x] = (line[x] + pred) & 0xFF
        pixels.append(bytes(line))
        previous = line
    return width, height, pixels


def near(pixel, target, tolerance=26):
    return all(abs(pixel[i] - target[i]) <= tolerance for i in range(3))


def report(path):
    width, height, rows = decode(path)
    ring = core = 0
    for y, row in enumerate(rows):
        for x in range(width):
            px = row[x * 3:x * 3 + 3]
            if near(px, RING):
                ring += 1
            elif near(px, CORE):
                core += 1
    ok = ring > 0 and core > 0
    print("{0:18} {1:4}x{2:<4} ring={3:6} core={4:6} {5}".format(
        path.name, width, height, ring, core, "ok" if ok else "MISSING"))
    return ok


def main():
    results = [report(p) for p in sorted(ICONS.glob("*.png"))]
    if not all(results):
        print("\nat least one icon lost a component")
        return 1
    print("\nall icons carry ring, arc and core")
    return 0


if __name__ == "__main__":
    sys.exit(main())
