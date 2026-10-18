#!/usr/bin/env python3
"""Render the Sorot glyph set and menu bar mark as vectors.

Every glyph is authored on a 24x24 grid with a 1.8 stroke and written as PDF
through a small writer here, so the repo needs no drawing dependency. Shapes are
built from five primitives: polyline, rect, circle, arc, and dot.
"""
import math
import pathlib

ROOT = (
    pathlib.Path(__file__).resolve().parent.parent
    / "Sorot/Sorot/Resources/Assets.xcassets"
)

TOOL_IDS = [
    "uppercase",
    "lowercase",
    "titlecase",
    "slug",
    "copyplain",
    "trimlines",
    "sortlines",
    "uniquelines",
    "base64",
    "sha256",
    "md5",
    "prettyjson",
    "minifyjson",
    "urlencode",
    "urldecode",
    "jwt",
    "unit",
    "timestamp",
    "tsv",
    "csv",
]


def poly(*points):
    return [tuple(p) for p in points]


def rect(x, y, w, h):
    return poly((x, y), (x + w, y), (x + w, y + h), (x, y + h), (x, y))


def circle(cx, cy, r, steps=28, a0=0.0, a1=360.0, close=True):
    pts = []
    for i in range(steps + 1):
        a = math.radians(a0 + (a1 - a0) * i / steps)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    if close and abs(a1 - a0) >= 359.9:
        pts.append(pts[0])
    return pts


def arc(cx, cy, r, a0, a1, steps=18):
    return circle(cx, cy, r, steps=steps, a0=a0, a1=a1, close=False)


def dot(cx, cy, r=1.1):
    return circle(cx, cy, r, steps=12)


GLYPHS = {
    # case family: the letter carries the meaning, the arrow carries the direction
    "uppercase": [
        poly((9.0, 19.0), (12.0, 5.0), (15.0, 19.0)),
        poly((10.2, 14.6), (13.8, 14.6)),
    ],
    "lowercase": [
        circle(11.0, 14.4, 4.4, 26, 0, 360) + poly((15.4, 10.0), (15.4, 18.4)),
        poly((5.0, 18.6), (17.0, 18.6)),
    ],
    "titlecase": [
        poly((6.4, 13.6), (9.6, 5.6), (12.8, 13.6)),
        poly((7.8, 10.4), (11.4, 10.4)),
        poly((15.2, 5.6), (15.2, 13.6)),
        poly((15.2, 13.6), (18.0, 13.6)),
        poly((5.0, 17.4), (19.0, 17.4)),
    ],
    "slug": [
        poly((3.4, 12.0), (12.4, 12.0)),
        poly((16.0, 12.0), (20.6, 12.0)),
        poly((12.6, 9.4), (13.8, 12.0), (12.6, 14.6)),
        poly((3.4, 6.4), (9.0, 6.4)),
        poly((3.4, 17.6), (9.0, 17.6)),
    ],
    "copyplain": [
        rect(3.2, 6.4, 11.2, 14.2),
        rect(9.6, 3.4, 11.2, 10.0),
        poly((9.6, 13.4), (9.6, 3.4)),
    ],
    "trimlines": [
        poly((4.2, 4.4), (19.8, 4.4)),
        poly((4.2, 19.6), (19.8, 19.6)),
        poly((12.0, 8.0), (12.0, 16.0)),
        poly((8.4, 11.6), (12.0, 8.0), (15.6, 11.6)),
        poly((8.4, 12.4), (12.0, 16.0), (15.6, 12.4)),
    ],
    "sortlines": [
        poly((3.4, 5.6), (19.0, 5.6)),
        poly((3.4, 10.8), (14.6, 10.8)),
        poly((3.4, 16.0), (10.2, 16.0)),
        poly((3.4, 20.4), (21.0, 20.4)),
        poly((17.4, 17.2), (21.0, 20.4), (17.4, 23.2)),
    ],
    "uniquelines": [
        poly((9.6, 4.6), (21.0, 4.6)),
        poly((9.6, 10.2), (21.0, 10.2)),
        poly((9.6, 15.8), (21.0, 15.8)),
        poly((3.0, 4.6), (5.6, 4.6)),
        poly((3.0, 10.2), (5.6, 10.2)),
        poly((3.0, 15.8), (5.6, 15.8)),
        poly((3.0, 4.6), (3.0, 15.8)),
    ],
    "base64": [
        rect(3.4, 7.4, 17.2, 9.2),
        poly((8.0, 7.4), (8.0, 16.6)),
        poly((16.0, 7.4), (16.0, 16.6)),
        poly((3.4, 4.0), (20.6, 4.0)),
        poly((3.4, 20.0), (20.6, 20.0)),
    ],
    "sha256": [
        poly((9.4, 4.4), (7.6, 19.6)),
        poly((16.0, 4.4), (14.2, 19.6)),
        poly((4.2, 9.0), (19.8, 9.0)),
        poly((3.4, 15.0), (19.0, 15.0)),
    ],
    "md5": [
        circle(12.0, 12.0, 8.4, 30, 0, 360),
        poly((10.2, 4.6), (8.6, 19.4)),
        poly((15.4, 4.6), (13.8, 19.4)),
        poly((6.2, 9.4), (17.8, 9.4)),
    ],
    "prettyjson": [
        poly((7.0, 3.6), (4.6, 3.6), (4.6, 20.4), (7.0, 20.4)),
        poly((17.0, 3.6), (19.4, 3.6), (19.4, 20.4), (17.0, 20.4)),
        poly((8.6, 8.8), (15.4, 8.8)),
        poly((8.6, 15.2), (15.4, 15.2)),
    ],
    "minifyjson": [
        poly((6.6, 3.6), (4.4, 3.6), (4.4, 20.4), (6.6, 20.4)),
        poly((17.4, 3.6), (19.6, 3.6), (19.6, 20.4), (17.4, 20.4)),
        rect(8.2, 9.0, 7.6, 6.0),
    ],
    "urlencode": [
        poly((5.0, 6.4), (5.0, 17.6)),
        poly((5.0, 6.4), (9.0, 6.4)),
        poly((5.0, 17.6), (9.0, 17.6)),
        poly((11.0, 7.4), (16.4, 12.0), (11.0, 16.6)),
        poly((16.0, 7.4), (21.4, 12.0), (16.0, 16.6)),
    ],
    "urldecode": [
        poly((19.0, 6.4), (19.0, 17.6)),
        poly((19.0, 6.4), (15.0, 6.4)),
        poly((19.0, 17.6), (15.0, 17.6)),
        poly((13.0, 7.4), (7.6, 12.0), (13.0, 16.6)),
        poly((8.0, 7.4), (2.6, 12.0), (8.0, 16.6)),
    ],
    "jwt": [
        circle(8.0, 12.0, 3.4, 22, 0, 360),
        poly((11.4, 12.0), (21.0, 12.0)),
        poly((17.6, 12.0), (17.6, 16.2)),
        poly((20.2, 12.0), (20.2, 15.0)),
    ],
    "unit": [
        rect(2.8, 8.0, 18.4, 8.0),
        poly((8.0, 8.0), (8.0, 12.4)),
        poly((13.0, 8.0), (13.0, 12.4)),
        poly((18.0, 8.0), (18.0, 12.4)),
        poly((2.8, 19.4), (21.2, 19.4)),
    ],
    "timestamp": [
        circle(12.0, 12.0, 8.2, 30, 0, 360),
        poly((12.0, 6.8), (12.0, 12.2), (16.2, 14.4)),
    ],
    "tsv": [
        rect(3.0, 6.0, 12.4, 12.0),
        poly((3.0, 12.0), (15.4, 12.0)),
        poly((9.2, 6.0), (9.2, 18.0)),
        poly((18.0, 8.4), (21.4, 8.4)),
        poly((18.0, 15.6), (21.4, 15.6)),
    ],
    "csv": [
        rect(2.8, 6.0, 12.4, 12.0),
        poly((2.8, 12.0), (15.2, 12.0)),
        poly((9.0, 6.0), (9.0, 18.0)),
        poly((18.6, 10.4), (18.6, 13.4)),
        poly((18.6, 13.4), (17.2, 16.8)),
        poly((21.4, 10.4), (21.4, 13.4)),
        poly((21.4, 13.4), (20.0, 16.8)),
    ],
}

MENUBAR = [
    poly((12.0, 3.0), (12.0, 8.3)),
    poly((9.9, 5.1), (12.0, 3.0), (14.1, 5.1)),
    poly((5.4, 11.0), (18.6, 11.0)),
    poly((5.4, 13.4), (18.6, 13.4)),
    poly((8.6, 16.6), (15.4, 16.6)),
    poly((10.4, 19.6), (13.6, 19.6)),
]


def pdf_path(paths, size=24.0, stroke=1.8):
    ops = []
    for path in paths:
        (x0, y0) = path[0]
        ops.append(f"{x0:.2f} {size - y0:.2f} m")
        for (x, y) in path[1:]:
            ops.append(f"{x:.2f} {size - y:.2f} l")
    content = (
        f"0 G 0 g {stroke:.2f} w 1 J 1 j\n" + "\n".join(ops) + "\nS\n"
    ).encode("latin-1")

    objs = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {size} {size}] "
        f"/Contents 4 0 R /Resources << >> >>".encode(),
        b"<< /Length " + str(len(content)).encode() + b" >>\nstream\n" + content + b"endstream",
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for i, body in enumerate(objs, start=1):
        offsets.append(len(out))
        out += f"{i} 0 obj\n".encode() + body + b"\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objs) + 1}\n".encode() + b"0000000000 65535 f \n"
    for off in offsets:
        out += f"{off:010d} 00000 n \n".encode()
    out += f"trailer\n<< /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
    return bytes(out)


def imageset(name: str, paths, template: bool = False, folder: str = None):
    d = ROOT / (folder or f"{name}.imageset")
    d.mkdir(parents=True, exist_ok=True)
    for old in d.glob("*"):
        if old.suffix in {".png", ".pdf"}:
            old.unlink()
    (d / f"{name}.pdf").write_bytes(pdf_path(paths))
    rendering = "template" if template else "original"
    (d / "Contents.json").write_text(f"""{{
  "images" : [ {{ "filename" : "{name}.pdf", "idiom" : "universal" }} ],
  "info" : {{ "author" : "xcode", "version" : 1 }},
  "properties" : {{ "preserves-vector-representation" : true,
                    "template-rendering-intent" : "{rendering}" }}
}}
""")


def main():
    for name in TOOL_IDS:
        paths = GLYPHS[name]
        imageset(f"tool.{name}", paths)
    imageset("MenuBarIcon", MENUBAR, template=True)

    allowed = {f"tool.{tool_id}" for tool_id in TOOL_IDS} | {"MenuBarIcon"}
    for d in ROOT.glob("*.imageset"):
        if d.name.removesuffix(".imageset") not in allowed:
            import shutil
            shutil.rmtree(d)

    for tool_id in TOOL_IDS:
        d = ROOT / f"tool.{tool_id}.imageset"
        pdf = d / f"tool.{tool_id}.pdf"
        assert pdf.is_file(), pdf
        assert pdf.read_bytes().startswith(b"%PDF"), pdf
        assert pdf.name in (d / "Contents.json").read_text()

    menubar = ROOT / "MenuBarIcon.imageset"
    assert (menubar / "MenuBarIcon.pdf").is_file()
    print(f"{len(TOOL_IDS)} tool glyphs, 1 menu bar mark")


if __name__ == "__main__":
    main()
