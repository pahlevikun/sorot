#!/usr/bin/env python3
"""Render the two motion states as filmstrips.

    assets/preview-bloom.png    the wheel opening out of the press point
    assets/preview-pulse.png    the buddy pulsing while a tool runs

Both use the same geometry as RingGeometry and BuddyView: orbit 132, chip 52,
buddy core 11 pt, halo 26 pt, ripple expanding 20 to 33 pt while fading.
"""
import math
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

CHIP_LABELS = ["Benerin", "Salin", "Slug", "Satuan", "Base64"]


def wheel_frame(bloom, box=430.0, orbit=132.0, chip=52.0):
    """Chips interpolated from the press point by `bloom`, as RingView does."""
    center = box / 2
    cells = []
    count = len(CHIP_LABELS)
    for index, label in enumerate(CHIP_LABELS):
        angle = math.radians(-90 + 360 / count * index)
        x = center + orbit * math.cos(angle) * bloom
        y = center + orbit * math.sin(angle) * bloom
        size = chip * (0.40 + 0.60 * bloom)
        opacity = 1.0 if bloom == 0 else min(1.0, 0.55 + bloom)
        cells.append(
            '<g transform="translate({x:.1f} {y:.1f})" opacity="{o:.2f}">'
            '<rect x="{w2:.1f}" y="{h2:.1f}" width="{s:.1f}" height="{s:.1f}" rx="{r:.1f}" '
            'fill="#20252c" stroke="#2a2f37"/>'
            '<text x="0" y="3" text-anchor="middle" font-size="{fs:.1f}" '
            'font-family="system-ui" fill="#c6ccd4">{l}</text></g>'.format(
                x=x, y=y, o=opacity, w2=-size / 2, h2=-size / 2, s=size,
                r=size * 0.24, fs=size * 0.19, l=label))

    halo = (
        '<circle cx="{c}" cy="{c}" r="{r:.1f}" fill="none" stroke="{a}" '
        'stroke-width="1.2" opacity="{o:.2f}"/>'.format(
            c=center, r=18 + 34 * bloom, a=ACCENT, o=max(0.0, 0.5 - bloom * 0.45)))

    return (
        '<svg width="{b}" height="{b}" viewBox="0 0 {b} {b}">'
        '<rect width="{b}" height="{b}" fill="{bg}" rx="14"/>'
        "{halo}{cells}"
        '<g transform="translate({c} {c})">{ptr}</g>'
        "</svg>"
    ).format(b=box, bg=SURFACE, halo=halo, cells="".join(cells),
             c=center, ptr=POINTER)


def bloom_sheet():
    frames = [0.0, 0.34, 0.68, 1.0]
    labels = ["press, bloom 0", "60 ms", "110 ms", "settled, 160 ms"]
    cells = "".join(
        '<div class="f">' + wheel_frame(b) + '<span>%s, bloom %.2f</span></div>' % (l, b)
        for b, l in zip(frames, labels))
    return """<!doctype html><html><body>
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{width:1900px;background:#0d1014;color:#e6e9ee;
    font-family:-apple-system,"Inter",system-ui,sans-serif;padding:30px}
  h1{font-size:12px;letter-spacing:.17em;text-transform:uppercase;color:#5d646f;
    font-weight:500;margin-bottom:7px}
  p.note{font-size:11px;color:#48505a;margin-bottom:20px;line-height:1.55;max-width:960px}
  .row{display:flex;gap:12px}
  .f{text-align:center}
  .f span{display:block;margin-top:9px;font-size:10px;color:#5d646f}
</style>
<h1>Wheel opens out of the press point</h1>
<p class="note">Chips start on the cursor and travel to the orbit on a spring, response 0.30, damping 0.74, while scaling from 40 to 100 percent. The whole opening is 160 ms, under the 120 ms armed delay plus one frame.</p>
<div class="row">__CELLS__</div>
</body></html>""".replace("__CELLS__", cells)


def buddy_frame(ring_progress, core_scale, box=180.0):
    center = box / 2
    ring_r = 10 * (0.55 + 1.10 * ring_progress)
    ring_opacity = max(0.0, 0.55 * (1 - ring_progress))
    return (
        '<svg width="{b}" height="{b}" viewBox="0 0 {b} {b}">'
        '<rect width="{b}" height="{b}" fill="{bg}" rx="14"/>'
        '<circle cx="{c}" cy="{c}" r="13" fill="{a}" opacity="0.14" filter="url(#s)"/>'
        '<circle cx="{c}" cy="{c}" r="{rr:.1f}" fill="none" stroke="{a}" '
        'stroke-width="1.4" opacity="{ro:.2f}"/>'
        '<circle cx="{c}" cy="{c}" r="{cr:.1f}" fill="{a}"/>'
        "</svg>"
    ).format(b=box, bg=SURFACE, c=center, a=ACCENT, rr=ring_r,
             ro=ring_opacity, cr=5.5 * core_scale)


def pulse_sheet():
    frames = [(0.0, 1.0), (0.25, 1.06), (0.5, 1.12), (0.75, 1.18), (1.0, 1.0)]
    labels = ["t 0", "155 ms", "310 ms", "465 ms", "620 ms"]
    cells = "".join(
        '<div class="f">' + buddy_frame(p, s) + '<span>%s</span></div>' % l
        for (p, s), l in zip(frames, labels))
    return """<!doctype html><html><body>
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{width:1900px;background:#0d1014;color:#e6e9ee;
    font-family:-apple-system,"Inter",system-ui,sans-serif;padding:30px}
  h1{font-size:12px;letter-spacing:.17em;text-transform:uppercase;color:#5d646f;
    font-weight:500;margin-bottom:7px}
  p.note{font-size:11px;color:#48505a;margin-bottom:20px;line-height:1.55;max-width:980px}
  .row{display:flex;gap:14px;align-items:flex-end}
  .f{text-align:center}
  .f span{display:block;margin-top:9px;font-size:10px;color:#5d646f}
</style>
<svg width="0" height="0"><defs>
  <filter id="s"><feGaussianBlur stdDeviation="2"/></filter>
</defs></svg>
<h1>Buddy pulses while a tool runs</h1>
<p class="note">Core breathes between 100 and 118 percent on a 620 ms ease-in-out, and a ripple grows from 20 to 33 pt while fading out. A second ripple starts half a cycle later, so the rhythm never stops. When the tool finishes the ripple and the pulse both stop at once, no fade out to wait for.</p>
<div class="row">__CELLS__</div>
</body></html>""".replace("__CELLS__", cells)


def render(html, height, target):
    with tempfile.TemporaryDirectory() as td:
        page = pathlib.Path(td) / "p.html"
        page.write_text(html)
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
                        "--hide-scrollbars", "--force-device-scale-factor=2",
                        "--window-size=1900,{0}".format(height),
                        "--screenshot={0}".format(target),
                        "file://{0}".format(page)], capture_output=True, check=True)
    return target


def main():
    for target in (render(bloom_sheet(), 560, OUT / "preview-bloom.png"),
                   render(pulse_sheet(), 300, OUT / "preview-pulse.png")):
        dims = subprocess.run(["file", "-b", str(target)], capture_output=True, text=True).stdout
        print(target.name, dims.strip())


if __name__ == "__main__":
    main()
