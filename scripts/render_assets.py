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
    icons = ROOT / "Sorot/Sorot/Resources/Assets.xcassets/AppIcon.appiconset"
    icons.mkdir(parents=True, exist_ok=True)
    for stale in icons.glob("*.png"):
        stale.unlink()

    master = subprocess.run(["mktemp", "-d"], capture_output=True, text=True).stdout.strip()
    master_dir = pathlib.Path(master)
    master_png = master_dir / "master.png"
    page = master_dir / "master.html"
    page.write_text(icon_html(1024))
    # Three captures, the last one wins. A single shot on this renderer
    # occasionally returns a partially painted frame.
    for _ in range(3):
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
             "--hide-scrollbars", "--window-size=1024,1024",
             "--screenshot={0}".format(master_png), "file://{0}".format(page)],
            capture_output=True, check=True)

    for base, scale in [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2),
                        (256, 1), (256, 2), (512, 1), (512, 2)]:
        px = base * scale
        name = "icon_{0}.png".format(base) if scale == 1 else "icon_{0}@2x.png".format(base)
        subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-i", str(master_png),
             "-vf", "scale={0}:{0}:flags=lanczos".format(px), str(icons / name)],
            check=True)

    assets = ROOT / "assets"
    (assets / "logo-1024.png").write_bytes(master_png.read_bytes())
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", str(master_png),
         "-vf", "scale=512:512:flags=lanczos", str(assets / "icon-512.png")],
        check=True)
    shot(preview_html(), 1280, 640, assets / "social-preview.png")

    for path in sorted(icons.glob("*.png")) + sorted(assets.glob("*.png")):
        dims = subprocess.run(["file", "-b", str(path)], capture_output=True, text=True).stdout
        size = dims.split(",")[1].strip() if "," in dims else "?"
        print("{0:22} {1}".format(path.name, size))
    subprocess.run(["rm", "-rf", master])


if __name__ == "__main__":
    main()
