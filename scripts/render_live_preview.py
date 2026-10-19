#!/usr/bin/env python3
"""Render the overlay as it actually looks, at 1:1 on a 1440x900 screen.

    assets/preview-live.png

Uses the shipped constants: orbit 132, chip 52, halo 26, core 10 with a 1.4 pt
ink ring, buddy gap 26 pt from the pointer, selected chip on accent, others
muted. Background is a real document so contrast is judged against content, not
against an empty canvas.
"""
import math
import pathlib
import subprocess

CHROME = "/root/.hermes/tools/chromium-1208/chrome-linux64/chrome"
OUT = pathlib.Path("/root/sorot/assets")

W, H = 1440, 900
INK = "#0b0d10"
FILL = "#ffffff"
ACCENT = "#6bc9ba"
SURFACE = "#12151a"
RAISED = "#20252c"
LINE = "#2a2f37"
TEXT = "#e6e9ee"
MUTED = "#8b939f"
DIM = "#5d646f"

CURSOR = (620, 430)

ICONS = {
    "lang": "M5 18 9.5 6 14 18 M7 14h5",
    "copy": "M4 4h11v11H4z M9 19.5h9a2 2 0 0 0 2-2v-9",
    "swap": "M4 8.4h12.4l-3.4-3.4 M20 15.6H7.6l3.4 3.4",
    "table": "M4 5h16v14H4z M4 10h16 M4 14.5h16 M9.5 10v9 M15 10v9",
    "slug": "M3.4 12h9 M16 12h4.6 M12.6 9.4 13.8 12l-1.2 2.6",
}
CHIPS = [
    ("lang", "Benerin"),
    ("copy", "Salin"),
    ("slug", "Slug"),
    ("table", "Tabel"),
    ("swap", "Satuan"),
]


def icon(name, size, colour):
    return (
        '<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" '
        'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
        '<path d="{d}"/></svg>'
    ).format(s=size, c=colour, d=ICONS[name])


def chip(x, y, name, label, selected):
    size = 52
    border = ACCENT if selected else LINE
    bg = "#22312f" if selected else SURFACE
    label_colour = TEXT if selected else MUTED
    icon_colour = ACCENT if selected else MUTED
    shadow = "0 10px 26px rgba(11,13,16,.45)" if selected else "0 6px 16px rgba(11,13,16,.30)"
    scale = 1.06 if selected else 1.0
    return (
        '<div style="position:absolute;left:{x:.1f}px;top:{y:.1f}px;width:{s}px;height:{s}px;'
        'margin-left:{ms:.1f}px;margin-top:{ms:.1f}px;transform:scale({sc});'
        'background:{bg};border:1.4px solid {b};border-radius:12px;box-shadow:{sh};'
        'display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px">'
        "{ic}"
        '<span style="font:600 9px -apple-system,system-ui;color:{lc};letter-spacing:.01em">{lb}</span>'
        "</div>"
    ).format(x=x, y=y, s=size, ms=-size / 2 * (1.06 if selected else 1), sc=scale,
             bg=bg, b=border, sh=shadow, ic=icon(name, 22, icon_colour),
             lc=label_colour, lb=label)


def buddy(cx, cy, running=False):
    halo = 26 * (1.18 if running else 1.0)
    core = 10 * (1.18 if running else 1.0)
    ring = ""
    if running:
        ring = (
            '<div style="position:absolute;left:{i}px;top:{i}px;width:{r}px;height:{r}px;'
            'border:2px solid rgba(11,13,16,.72);border-radius:50%"></div>'
        ).format(i=(halo - 34) / 2, r=34)
    return (
        '<div style="position:absolute;left:{cx:.1f}px;top:{cy:.1f}px;width:{hs}px;height:{hs}px;'
        'margin-left:{hm:.1f}px;margin-top:{hm:.1f}px">'
        '<div style="position:absolute;inset:0;border-radius:50%;background:{f};'
        'opacity:.28;filter:blur(5px)"></div>{ring}'
        '<div style="position:absolute;left:50%;top:50%;width:{cs:.1f}px;height:{cs:.1f}px;'
        'margin:{cm:.1f}px 0 0 {cm:.1f}px;border-radius:50%;background:{f};'
        'border:1.4px solid {i};box-shadow:0 1px 2px rgba(11,13,16,.5)"></div></div>'
    ).format(cx=cx, cy=cy, hs=halo, hm=-halo / 2, ring=ring, f=FILL, i=INK,
             cs=core, cm=-core / 2)


def pointer(x, y):
    return (
        '<svg style="position:absolute;left:{x}px;top:{y}px;filter:drop-shadow(0 2px 3px '
        'rgba(0,0,0,.55))" width="24" height="30" viewBox="0 0 13 19">'
        '<path d="M0 0 L0 15.4 L4.5 11.2 L6.9 17.4 L9.4 16.3 L7 10.3 L11.6 10.3 Z" '
        'fill="{f}" stroke="{i}" stroke-width="0.55" stroke-linejoin="round"/></svg>'
    ).format(x=x, y=y, f=FILL, i=INK)


def document():
    body = [
        ("Re: laporan mingguan", "h"),
        ("Halo tim,", "p"),
        ("kita harus segera memperbaiki ini sebelum tenggat yang sudah kita "
         "tetapkan bersama, dimana beberapa tim masih belum update status.", "sel"),
        ("Analisa awal menunjukkan dua hambatan utama di jalur produksi.", "p"),
        ("Mohon konfirmasi sebelum jam 5 sore.", "p"),
    ]
    lines = ""
    for text, kind in body:
        if kind == "h":
            lines += ('<div style="font:600 15px -apple-system,system-ui;color:#e6e9ee;'
                      'margin-bottom:16px">' + text + "</div>")
        elif kind == "sel":
            lines += ('<div style="font:400 14.5px/1.85 -apple-system,system-ui;'
                      'color:#c9ced7;background:rgba(107,201,186,.16);'
                      'box-shadow:0 0 0 3px rgba(107,201,186,.16);border-radius:3px;'
                      'display:inline">' + text + "</div>")
        else:
            lines += ('<div style="font:400 14.5px/1.85 -apple-system,system-ui;'
                      'color:#c9ced7;margin-bottom:12px">' + text + "</div>")
    return (
        '<div style="position:absolute;left:72px;top:104px;width:660px;height:400px;'
        'background:#191d23;border:1px solid {line};border-radius:14px;overflow:hidden;'
        'box-shadow:0 30px 70px rgba(0,0,0,.45)">'
        '<div style="height:34px;display:flex;align-items:center;gap:7px;padding:0 14px;'
        'border-bottom:1px solid {line};background:#20252c">'
        '<i style="width:10px;height:10px;border-radius:50%;background:#3a4048;display:block"></i>'
        '<i style="width:10px;height:10px;border-radius:50%;background:#3a4048;display:block"></i>'
        '<i style="width:10px;height:10px;border-radius:50%;background:#3a4048;display:block"></i>'
        '<span style="margin-left:10px;font:11px ui-monospace,monospace;color:#5d646f">'
        "balasan-draft.md</span></div>"
        '<div style="padding:26px 30px">{lines}</div></div>'
    ).format(line=LINE, lines=lines)


def preview_panel():
    return (
        '<div style="position:absolute;left:866px;top:392px;width:436px;background:#191d23;'
        'border:1px solid {line};border-radius:16px;overflow:hidden;'
        'box-shadow:0 30px 70px rgba(0,0,0,.5)">'
        '<div style="display:flex;justify-content:space-between;align-items:center;'
        'padding:13px 16px;border-bottom:1px solid {line};background:#20252c">'
        '<span style="font:10px -apple-system,system-ui;letter-spacing:.12em;color:{acc}">'
        "PRATINJAU</span>"
        '<span style="font:10px ui-monospace,monospace;color:#5d646f">2 usul</span></div>'
        '<div style="padding:16px">'
        '<div style="display:flex;align-items:center;gap:8px;font:13.5px -apple-system,system-ui;'
        'margin-bottom:10px"><span style="color:#db8c7c;text-decoration:line-through">dimana</span>'
        '<span style="color:#5d646f;font-size:12px">&#8594;</span>'
        '<span style="color:#79c392">di mana</span></div>'
        '<div style="display:flex;align-items:center;gap:8px;font:13.5px -apple-system,system-ui">'
        '<span style="color:#db8c7c;text-decoration:line-through">Analisa</span>'
        '<span style="color:#5d646f;font-size:12px">&#8594;</span>'
        '<span style="color:#79c392">Analisis</span></div>'
        '<div style="font:11.5px/1.5 -apple-system,system-ui;color:#8b939f;margin-top:14px">'
        "Kalimat dipendekkan satu kata. Nada tetap formal.</div></div>"
        '<div style="padding:11px 16px;border-top:1px solid {line};display:flex;'
        'justify-content:space-between;font:10.5px ui-monospace,monospace;color:#5d646f">'
        "<span>lepas &#8997; untuk terapkan</span><span>esc batal</span></div></div>"
    ).format(line=LINE, acc=ACCENT)


def main():
    cx, cy = CURSOR
    chips = ""
    for index, (name, label) in enumerate(CHIPS):
        angle = math.radians(-90 + 360 / len(CHIPS) * index)
        x = cx + 132 * math.cos(angle)
        y = cy + 132 * math.sin(angle)
        chips += chip(x, y, name, label, selected=(index == 0))

    gap = 26 + 15
    buddy_cx = cx + gap
    buddy_cy = cy + gap
    hint = (f"&#8997; ditahan &#183; {len(CHIPS)} alat &#183; konteks: teks terseleksi")

    html = """<!doctype html><html><body>
<style>
  *{{box-sizing:border-box;margin:0;padding:0}}
  html,body{{width:{w}px;height:{h}px;overflow:hidden;background:#0e1116}}
  body{{position:relative}}
  body{{background:linear-gradient(160deg,#0f1216 0%,#12151a 46%,#0e1116 100%);
    font-family:-apple-system,"Inter",system-ui,sans-serif;color:{text}}}
  .veil{{position:absolute;inset:0;background:
    radial-gradient(360px 360px at {cx}px {cy}px, rgba(11,14,18,.28), transparent 72%)}}
  .hint{{position:absolute;left:72px;top:540px;font:11.5px ui-monospace,monospace;
    color:{dim};letter-spacing:.05em}}
</style>
<div class="veil"></div>
{doc}
{hint_el}
{chips}
{buddy}
{pointer}
{panel}
</body></html>""".format(w=W, h=H, text=TEXT, cx=cx, cy=cy, dim=DIM,
                          doc=document(), hint_el='<div class="hint">' + hint + "</div>",
                          chips=chips, buddy=buddy(buddy_cx, buddy_cy),
                          pointer=pointer(cx - 2, cy - 2), panel=preview_panel())

    out = OUT / "preview-live.png"
    with __import__("tempfile").TemporaryDirectory() as td:
        page = pathlib.Path(td) / "live.html"
        page.write_text(html)
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
                        "--hide-scrollbars", "--force-device-scale-factor=2",
                        "--window-size={0},{1}".format(W, H),
                        "--screenshot={0}".format(out),
                        "file://{0}".format(page)], capture_output=True, check=True)
    dims = subprocess.run(["file", "-b", str(out)], capture_output=True, text=True).stdout
    print(out.name, dims.strip())


if __name__ == "__main__":
    main()
