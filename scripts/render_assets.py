#!/usr/bin/env python3
"""Regenerate Sorot icon and social preview. Sizes are exact, not upscaled."""
import os
import pathlib
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
CHROME = os.environ.get(
    "CHROME",
    "/root/.hermes/tools/chromium-1208/chrome-linux64/chrome",
)
SIZES = [16, 32, 64, 128, 256, 512, 1024]


def shot(html: str, w: int, h: int, out: pathlib.Path, scale: int = 1):
    with tempfile.TemporaryDirectory() as td:
        p = pathlib.Path(td) / "a.html"
        p.write_text(html)
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
             "--hide-scrollbars", f"--force-device-scale-factor={scale}",
             f"--window-size={w},{h}", f"--screenshot={out}", f"file://{p}"],
            capture_output=True, check=True)
    return out


def mark(size: int) -> str:
    """The lit globe: one dim track, one bright arc centred at the top, one core."""
    return f"""<svg width="{size}" height="{size}" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="g" x1="0.1" y1="1" x2="0.9" y2="0">
      <stop offset="0" stop-color="#4fae9d"/><stop offset="0.5" stop-color="#a9f1e1"/><stop offset="1" stop-color="#4fae9d"/>
    </linearGradient>
  </defs>
  <circle cx="256" cy="256" r="132" fill="none" stroke="#39454f" stroke-width="30"/>
  <path d="M 162.6 162.6 A 132 132 0 0 1 349.4 162.6" fill="none" stroke="url(#g)"
        stroke-width="30" stroke-linecap="round"/>
  <circle cx="256" cy="256" r="58" fill="#6bc9ba"/>
</svg>"""


def icon_html(size: int) -> str:
    return f"""<html><body style="margin:0;width:{size}px;height:{size}px">
<div style="width:{size}px;height:{size}px;background:#12151a;border-radius:{size * 0.2237}px;
display:flex;align-items:center;justify-content:center">{mark(size)}</div>
</body></html>"""


def preview_html() -> str:
    return f"""<html><body style="margin:0;width:1280px;height:640px;background:#12151a;
font-family:-apple-system,'Inter',system-ui,sans-serif;color:#e6e9ee;overflow:hidden">
<div style="display:flex;align-items:center;gap:64px;padding:0 96px;height:100%">
  <div style="width:256px;height:256px;background:#1a2027;border-radius:57px;flex:none;
      display:flex;align-items:center;justify-content:center;border:1px solid #2a2f37">{mark(176)}</div>
  <div>
    <div style="font-size:88px;font-weight:600;letter-spacing:-.03em;line-height:1">Sorot</div>
    <div style="font-size:24px;color:#8b939f;margin-top:22px;line-height:1.45;max-width:620px">
      Roda alat di kursor. Tahan Option, pilih, lepas.<br>Semua jalan offline.</div>
    <div style="margin-top:34px;font-size:14px;color:#78888e;letter-spacing:.14em">
      macOS 14+ · TANPA AKUN · TANPA JARINGAN</div>
  </div>
</div></body></html>"""


def write_logo_svg(path: pathlib.Path):
    path.write_text(
        """<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="g" x1="0.1" y1="1" x2="0.9" y2="0">
      <stop offset="0" stop-color="#4fae9d"/><stop offset="0.5" stop-color="#a9f1e1"/><stop offset="1" stop-color="#4fae9d"/>
    </linearGradient>
  </defs>
  <rect width="512" height="512" fill="#12151a"/>
  <circle cx="256" cy="256" r="132" fill="none" stroke="#39454f" stroke-width="30"/>
  <path d="M 162.6 162.6 A 132 132 0 0 1 349.4 162.6" fill="none" stroke="url(#g)"
        stroke-width="30" stroke-linecap="round"/>
  <circle cx="256" cy="256" r="58" fill="#6bc9ba"/>
</svg>
"""
    )


def verify_imagesets(assets: pathlib.Path):
    for imageset in assets.glob("*.imageset"):
        contents = imageset / "Contents.json"
        assert contents.is_file(), contents
        text = contents.read_text()
        for pdf in imageset.glob("*.pdf"):
            assert pdf.name in text, f"{pdf.name} missing from {contents}"
        for png in imageset.glob("*.png"):
            assert png.name in text, f"{png.name} missing from {contents}"


def main():
    write_logo_svg(ROOT / "assets" / "logo.svg")
    icons = ROOT / "Sorot/Sorot/Resources/Assets.xcassets/AppIcon.appiconset"
    icons.mkdir(parents=True, exist_ok=True)
    for f in icons.glob("*.png"):
        f.unlink()
    slots = [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2),
             (256, 1), (256, 2), (512, 1), (512, 2)]
    for base, scale in slots:
        px = base * scale
        name = f"icon_{base}.png" if scale == 1 else f"icon_{base}@2x.png"
        shot(icon_html(px), px, px, icons / name)
        assert (icons / name).stat().st_size > 200, name

    assets = ROOT / "assets"
    shot(icon_html(1024), 1024, 1024, assets / "logo-1024.png")
    shot(icon_html(512), 512, 512, assets / "icon-512.png")
    shot(preview_html(), 1280, 640, assets / "social-preview.png")

    appicon = icons / "Contents.json"
    assert appicon.is_file()
    for slot in [
        "icon_16.png",
        "icon_16@2x.png",
        "icon_32.png",
        "icon_32@2x.png",
        "icon_128.png",
        "icon_128@2x.png",
        "icon_256.png",
        "icon_256@2x.png",
        "icon_512.png",
        "icon_512@2x.png",
    ]:
        assert (icons / slot).is_file(), slot
        assert slot in appicon.read_text(), slot

    verify_imagesets(ROOT / "Sorot/Sorot/Resources/Assets.xcassets")

    for p in sorted(icons.glob("*.png")) + sorted(assets.glob("*.png")):
        dim = subprocess.run(["file", "-b", str(p)], capture_output=True, text=True).stdout.strip()
        print(f"{p.name:22} {dim.split(',')[1].strip()}")


if __name__ == "__main__":
    main()
