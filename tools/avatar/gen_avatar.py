#!/usr/bin/env python3
"""Avatar profil buatan sendiri (0.88.0): digambar dari bentuk dasar SVG, tanpa aset luar.

Pakai:  python3 tools/avatar/gen_avatar.py     (butuh inkscape) -> client/assets/avatars/<id>.png (256x256)

Mengganti satu avatar dengan gambar sendiri: timpa client/assets/avatars/<id>.png dengan gambar persegi 256x256
(jangan jalankan skrip ini lagi sesudahnya; ia menulis ulang semuanya). Menambah avatar baru: tambah berkas PNG,
lalu daftarkan ID-nya di internal/game/avatar.go dan client/launcher/scripts/pengaturan/avatar.gd.
"""
import pathlib
import subprocess
import tempfile

OUT = pathlib.Path(__file__).resolve().parents[2] / "client/assets/avatars"
INK = "#2b2433"


def circle(x, y, r, fill, extra=""):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" {extra}/>'


def ell(x, y, rx, ry, fill, extra=""):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" {extra}/>'


def path(d, fill="none", stroke="none", w=0, extra=""):
    return (f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" '
            f'stroke-linecap="round" stroke-linejoin="round" {extra}/>')


def rect(x, y, w, h, fill, r=0):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"/>'


def eyes(y=134, dx=25, r=9, col=INK):
    out = ""
    for x in (128 - dx, 128 + dx):
        out += circle(x, y, r, col) + circle(x + 3, y - 3, r * 0.36, "#fff")
    return out


def smile(y=158, w=17, col=INK):
    return path(f"M{128 - w} {y} Q128 {y + 17} {128 + w} {y}", stroke=col, w=5)


def cheeks(y=152, dx=40, col="#f0907a"):
    return ell(128 - dx, y, 9, 6, col, 'opacity=".55"') + ell(128 + dx, y, 9, 6, col, 'opacity=".55"')


def lashes(y=134, dx=25):
    return (path(f"M{128 - dx - 9} {y - 5} l-7 -5", stroke=INK, w=4)
            + path(f"M{128 + dx + 9} {y - 5} l7 -5", stroke=INK, w=4))


def body(col, trim):
    return (path("M38 262 Q40 200 96 194 L160 194 Q216 200 218 262 Z", fill=col)
            + path("M102 194 Q128 222 154 194", stroke=trim, w=9))


def head(skin):
    return (rect(112, 172, 32, 34, skin, 12) + circle(66, 138, 12, skin) + circle(190, 138, 12, skin)
            + ell(128, 134, 62, 60, skin))


def brows(col, y=114):
    return path(f"M92 {y} q11 -7 22 0 M142 {y} q11 -7 22 0", stroke=col, w=5)


A = {}  # id -> (warna latar atas, bawah, isi)

A["ksatria"] = ("#7fb2e8", "#3a6aa8", body("#8d99a8", "#f0c040") + head("#e9b48a")
    + path("M62 138 Q54 62 128 58 Q202 62 194 138 L180 138 Q180 104 128 104 Q76 104 76 138 Z", fill="#c3ccd6")
    + path("M62 138 L62 172 Q70 182 80 172 L78 134 Z M194 138 L194 172 Q186 182 176 172 L178 134 Z", fill="#a7b2bf")
    + path("M76 110 Q128 96 180 110", stroke="#f0c040", w=8)
    + path("M122 60 Q112 22 160 20 Q148 34 152 44 Q144 50 138 60 Z", fill="#d8443c")
    + brows("#6b4226", 120) + eyes(138) + smile(162) + cheeks(156))

A["pemanah"] = ("#a8d98a", "#4c8a48",
    path("M60 130 Q52 52 128 50 Q204 52 196 130 Q214 178 190 208 L66 208 Q42 178 60 130 Z", fill="#3f7a3e")
    + body("#356b38", "#d9b066") + head("#f3c9a2")
    + path("M66 130 Q66 74 128 72 Q190 74 190 130 Q170 108 150 90 Q120 112 66 130 Z", fill="#a4502a")
    + path("M62 126 Q58 56 128 54 Q198 56 194 126 Q184 74 128 72 Q72 74 62 126 Z", fill="#4f9150")
    + path("M176 66 Q206 30 222 34 Q218 62 188 84 Z", fill="#f2e6c8") + path("M180 78 L216 40", stroke="#c9b27e", w=3)
    + eyes() + lashes() + smile() + cheeks())

A["penyihir"] = ("#8f86d9", "#41378a", body("#4a3fa0", "#f0c040") + head("#eebf97")
    + path("M72 146 Q74 236 128 244 Q182 236 184 146 Q170 170 150 160 Q128 150 106 160 Q86 170 72 146 Z", fill="#f1f1f5")
    + path("M108 170 Q128 184 148 170", stroke=INK, w=5)
    + path("M38 104 Q128 74 218 104 Q222 116 206 116 Q128 92 50 116 Q34 116 38 104 Z", fill="#352c78")
    + path("M66 98 Q104 78 116 20 Q124 4 150 16 Q136 26 146 44 Q162 82 190 98 Q128 80 66 98 Z", fill="#5145ad")
    + path("M70 94 Q128 76 186 94", stroke="#f0c040", w=8)
    + path("M126 42 l4 9 10 1 -8 7 3 10 -9 -5 -9 5 3 -10 -8 -7 10 -1 Z", fill="#ffd95a")
    + brows("#d7d7e0", 118) + eyes(136) + cheeks(152))

A["putri"] = ("#f7b3cf", "#c25c94",
    path("M58 128 Q54 58 128 56 Q202 58 198 128 Q208 190 200 226 L56 226 Q48 190 58 128 Z", fill="#3b2a2a")
    + body("#d85a98", "#ffe08a") + head("#c98a5e")
    + path("M66 134 Q62 74 128 72 Q194 74 190 134 Q180 100 128 98 Q76 100 66 134 Z", fill="#4a3434")
    + path("M82 82 L78 44 L104 64 L128 34 L152 64 L178 44 L174 82 Q128 66 82 82 Z", fill="#ffd04a", stroke="#d99a1e", w=4)
    + circle(128, 58, 7, "#e8487a") + circle(98, 68, 5, "#5cc4e8") + circle(158, 68, 5, "#5cc4e8")
    + eyes() + lashes() + smile() + cheeks(col="#e0605a"))

A["sopir_cargo"] = ("#ffcf7a", "#e08a2e", body("#2f6f9e", "#ffffff")
    + path("M84 200 L84 256 M172 200 L172 256", stroke="#1f4f74", w=14) + head("#d9a074")
    + path("M66 126 Q68 100 80 96 L176 96 Q188 100 190 126 Q182 116 176 112 L80 112 Q74 116 66 126 Z", fill="#33231c")
    + path("M64 104 Q62 48 128 46 Q194 48 192 104 Z", fill="#d8443c")
    + path("M56 104 Q128 86 200 104 Q214 118 198 120 Q128 104 58 120 Q42 118 56 104 Z", fill="#a82e2a")
    + rect(100, 62, 56, 28, "#fff", 8)
    + path("M107 82 L107 74 L117 74 L121 68 L131 68 L133 75 L149 75 L149 82 Z", fill="#2f6f9e")
    + circle(115, 83, 4.5, INK) + circle(141, 83, 4.5, INK)
    + eyes(138) + smile(164) + cheeks(156) + path("M108 155 Q118 148 128 154 Q138 148 148 155", stroke="#33231c", w=6))

A["penjelajah"] = ("#bfe3c4", "#5a9a86", body("#c79a5b", "#d8443c")
    + path("M104 196 L128 224 L152 196 Z", fill="#d8443c")
    + path("M56 150 Q40 200 66 214 Q82 200 74 150 Z M200 150 Q216 200 190 214 Q174 200 182 150 Z", fill="#2f2420")
    + circle(64, 196, 6, "#ffd04a") + circle(192, 196, 6, "#ffd04a") + head("#a9714a")
    + path("M66 132 Q66 84 128 82 Q190 84 190 132 Q176 106 128 104 Q80 106 66 132 Z", fill="#2f2420")
    + path("M28 102 Q128 66 228 102 Q230 114 214 114 Q128 88 42 114 Q26 114 28 102 Z", fill="#8a5f34")
    + path("M72 90 Q72 38 128 40 Q184 38 184 90 Q128 74 72 90 Z", fill="#a97843")
    + path("M72 88 Q128 72 184 88", stroke="#5b3b1e", w=9)
    + eyes(138) + lashes(138) + smile(161) + cheeks(156, col="#d8604a"))

A["astronot"] = ("#4a5a9a", "#1d2450", circle(44, 54, 3, "#fff") + circle(206, 40, 4, "#fff") + circle(222, 96, 3, "#fff")
    + circle(30, 116, 2.5, "#fff") + body("#e8ecf4", "#5cc4e8") + rect(100, 220, 56, 24, "#5cc4e8", 6)
    + circle(128, 124, 88, "#f4f6fb") + circle(128, 128, 72, "#2a3a6c")
    + rect(30, 108, 20, 40, "#ff8c42", 9) + rect(206, 108, 20, 40, "#ff8c42", 9)
    + '<g transform="translate(128 136) scale(.92) translate(-128 -134)">' + ell(128, 134, 62, 60, "#f0c39a")
    + path("M66 130 Q64 74 128 72 Q192 74 190 130 Q172 100 140 96 Q100 98 66 130 Z", fill="#5a3a22")
    + eyes() + lashes() + smile() + cheeks() + "</g>"
    + path("M76 92 Q92 68 118 62", stroke="#fff", w=8, extra='opacity=".6"'))

A["naga"] = ("#ffb37a", "#c24a3a",
    path("M40 176 Q4 128 22 84 Q48 104 60 98 Q62 132 84 150 Z M216 176 Q252 128 234 84 Q208 104 196 98 Q194 132 172 150 Z", fill="#2f8a5a")
    + body("#3fa56c", "#f6e3a0") + ell(128, 244, 40, 40, "#f6e3a0")
    + path("M86 88 Q66 60 74 32 Q100 48 108 78 Z M170 88 Q190 60 182 32 Q156 48 148 78 Z", fill="#f6e3a0")
    + path("M112 72 L128 40 L144 72 Z", fill="#e8743c")
    + ell(128, 126, 66, 58, "#4fc07e") + ell(128, 160, 52, 34, "#7fdca0")
    + ell(110, 150, 5, 7, "#2a6a48") + ell(146, 150, 5, 7, "#2a6a48")
    + "".join(circle(x, 116, 17, "#fff") + circle(x, 118, 10, INK) + circle(x + 3, 114, 4, "#fff") for x in (98, 158))
    + path("M98 170 Q128 192 158 170", stroke="#2a6a48", w=5) + path("M108 176 l5 11 6 -8 Z M148 176 l-5 11 -6 -8 Z", fill="#fff")
    + cheeks(150, 56))

A["kucing"] = ("#c9b6f0", "#7a5fc0", body("#f2a54a", "#5cc4e8")
    + circle(128, 214, 9, "#ffd04a")
    + path("M66 118 L62 40 L116 72 Z M190 118 L194 40 L140 72 Z", fill="#f2a54a")
    + path("M76 88 L74 58 L98 74 Z M180 88 L182 58 L158 74 Z", fill="#f9c9c0")
    + ell(128, 130, 72, 62, "#f7b45e")
    + path("M128 70 L128 94 M108 74 L112 94 M148 74 L144 94", stroke="#d17f2a", w=8)
    + ell(128, 158, 34, 24, "#fff3e2") + eyes(128, 32, 12)
    + path("M119 146 L137 146 L128 156 Z", fill="#e8607a")
    + path("M128 156 Q126 170 112 168 M128 156 Q130 170 144 168", stroke=INK, w=5)
    + path("M84 150 L48 144 M84 160 L50 166 M172 150 L208 144 M172 160 L206 166", stroke="#fff3e2", w=4))

A["burung_hantu"] = ("#5f7fb8", "#28406e", circle(206, 48, 20, "#ffe9a8") + circle(198, 42, 18, "#5674ac")
    + path("M52 262 Q36 140 60 96 L52 44 L98 66 Q128 56 158 66 L204 44 L196 96 Q220 140 204 262 Z", fill="#8a5f3c")
    + ell(128, 220, 48, 52, "#e8cfa0")
    + path("M104 206 q8 10 16 0 M136 206 q8 10 16 0 M120 226 q8 10 16 0", stroke="#8a5f3c", w=5)
    + circle(94, 122, 38, "#e8cfa0") + circle(162, 122, 38, "#e8cfa0")
    + "".join(circle(x, 122, 25, "#ffd04a") + circle(x, 122, 15, INK) + circle(x + 5, 116, 5, "#fff") for x in (94, 162))
    + path("M116 142 L140 142 L128 168 Z", fill="#f08a3c")
    + path("M66 86 Q94 74 120 98 M190 86 Q162 74 136 98", stroke="#5e3d24", w=9))

A["robot"] = ("#a6e3e0", "#3a8f98", body("#6d7f93", "#ffd04a") + circle(128, 232, 11, "#ff6b5a")
    + rect(110, 176, 36, 26, "#4f6075", 6) + path("M128 70 L128 40", stroke="#4f6075", w=8) + circle(128, 34, 13, "#ff6b5a")
    + rect(42, 108, 24, 46, "#ff8c42", 9) + rect(190, 108, 24, 46, "#ff8c42", 9)
    + rect(58, 68, 140, 118, "#dfe7ef", 30) + rect(74, 90, 108, 74, "#24364d", 22)
    + rect(92, 106, 20, 28, "#5df0d8", 9) + rect(144, 106, 20, 28, "#5df0d8", 9)
    + path("M106 146 Q128 160 150 146", stroke="#5df0d8", w=6))

A["rubah"] = ("#ffe3a0", "#d99a3a", body("#e8743c", "#fff3e2") + path("M100 196 Q128 262 156 196 Z", fill="#fff3e2")
    + path("M64 122 L52 38 L112 76 Z M192 122 L204 38 L144 76 Z", fill="#e8743c")
    + path("M70 84 L64 58 L88 74 Z M186 84 L192 58 L168 74 Z", fill="#3b2a2a")
    + path("M50 116 Q60 66 128 66 Q196 66 206 116 Q196 168 128 194 Q60 168 50 116 Z", fill="#f0854a")
    + path("M50 118 Q84 114 104 144 Q116 164 128 164 Q140 164 152 144 Q172 114 206 118 Q194 168 128 194 Q62 168 50 118 Z", fill="#fff3e2")
    + eyes(122, 32, 11) + ell(128, 164, 11, 8, INK) + path("M114 176 Q128 188 142 176", stroke=INK, w=4))

A["bawaan"] = ("#8a99b0", "#4a5870", path("M38 262 Q40 200 96 194 L160 194 Q216 200 218 262 Z", fill="#d5dde8")
    + ell(128, 130, 58, 60, "#e8edf4") + eyes(128, 22, 7, "#6a7890") + smile(150, 14, "#6a7890"))


def svg(top, bottom, content):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient>
<clipPath id="c"><rect width="256" height="256" rx="44"/></clipPath></defs>
<g clip-path="url(#c)"><rect width="256" height="256" fill="url(#g)"/>{content}</g></svg>'''


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for name, (top, bottom, content) in A.items():
            src = pathlib.Path(tmp) / f"{name}.svg"
            src.write_text(svg(top, bottom, content), encoding="utf-8")
            subprocess.run(["inkscape", str(src), "-o", str(OUT / f"{name}.png"), "-w", "256", "-h", "256"],
                           check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            print(name)


if __name__ == "__main__":
    main()
