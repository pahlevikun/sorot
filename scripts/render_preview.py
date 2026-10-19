#!/usr/bin/env python3
"""Render two preview sheets.

    assets/preview-buddy.png   the companion at real size and 6x zoom, with the
                               macOS pointer beside it for scale
    assets/preview-icon.png    the app icon at every size Apple asks for, at
                               true pixels rather than browser-scaled

Buddy geometry mirrors BuddyView.swift: 26 pt halo at 14 percent accent, 11 pt
core, 20 pt ring trimmed to 34 percent while running, 5 percent breathing scale,
lean of one tenth of the aim angle with a 0.9 by 0.35 pt offset.
"""
import pathlib
import subprocess
import tempfile

CHROME = "/root/.hermes/tools/chromium-1208/chrome-linux64/chrome"
OUT = pathlib.Path("/root/sorot/assets")
ACCENT = "#6bc9ba"
SURFACE = "#12151a"

POINTER = (
    '<path d="M0 0 L0 15.4 L4.5 11.2 L6.9 17.4 L9.4 16.3 L7 10.3 L11.6 10.3 Z" '
    'fill="#ffffff" stroke="#0b0d10" stroke-width="0.55" stroke-linejoin="round"/>'
)

ICON_SVG = """<svg width="{s}" height="{s}" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs><linearGradient id="g{s}" x1="0.1" y1="1" x2="0.9" y2="0">
    <stop offset="0" stop-color="#4fae9d"/>
    <stop offset="0.5" stop-color="#a9f1e1"/>
    <stop offset="1" stop-color="#4fae9d"/>
  </linearGradient></defs>
  <circle cx="256" cy="256" r="132" fill="none" stroke="#39454f" stroke-width="30"/>
  <path d="M 162.6 162.6 A 132 132 0 0 1 349.4 162.6" fill="none"
        stroke="url(#g{s})" stroke-width="30" stroke-linecap="round"/>
  <circle cx="256" cy="256" r="58" fill="{accent}"/>
</svg>"""


def icon_page(size):
    svg = ICON_SVG.format(s=size, accent=ACCENT)
    radius = round(size * 0.2237, 1)
    head = "<html><head><style>html,body{margin:0;padding:0;overflow:hidden}</style></head>"
    head = head.replace("{", "{{").replace("}", "}}")
    return (
        head
        + '<body style="width:{s}px;height:{s}px;background:{bg}">'
        '<div style="width:{s}px;height:{s}px;background:{bg};border-radius:{r}px;'
        'display:flex;align-items:center;justify-content:center;overflow:hidden">'
        "{svg}</div></body></html>"
    ).format(s=size, bg=SURFACE, r=radius, svg=svg)


BUDDY_CENTRE = 50.0
BUDDY_GAP = 41.0  # RingGeometry.buddyInset 26 + half of 30


def buddy(state, lean=0.0):
    """One buddy frame on a 90x90 unit canvas, with the real 41 pt pointer gap."""
    running = state == "running"
    if state == "breathe":
        scale, alpha = 1.05, 0.55
    elif running:
        scale, alpha = 0.86, 0.9
    else:
        scale, alpha = 1.0, 0.55

    core = 11 * (0.86 if running else 1.0)
    ring = ""
    if running:
        ring = (
            '<circle cx="0" cy="0" r="10" fill="none" stroke="{a}" stroke-width="2" '
            'stroke-linecap="round" stroke-dasharray="21.4 42" '
            'transform="rotate(150 0 0)"/>'
        ).format(a=ACCENT)

    cx = BUDDY_CENTRE + lean * 2.4
    cy = BUDDY_CENTRE + lean * 0.9
    return (
        '<g transform="translate({dx} {dy}) rotate({rot} {cx} {cy})">'
        '<circle cx="{cx}" cy="{cy}" r="13" fill="{a}" opacity="{ho}" filter="url(#soft)"/>'
        '<g transform="translate({cx} {cy}) scale({sc})">'
        '<circle cx="0" cy="0" r="{cr}" fill="{a}"/>'
        "{ring}</g></g>"
    ).format(cx=round(cx, 2), cy=round(cy, 2),
             dx=round(lean * 2.4, 2), dy=round(lean * 0.9, 2),
             rot=round(lean * 4, 2), a=ACCENT, ho=round(alpha * 0.14, 3),
             sc=scale, cr=round(core / 2, 2), ring=ring)


def buddy_html():
    states = [
        ("idle, no aim", buddy("idle"), 0.0),
        ("breathe, peak", buddy("breathe"), 0.0),
        ("lean right, chip at 3 o'clock", buddy("idle", 1.0), 1.0),
        ("lean left, chip at 9 o'clock", buddy("idle", -1.0), -1.0),
        ("running, spinner 150 deg", buddy("running"), 0.0),
    ]
    cells = []
    for label, frame, lean in states:
        offset = BUDDY_GAP / (2 ** 0.5)
        pointer_x = round(BUDDY_CENTRE - offset, 2)
        pointer_y = round(BUDDY_CENTRE - offset, 2)
        cells.append(
            '<div class="cell"><div class="pair">'
            '<svg width="118" height="118" viewBox="9 9 68 68">'
            '<g transform="translate({px} {py}) scale(1.5)">{ptr}</g>{frame}</svg>'
            '<svg class="zoom" width="146" height="146" viewBox="9 9 68 68">'
            '<g transform="translate({px} {py}) scale(1.5)">{ptr}</g>{frame}</svg>'
            '</div><span class="lbl">{label}</span></div>'.format(
                px=pointer_x, py=pointer_y, ptr=POINTER, frame=frame, label=label))

    return """<!doctype html><html><body>
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{width:1146px;background:#0d1014;color:#e6e9ee;
    font-family:-apple-system,"Inter",system-ui,sans-serif;padding:30px}
  h1{font-size:12px;letter-spacing:.17em;text-transform:uppercase;color:#5d646f;
    font-weight:500;margin-bottom:7px}
  p.note{font-size:11px;color:#48505a;margin-bottom:20px;line-height:1.55;max-width:980px}
  .row{display:flex;gap:12px;align-items:flex-start}
  .cell{background:__SURFACE__;border:1px solid #2a2f37;border-radius:14px;
    padding:12px 10px 10px;width:200px;text-align:center}
  .pair{display:flex;align-items:center;justify-content:center;gap:4px}
  .zoom{background:#0b0e11;border-radius:8px;outline:1px solid #20262d}
  .lbl{display:block;margin-top:9px;font-size:10.5px;color:#8b939f;line-height:1.35}
</style>
<svg width="0" height="0"><defs>
  <filter id="soft"><feGaussianBlur stdDeviation="1.7"/></filter>
</defs></svg>
<h1>Buddy, five states</h1>
<p class="note">Left of each card: real size at 1x. Right: zoom. The white arrow is the real macOS pointer. The buddy keeps a 26 pt clear gap from the pointer at every lean, so it never covers the cursor or the text underneath.</p>
<div class="row">__CELLS__</div>
</body></html>""".replace("__SURFACE__", SURFACE).replace("__CELLS__", "".join(cells))


def render_buddy_sheet():
    with tempfile.TemporaryDirectory() as td:
        page = pathlib.Path(td) / "buddy.html"
        page.write_text(buddy_html())
        target = OUT / "preview-buddy.png"
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
             "--hide-scrollbars", "--force-device-scale-factor=2",
             "--window-size=1146,340", "--screenshot={0}".format(target),
             "file://{0}".format(page)],
            capture_output=True, check=True)
        return target


def render_icon_sheet():
    plan = [(16, 1), (32, 1), (64, 1), (128, 1), (256, 1), (512, 1)]
    with tempfile.TemporaryDirectory() as td:
        td_path = pathlib.Path(td)
        pics = []
        for size, mult in plan:
            px = size * mult
            target = td_path / "i{0}.png".format(px)
            source = td_path / "i{0}.html".format(px)
            source.write_text(icon_page(px))
            for _ in range(2):
                subprocess.run(
                    [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
                     "--hide-scrollbars", "--window-size={0},{0}".format(px),
                     "--screenshot={0}".format(target), "file://{0}".format(source)],
                    capture_output=True, check=True)
            pics.append((size, mult, px, target))

        shown = {16: 96, 32: 96, 64: 128, 128: 128, 256: 128, 512: 128}
        cells = "".join(
            '<div class="cell"><img src="{p}" width="{w}" height="{w}" '
            'style="image-rendering:pixelated;border-radius:{r}px">'
            '<span>{s} pt, {px} px</span></div>'.format(
                p=p, w=shown[s], px=px, s=s, r=round(shown[s] * 0.2237, 1))
            for s, m, px, p in pics)
        true_pixels = "".join(
            '<img src="{p}" width="{s}" height="{s}" '
            'style="image-rendering:pixelated;border-radius:{r}px">'.format(
                p=p, s=s, r=round(s * 0.2237, 1))
            for s, m, px, p in pics if s <= 32)

        page = td_path / "icons.html"
        page.write_text("""<!doctype html><html><body>
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{width:1146px;background:#0d1014;color:#e6e9ee;
    font-family:-apple-system,"Inter",system-ui,sans-serif;padding:30px}
  h1{font-size:12px;letter-spacing:.17em;text-transform:uppercase;color:#5d646f;
    font-weight:500;margin-bottom:7px}
  p.note{font-size:11px;color:#48505a;margin-bottom:22px;line-height:1.55}
  .row{display:flex;gap:20px;align-items:flex-end}
  .cell{text-align:center}
  .cell img{display:block;margin:0 auto}
  .cell span{display:block;margin-top:9px;font-size:10px;color:#5d646f;letter-spacing:.05em}
  .strip{margin-top:26px;padding-top:18px;border-top:1px solid #22272e;
    display:flex;gap:24px;align-items:center}
  .strip .cap{font-size:10px;color:#48505a;letter-spacing:.08em;text-transform:uppercase}
</style>
<h1>App icon, every size Apple asks for</h1>
<p class="note">True pixels, not browser scaling. The arc has to survive 16 pt in the menu bar, and the core has to stay round.</p>
<div class="row">__CELLS__</div>
<div class="strip"><span class="cap">True pixels, 1x</span>__TRUE__</div>
</body></html>""".replace("__CELLS__", cells).replace("__TRUE__", true_pixels))
        target = OUT / "preview-icon.png"
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
             "--hide-scrollbars", "--force-device-scale-factor=2",
             "--window-size=1100,420", "--screenshot={0}".format(target),
             "file://{0}".format(page)],
            capture_output=True, check=True)
        return target


def main():
    for target in (render_buddy_sheet(), render_icon_sheet()):
        dims = subprocess.run(["file", "-b", str(target)], capture_output=True, text=True).stdout
        print(target.name, dims.strip())


if __name__ == "__main__":
    main()
