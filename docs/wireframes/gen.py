#!/usr/bin/env python3
"""Pointer-first toolbox wireframes. Generates HTML, chrome headless renders PNG."""
import pathlib

OUT = pathlib.Path(__file__).parent
OUT.mkdir(parents=True, exist_ok=True)

T = {
    "base": "#12151a", "panel": "#191d23", "panel2": "#20252c", "line": "#2a2f37",
    "text": "#e6e9ee", "muted": "#8b939f", "dim": "#5d646f",
    "accent": "#6bc9ba", "accent_soft": "rgba(107,201,186,.16)",
    "add": "#79c392", "del": "#db8c7c",
}

I = {
 "lang": '<path d="M5 18 9.5 6 14 18"/><path d="M7 14h5"/><path d="M15.5 15.5l2 2 3.5-4.5"/>',
 "copy": '<rect x="4" y="4" width="11" height="11" rx="2.2"/><path d="M9 19.5h9a2 2 0 0 0 2-2v-9"/>',
 "tr":   '<path d="M4 7h9M8.5 4v3"/><path d="M11 7c0 4-3 7.2-7 8.2"/><path d="M6 11c1.4 2.6 3.4 4.1 6 5"/><path d="M13 19l3.4-8 3.4 8"/><path d="M14.4 16.2h4"/>',
 "tick": '<path d="M4 9V7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v2a2 2 0 0 0 0 6v2a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-2a2 2 0 0 0 0-6z"/><path d="M9 9.5h6M9 13h4"/>',
 "table": '<rect x="4" y="5" width="16" height="14" rx="2.2"/><path d="M4 10h16M4 14.5h16M9.5 10v9M15 10v9"/>',
 "term": '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><path d="M7 10l2.5 2.4L7 15"/><path d="M12.5 15h4"/>',
 "img":  '<rect x="4" y="5" width="16" height="14" rx="2.5"/><circle cx="9" cy="10" r="1.4"/><path d="M5.4 17l4.4-4.4 3 3L16 12.4 19 15.4"/>',
 "file": '<path d="M7.4 3.6h6.8l4.2 4.2V20a1.4 1.4 0 0 1-1.4 1.4H7.4A1.4 1.4 0 0 1 6 20V5a1.4 1.4 0 0 1 1.4-1.4z"/><path d="M14 3.8v4.4h4.2"/>',
 "drop": '<path d="M12 4c3 3.5 5 6 5 8.6A5 5 0 0 1 7 12.6C7 10 9 7.5 12 4z"/>',
 "brace":'<path d="M9.5 4c-2 0-2.6.8-2.6 2.6S6.4 9.6 4.6 10c1.8.4 2.3 1.6 2.3 3.4S7.5 20 9.5 20"/><path d="M14.5 4c2 0 2.6.8 2.6 2.6s.5 3 2.3 3.4c-1.8.4-2.3 1.6-2.3 3.4S16.5 20 14.5 20"/>',
 "hash": '<path d="M9.5 4 7.5 20M16.5 4l-2 16M4 9h16M3.4 15h16"/>',
 "ruler":'<path d="M3 15.2 15.2 3 21 8.8 8.8 21z"/><path d="M8 10.2l2 2M11 7.2l2 2M5 13.2l2 2"/>',
 "grid": '<rect x="4" y="4" width="6.4" height="6.4" rx="1.6"/><rect x="13.6" y="4" width="6.4" height="6.4" rx="1.6"/><rect x="4" y="13.6" width="6.4" height="6.4" rx="1.6"/><rect x="13.6" y="13.6" width="6.4" height="6.4" rx="1.6"/>',
 "scan": '<path d="M4 8.5V6.4A2.4 2.4 0 0 1 6.4 4H8.5M15.5 4h2.1A2.4 2.4 0 0 1 20 6.4v2.1M20 15.5v2.1a2.4 2.4 0 0 1-2.4 2.4h-2.1M8.5 20H6.4A2.4 2.4 0 0 1 4 17.6v-2.1"/><path d="M4.5 12h15"/>',
 "swap": '<path d="M4 8.4h12.4l-3.4-3.4M20 15.6H7.6l3.4 3.4"/>',
 "gear": '<circle cx="12" cy="12" r="3.1"/><path d="M12 3.2v2.4M12 18.4v2.4M3.2 12h2.4M18.4 12h2.4M5.8 5.8l1.7 1.7M16.5 16.5l1.7 1.7M18.2 5.8l-1.7 1.7M7.5 16.5l-1.7 1.7"/>',
}


def svg(name, size=22, color="currentColor", sw=1.7):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" '
            f'stroke="{color}" stroke-width="{sw}" stroke-linecap="round" '
            f'stroke-linejoin="round">{I[name]}</svg>')


def chip(icon, label, state="on"):
    return (f'<div class="chip {state}"><span class="ic">{svg(icon)}</span>'
            f'<span class="lb">{label}</span></div>')


HEAD = f"""<!doctype html><meta charset="utf-8"><style>
*{{box-sizing:border-box;margin:0;padding:0}}
html,body{{width:1280px;height:824px;overflow:hidden}}
body{{background:{T['base']};font-family:-apple-system,"SF Pro Text","Inter",system-ui,sans-serif;
      color:{T['text']};-webkit-font-smoothing:antialiased}}
.mono{{font-family:"SF Mono",ui-monospace,"JetBrains Mono",monospace}}
.wall{{position:absolute;inset:0;background:
   radial-gradient(900px 620px at 12% 8%, #1b253033 0%, transparent 70%),
   radial-gradient(760px 560px at 92% 92%, #21323a26 0%, transparent 70%),
   linear-gradient(160deg,#0f1216 0%,#12151a 46%,#0e1116 100%)}}
.k{{font-size:11px;letter-spacing:.14em;text-transform:uppercase;color:{T['muted']}}}
</style>"""

# ---------------------------------------------------------------- screen 1
def screen_ring():
    chips = [
        ((168, 0), "lang", "Benerin bahasa", "on"),
        ((300, -150), "copy", "Copy plain", "on"),
        ((0, -1), "") ,
    ]
    # place 4 chips on a circle around (520,432) r=134
    import math
    cx, cy, r = 520, 432, 134
    angles = [205, 305, 55, 125]  # left, top-right, right, bottom
    items = [("lang", "Benerin bahasa"), ("copy", "Copy plain"),
             ("tr", "Terjemah"), ("tick", "Jadi tiket")]
    ring = ""
    for (a, (ic, lb)) in zip(angles, items):
        x = cx + r * math.cos(math.radians(a))
        y = cy + r * math.sin(math.radians(a))
        st = "on"
        ring += (f'<div class="chip {st}" style="left:{x:.0f}px;top:{y:.0f}px;'
                 f'transform:translate(-50%,-50%)">'
                 f'<span class="ic">{svg(ic)}</span><span class="lb">{lb}</span></div>')
    return HEAD + f"""
<div class="wall"></div>

<div class="win" style="left:64px;top:96px;width:648px;height:392px">
  <div class="bar"><i></i><i></i><i></i><span class="mono">laporan-mingguan.md</span></div>
  <div class="body">
    <p class="h">Re: laporan mingguan</p>
    <p class="t">Halo tim,</p>
    <p class="t sel">kita harus segera memperbaiki ini sebelum deadline yang sudah
    kita tetapkan bersama, dimana beberapa tim masih belum update status.</p>
    <p class="t dim">Analisa awal menunjukkan dua hambatan utama.</p>
  </div>
</div>

<div class="ringzone" style="left:0;top:0"></div>
{ring}

<div class="dead" style="left:{cx}px;top:{cy}px"></div>
<div class="ptr" style="left:{cx}px;top:{cy}px">
  <svg width="15" height="20" viewBox="0 0 15 20"><path d="M1 1l12 8.4-5.1.9 2.9 5.6-2.2 1.1-2.8-5.7L1 16.4z"
   fill="#fff" stroke="#0b0d10" stroke-width="1.1"/></svg>
</div>

<div class="hint mono" style="left:64px;top:596px">⌥ held · 4 tool · context: selected text</div>

<div class="preview" style="left:772px;top:250px;width:436px">
  <div class="pv-top"><span class="tag">PREVIEW · not applied yet</span>
    <span class="diff mono">2 suggestions</span></div>
  <div class="pv-body">
    <div class="line"><span class="del">dimana</span> <span class="arrow">→</span>
      <span class="add">di mana</span></div>
    <div class="line"><span class="del">deadline yang sudah</span> <span class="arrow">→</span>
      <span class="add">tenggat</span></div>
    <div class="note">Sentence shortened by one word. Tone stays formal.</div>
  </div>
  <div class="pv-foot mono">↵ apply · esc cancels · ⌘Z 3 detik</div>
</div>

<style>
.win{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:14px;overflow:hidden;box-shadow:0 24px 60px #0008}}
.bar{{height:34px;display:flex;align-items:center;gap:7px;padding:0 14px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.bar i{{width:10px;height:10px;border-radius:50%;background:#3a4048;display:block}}
.bar span{{margin-left:10px;font-size:11px;color:{T['dim']}}}
.body{{padding:26px 30px}}
.p{{}}
.h{{font-size:15px;font-weight:600;margin-bottom:16px}}
.t{{font-size:14.5px;line-height:1.85;color:#c9ced7;margin-bottom:12px;max-width:520px}}
.t.dim{{color:{T['muted']}}}
.t.sel{{background:{T['accent_soft']};box-shadow:0 0 0 3px {T['accent_soft']};border-radius:3px}}
.ringzone{{position:absolute;width:1280px;height:824px;
  background:radial-gradient(320px 320px at 520px 432px, #0b0e1233 0%, transparent 72%)}}
.chip{{position:absolute;width:96px;height:64px;border-radius:16px;display:flex;
  flex-direction:column;align-items:center;justify-content:center;gap:5px;
  background:{T['panel2']};border:1px solid {T['line']};color:#cfd5dd;
  box-shadow:0 10px 26px #0006}}
.chip .ic{{display:flex;color:{T['muted']}}}
.chip .lb{{font-size:10.5px;font-weight:500;letter-spacing:.01em;text-align:center;line-height:1.1}}
.chip.on{{border-color:#3b5c56;background:#1d2a2b}}
.chip.on .ic{{color:{T['accent']}}}
.chip.on .lb{{color:#d9e6e3}}
.chip.focus{{width:112px;height:72px;border-color:{T['accent']};background:#22312f;
  box-shadow:0 18px 44px #000a, 0 0 0 6px rgba(107,201,186,.10)}}
.dead{{position:absolute;width:56px;height:56px;margin:-28px 0 0 -28px;border-radius:50%;
  border:1px dashed #3a424b}}
.ptr{{position:absolute;margin:-2px 0 0 -1px;filter:drop-shadow(0 3px 6px #0009)}}
.hint{{position:absolute;font-size:11.5px;color:{T['dim']};letter-spacing:.06em}}
.preview{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:16px;overflow:hidden;box-shadow:0 26px 64px #0009}}
.pv-top{{display:flex;justify-content:space-between;align-items:center;padding:13px 16px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.tag{{font-size:10px;letter-spacing:.12em;color:{T['accent']}}}
.diff{{font-size:10px;color:{T['dim']}}}
.pv-body{{padding:16px}}
.line{{display:flex;align-items:center;gap:8px;font-size:13.5px;margin-bottom:10px}}
.del{{color:{T['del']};text-decoration:line-through;text-decoration-color:#db8c7c88}}
.add{{color:{T['add']}}}
.arrow{{color:{T['dim']};font-size:12px}}
.note{{font-size:11.5px;color:{T['muted']};margin-top:14px;line-height:1.5}}
.pv-foot{{padding:11px 16px;border-top:1px solid {T['line']};font-size:10.5px;color:{T['dim']}}}
</style>"""


# ---------------------------------------------------------------- screen 2
def screen_anatomy():
    cx, cy, r = 372, 430, 132
    return HEAD + f"""
<div class="wall"></div>
<div class="grid-bg"></div>

<div class="k" style="position:absolute;left:64px;top:56px">anatomi interaksi · pointer-first</div>
<div class="ttl" style="position:absolute;left:64px;top:78px">Roda nempel kursor, commit saat release</div>

<svg width="720" height="720" style="position:absolute;left:20px;top:80px">
  <circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="#39424c" stroke-dasharray="3 6"/>
  <circle cx="{cx}" cy="{cy}" r="28" fill="none" stroke="#4b5560" stroke-dasharray="2 4"/>
  <circle cx="{cx}" cy="{cy}" r="{r+46}" fill="none" stroke="#2a3138" stroke-dasharray="2 8"/>
  <!-- radial spokes with gap -->
  <g stroke="#2f373f" stroke-width="1">
    <line x1="{cx+30}" y1="{cy}" x2="{cx+96}" y2="{cy}"/>
    <line x1="{cx}" y1="{cy-30}" x2="{cx}" y2="{cy-96}"/>
    <line x1="{cx}" y1="{cy+30}" x2="{cx}" y2="{cy+96}"/>
  </g>
  <!-- pointer path arrow -->
  <path d="M{cx+8} {cy-4} Q {cx+80} {cy-70} {cx+120} {cy-14}" fill="none"
        stroke="{T['accent']}" stroke-width="1.6" stroke-dasharray="5 5"/>
  <path d="M{cx+114} {cy-26} l8 12 -14 1z" fill="{T['accent']}"/>
</svg>

<circle cx="{cx}" cy="{cy}" r="5" fill="#fff"/>
<circle cx="{cx}" cy="{cy}" r="11" fill="none" stroke="{T['accent']}" stroke-width="1.4" opacity=".7"/>

<div class="chipfocus" style="left:{cx+r}px;top:{cy-58}px">
  <span class="ic">{svg("lang", 24, T['accent'])}</span>
  <span class="lb">Benerin bahasa</span>
</div>
<div class="chipg" style="left:{cx}px;top:{cy-r-32}px">{svg("copy")}<span>Copy plain</span></div>
<div class="chipg" style="left:{cx}px;top:{cy+r+32}px">{svg("tr")}<span>Terjemah</span></div>
<div class="chipg" style="left:{cx-r-48}px;top:{cy}px">{svg("tick")}<span>Jadi tiket</span></div>

<div class="cl mono" style="left:{cx+40}px;top:{cy+96}px">1</div>
<div class="cl mono" style="left:{cx+150}px;top:{cy-86}px">2</div>
<div class="cl mono" style="left:{cx+196}px;top:{cy+6}px">3</div>
<div class="cl mono" style="left:{cx-30}px;top:{cy-118}px">4</div>

<div class="spec">
  <div class="srow"><b>1</b><div><p>Dead zone 56 px</p><span>Return to centre cancels. Nothing is selected by an accidental drift.</span></div></div>
  <div class="srow"><b>2</b><div><p>Orbit 132 px, chip 52 px</p><span>Target efektif 96 px. Overshoot aman: geser jauh lalu balik, tetap kena.</span></div></div>
  <div class="srow"><b>3</b><div><p>Commit saat release ⌥</p><span>No click. A click is one more step, and the hand is already on the mouse.</span></div></div>
  <div class="srow"><b>4</b><div><p>Chip count follows the context</p><span>Maks 5. More than five means the context filter is wrong, not that the wheel needs scrolling.</span></div></div>

  <div class="tl">
    <div class="tl-row"><span class="mono">0 ms</span> ⌥ pressed</div>
    <div class="tl-row"><span class="mono">120 ms</span> wheel fades in 90 ms</div>
    <div class="tl-row"><span class="mono">250 ms</span> hover chip, preview the result</div>
    <div class="tl-row"><span class="mono">release</span> action runs, ring becomes a pill</div>
    <div class="tl-row"><span class="mono">3 dtk</span> ⌘Z still undoes</div>
  </div>

  <div class="foot">Fitts: chip di orbit punya target tak terbatas ke arah luar.
  Menu dropdown butuh presisi di dalam list sempit. Ini sebabnya pointer-first lebih cepat
  from keyboard-first for actions that need no typing.</div>
</div>

<style>
.grid-bg{{position:absolute;inset:0;background-image:
  linear-gradient(#ffffff06 1px,transparent 1px),
  linear-gradient(90deg,#ffffff06 1px,transparent 1px);
  background-size:40px 40px;mask-image:radial-gradient(700px 700px at 420px 440px,#000,transparent 78%)}}
.ttl{{font-size:26px;font-weight:600;letter-spacing:-.02em}}
.chipfocus{{position:absolute;width:118px;height:78px;border-radius:18px;
  background:#22312f;border:1px solid {T['accent']};display:flex;flex-direction:column;
  align-items:center;justify-content:center;gap:6px;box-shadow:0 18px 44px #000a,
  0 0 0 7px rgba(107,201,186,.09)}}
.chipfocus .lb{{font-size:10.5px;color:#dbe8e5}}
.chipg{{position:absolute;width:88px;height:54px;margin-left:-44px;margin-top:-27px;
  border-radius:14px;background:{T['panel2']};border:1px solid {T['line']};
  display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;
  color:{T['muted']};font-size:9.5px}}
.cl{{position:absolute;width:19px;height:19px;border-radius:50%;background:{T['accent']};
  color:#0d1413;font-size:10.5px;font-weight:700;display:flex;align-items:center;
  justify-content:center}}
.spec{{position:absolute;left:762px;top:56px;width:456px}}
.srow{{display:flex;gap:14px;padding:13px 0;border-bottom:1px solid {T['line']}}}
.srow b{{width:19px;height:19px;flex:none;border-radius:50%;background:{T['accent']};color:#0d1413;
  font-size:10.5px;display:flex;align-items:center;justify-content:center;margin-top:2px}}
.srow p{{font-size:13.5px;font-weight:600;margin-bottom:4px}}
.srow span{{font-size:11.5px;color:{T['muted']};line-height:1.5;display:block}}
.tl{{margin-top:20px;background:{T['panel']};border:1px solid {T['line']};
  border-radius:14px;padding:8px 16px}}
.tl-row{{display:flex;gap:16px;font-size:11.5px;color:#c3c9d1;padding:7px 0;
  border-bottom:1px solid #232830}}
.tl-row:last-child{{border-bottom:none}}
.tl-row .mono{{width:58px;color:{T['dim']};font-size:10.5px}}
.foot{{margin-top:20px;font-size:11.5px;line-height:1.65;color:{T['muted']}}}
</style>"""


# ---------------------------------------------------------------- screen 3
def screen_all():
    groups = [
        ("Teks", [("lang", "Benerin"), ("copy", "Copy plain"), ("tr", "Terjemah"), ("tick", "Jadi tiket")]),
        ("Data", [("table", "Tabel → TSV"), ("brace", "JSON rapi"), ("swap", "Satuan")]),
        ("Dev", [("hash", "Hash"), ("brace", "Base64"), ("scan", "Regex test")]),
        ("Gambar", [("scan", "OCR teks"), ("drop", "Ambil warna"), ("img", "Perkecil")]),
        ("File", [("swap", "Convert"), ("file", "Batch rename"), ("file", "Copy path")]),
        ("Terminal", [("term", "Command terakhir"), ("term", "Jelaskan error")]),
        ("Tangkap", [("scan", "Area → PNG"), ("img", "Beautify")]),
        ("Sistem", [("copy", "Riwayat clipboard"), ("gear", "Preferensi")]),
    ]
    cards = ""
    slots = [(0, 0), (1, 0), (2, 0), (0, 1), (2, 1), (0, 2), (1, 2), (2, 2)]
    for (name, items), (col, row) in zip(groups, slots):
        x, y = 40 + col * 400, 146 + row * 200
        ch = "".join(
            f'<div class="mc"><span class="ic">{svg(k, 17)}</span><span>{lb}</span></div>'
            for k, lb in items)
        cards += (f'<div class="g" style="left:{x}px;top:{y}px"><div class="gh">'
                  f'<span>{name}</span><i class="mono">{len(items)}</i></div>'
                  f'<div class="mrow">{ch}</div></div>')
    return HEAD + f"""
<div class="wall"></div>
<div class="dim-bg"></div>
<div class="k" style="position:absolute;left:40px;top:44px">mode jelajah · hover lubang centre 200 ms</div>
<div class="ttl" style="position:absolute;left:40px;top:66px">Every tool, still without typing</div>
<div class="sub" style="position:absolute;left:40px;top:102px">
The normal wheel only shows 3-5 relevant tools. This is the front page when you need the rest.</div>
{cards}
<div class="center">
  <div class="cdot">{svg("grid", 18, T['accent'])}</div>
  <span>semua</span>
</div>
<style>
.dim-bg{{position:absolute;inset:0;background:radial-gradient(600px 400px at 640px 700px,#0b0e1210,transparent)}}
.ttl{{font-size:25px;font-weight:600;letter-spacing:-.02em}}
.sub{{font-size:12px;color:{T['muted']}}}
.g{{position:absolute;width:368px;height:190px;background:{T['panel']};
  border:1px solid {T['line']};border-radius:16px;padding:15px 16px}}
.g.hot{{border-color:{T['accent']}}}
.gh{{display:flex;justify-content:space-between;align-items:center;margin-bottom:13px}}
.gh span{{font-size:12px;font-weight:600;letter-spacing:.02em;color:#d5dae2}}
.gh i{{font-size:10px;color:{T['dim']};font-style:normal}}
.mrow{{display:flex;flex-wrap:wrap;gap:8px}}
.mc{{display:flex;align-items:center;gap:7px;background:{T['panel2']};
  border:1px solid {T['line']};border-radius:10px;padding:8px 11px;font-size:11px;
  color:#c6ccd4}}
.mc .ic{{display:flex;color:{T['accent']};opacity:.85}}
.center{{position:absolute;left:640px;top:441px;transform:translate(-50%,-50%);
  width:86px;height:86px;border-radius:50%;background:#1c2a29;border:1px solid {T['accent']};
  display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;
  box-shadow:0 0 0 10px #6bc9ba0f, 0 20px 50px #000a}}
.center span{{font-size:9.5px;color:{T['accent']};letter-spacing:.08em}}
.cdot{{display:flex}}
</style>"""


# ---------------------------------------------------------------- screen 4
def screen_capture():
    rows = [("Area", "Target", "Aktual", "Gap"),
            ("Jakarta", "1.240", "1.198", "−3,4%"),
            ("Bandung", "860", "902", "+4,9%"),
            ("Surabaya", "740", "705", "−4,7%"),
            ("Medan", "512", "548", "+7,0%")]
    tr = ""
    for i, r in enumerate(rows):
        cls = "th" if i == 0 else ""
        tr += f'<tr class="{cls}">' + "".join(f"<td>{c}</td>" for c in r) + "</tr>"
    return HEAD + f"""
<div class="wall"></div>
<div class="win" style="left:56px;top:80px;width:600px;height:470px">
  <div class="bar"><i></i><i></i><i></i><span class="mono">#ops-report</span></div>
  <div class="cbody">
    <div class="msg"><b>Rina</b><span class="tstamp mono">09:41</span>
      <p>ini rekap minggu lalu, tolong masukin ya</p>
      <div class="shotwrap">
        <div class="shot"><table>{tr}</table></div>
        <div class="marquee">
          <i class="h tl"></i><i class="h tr"></i><i class="h bl"></i><i class="h br"></i>
          <span class="size mono">392 × 196</span>
        </div>
      </div>
    </div>
    <div class="msg me"><b>Lo</b><p>oke, 5 menit</p></div>
  </div>
</div>

<div class="pv" style="left:700px;top:150px;width:508px">
  <div class="pvh"><span class="tag">PREVIEW · 5 × 4</span>
    <span class="ptabs"><b class="act">TSV</b><b>CSV</b><b>MD</b></span></div>
  <pre class="pvcode mono">Area&#9;Target&#9;Aktual&#9;Gap
Jakarta&#9;1.240&#9;1.198&#9;−3,4%
Bandung&#9;860&#9;902&#9;+4,9%
Surabaya&#9;740&#9;705&#9;−4,7%
Medan&#9;512&#9;548&#9;+7,0%</pre>
  <div class="pvf"><span class="mono">↵ salin · ⇥ tempel ke Excel · esc batal</span>
    <span class="conf mono">akurasi 100%</span></div>
</div>

<div class="hintbar mono">⌥ + drag · release to capture. No new window, no upload.</div>

<style>
.win{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:14px;overflow:hidden;box-shadow:0 26px 64px #0008}}
.bar{{height:34px;display:flex;align-items:center;gap:7px;padding:0 14px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.bar i{{width:10px;height:10px;border-radius:50%;background:#3a4048}}
.bar span{{margin-left:10px;font-size:11px;color:{T['dim']}}}
.cbody{{padding:20px 22px}}
.msg{{margin-bottom:20px;font-size:13px;color:#c9ced7}}
.msg b{{font-weight:600;color:#e6e9ee}}
.tstamp{{font-size:10px;color:{T['dim']};margin-left:8px}}
.msg p{{margin-top:5px;line-height:1.5}}
.msg.me p{{color:{T['muted']}}}
.shot{{margin-top:11px;background:#151a20;border:1px solid {T['line']};border-radius:10px;
  padding:12px;width:420px}}
.shot table{{width:100%;border-collapse:collapse;font-size:11.5px}}
.shot td{{padding:7px 9px;border-bottom:1px solid #232a33;color:#c2c8d0}}
.shot tr.th td{{color:{T['muted']};font-size:10px;letter-spacing:.1em;text-transform:uppercase}}
.shot tr:last-child td{{border-bottom:none}}
.shotwrap{{position:relative;width:420px}}
.shot{{position:relative}}
.marquee{{position:absolute;inset:-1px;border:1.5px solid {T['accent']};
  border-radius:11px;background:#6bc9ba0e;box-shadow:0 0 0 9999px #0b0e1228}}
.marquee .h{{position:absolute;width:9px;height:9px;background:{T['accent']};
  border-radius:50%;border:2px solid #0e1216}}
.tl{{left:-5px;top:-5px}}.tr{{right:-5px;top:-5px}}
.bl{{left:-5px;bottom:-5px}}.br{{right:-5px;bottom:-5px}}
.size{{position:absolute;right:0;bottom:-22px;font-size:10px;color:{T['accent']}}}
.pv{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:16px;overflow:hidden;box-shadow:0 30px 70px #000a}}
.pvh{{display:flex;justify-content:space-between;align-items:center;padding:13px 16px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.tag{{font-size:10px;letter-spacing:.12em;color:{T['accent']}}}
.ptabs{{display:flex;gap:4px}}
.ptabs b{{font-size:10px;font-weight:500;color:{T['dim']};padding:4px 9px;border-radius:7px;
  border:1px solid transparent}}
.ptabs b.act{{color:#0d1413;background:{T['accent']};font-weight:600}}
.pvcode{{font-size:11.5px;line-height:1.85;color:#cfd6de;padding:16px;white-space:pre;
  tab-size:8}}
.pvf{{display:flex;justify-content:space-between;padding:11px 16px;
  border-top:1px solid {T['line']};font-size:10.5px;color:{T['dim']}}}
.conf{{color:{T['add']}}}
.hintbar{{position:absolute;left:56px;top:588px;font-size:11.5px;color:{T['dim']}}}
</style>"""


# ---------------------------------------------------------------- screen 5
def screen_apply():
    return HEAD + f"""
<div class="wall"></div>
<div class="win" style="left:96px;top:96px;width:700px;height:300px">
  <div class="bar"><i></i><i></i><i></i><span class="mono">Balas ke Pak Budi</span></div>
  <div class="cbody">
    <p class="t">Selamat pagi Pak,</p>
    <p class="t">terkait <em class="fix">analisa</em> yang kami kirim kemarin,
    mohon dikoreksi jika ada <em class="fix2">dimana</em> bagian yang kurang tepat.</p>
  </div>
</div>

<div class="ptr" style="left:404px;top:238px">
  <svg width="15" height="20" viewBox="0 0 15 20"><path d="M1 1l12 8.4-5.1.9 2.9 5.6-2.2 1.1-2.8-5.7L1 16.4z"
   fill="#fff" stroke="#0b0d10" stroke-width="1.1"/></svg>
</div>

<div class="bub" style="left:420px;top:250px">
  <div class="bh"><span class="tag">2 koreksi</span><span class="mono src">LanguageTool lokal</span></div>
  <div class="bl"><span class="del">analisa</span><span class="arr">→</span><span class="add">analisis</span></div>
  <div class="bl"><span class="del">jika ada dimana</span><span class="arr">→</span><span class="add">jika ada bagian</span></div>
  <div class="bf"><span class="mono">↵ terapkan semua</span><span class="mono">1 · 2 pilih satu</span></div>
</div>

<div class="pill" style="left:96px;top:432px">
  <span class="dot"></span><span class="mono">Diterapkan · 2 koreksi</span>
  <span class="mono undo">⌘Z undo 3s</span>
</div>

<div class="fail" style="left:806px;top:96px;width:400px">
  <div class="fh">Kalau tulis-balik gagal</div>
  <p>Electron apps and web views often refuse the Accessibility API. Do not say "failed", say what to do next.</p>
  <div class="fbody mono">teks sudah di clipboard<br>press ⌘V di kolom</div>
  <div class="ff">A plan B that always works. The demo never dies in front of a judge.</div>
</div>

<style>
.win{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:14px;overflow:hidden;box-shadow:0 26px 64px #0008}}
.bar{{height:34px;display:flex;align-items:center;gap:7px;padding:0 14px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.bar i{{width:10px;height:10px;border-radius:50%;background:#3a4048}}
.bar span{{margin-left:10px;font-size:11px;color:{T['dim']}}}
.cbody{{padding:28px 34px}}
.t{{font-size:14.5px;line-height:1.9;color:#c9ced7;margin-bottom:14px;max-width:560px}}
em.fix{{font-style:normal;color:{T['del']};text-decoration:underline wavy #db8c7c;
  text-underline-offset:3px}}
em.fix2{{font-style:normal;background:#db8c7c14;border-radius:3px}}
.ptr{{position:absolute;filter:drop-shadow(0 3px 6px #0009)}}
.bub{{position:absolute;width:330px;background:{T['panel']};border:1px solid {T['line']};
  border-radius:14px;overflow:hidden;box-shadow:0 24px 60px #000a}}
.bh{{display:flex;justify-content:space-between;align-items:center;padding:11px 14px;
  border-bottom:1px solid {T['line']};background:{T['panel2']}}}
.tag{{font-size:10px;letter-spacing:.12em;color:{T['accent']}}}
.src{{font-size:9.5px;color:{T['dim']}}}
.bl{{display:flex;align-items:center;gap:8px;font-size:13px;padding:11px 14px 0}}
.del{{color:{T['del']};text-decoration:line-through;text-decoration-color:#db8c7c88}}
.add{{color:{T['add']}}}
.arr{{color:{T['dim']};font-size:11px}}
.bf{{display:flex;justify-content:space-between;padding:13px 14px;margin-top:9px;
  border-top:1px solid {T['line']};font-size:10px;color:{T['dim']}}}
.pill{{position:absolute;display:flex;align-items:center;gap:9px;background:#1d2a2b;
  border:1px solid #3b5c56;border-radius:999px;padding:9px 16px;font-size:11px;color:#d6e4e1}}
.dot{{width:7px;height:7px;border-radius:50%;background:{T['add']}}}
.undo{{color:{T['dim']};margin-left:6px}}
.fail{{position:absolute;background:{T['panel']};border:1px solid {T['line']};
  border-radius:16px;padding:20px 22px}}
.fh{{font-size:13px;font-weight:600;margin-bottom:9px}}
.fail p{{font-size:11.5px;line-height:1.6;color:{T['muted']}}}
.fbody{{margin:14px 0;padding:12px;border-radius:10px;background:{T['panel2']};
  border:1px solid {T['line']};font-size:11px;color:#cfd6de;line-height:1.7}}
.ff{{font-size:11px;line-height:1.6;color:{T['dim']}}}
</style>"""


files = {
    "01-context-ring": screen_ring(),
    "02-anatomy": screen_anatomy(),
    "03-all-tools": screen_all(),
    "04-capture-table": screen_capture(),
    "05-apply-diff": screen_apply(),
}
for name, html in files.items():
    (OUT / f"{name}.html").write_text(html)
print("html:", len(files))
