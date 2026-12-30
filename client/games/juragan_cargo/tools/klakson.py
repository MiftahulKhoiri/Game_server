"""Suara klakson pilihan dan kain terpal, disintesis sendiri (numpy). Melodi telolet karangan sendiri untuk game ini.
Pakai: python3 klakson.py <folder assets/suara>"""
import os, subprocess, sys, wave
import numpy as np

OUT = sys.argv[1]
SR = 32000
rng = np.random.default_rng(11)


def simpan(n, x, vol=.7, q=4):
    x = np.asarray(x, float)
    x = x / (np.abs(x).max() + 1e-9) * vol
    p = f"/tmp/jc_{n}.wav"
    with wave.open(p, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", p, "-c:a", "libvorbis", "-q:a", str(q), f"{OUT}/{n}.ogg"], check=True)
    os.remove(p)


def halus(x, fc):
    """Saring nada tajam supaya tidak menusuk telinga."""
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X / (1 + (f / fc) ** 4), len(x))


def corong(f, d, serang=.018, lepas=.05):
    """Satu corong angin: harmonik berkurang, sedikit napas, nada naik cepat di awal."""
    t = np.arange(int(SR * d)) / SR
    fr = f * (1 - .035 * np.exp(-t / .018)) * (1 + .003 * np.sin(2 * np.pi * 5.5 * t))
    ph = 2 * np.pi * np.cumsum(fr) / SR
    x = sum(np.sin(ph * h + h * .7) * (1 / h ** 1.15) * np.exp(-((h - 2.2) / 5.0) ** 2) for h in range(1, 13))
    x += .02 * rng.standard_normal(len(t))
    e = np.minimum(1, t / serang) * np.minimum(1, (d - t) / lepas)
    return x * np.clip(e, 0, 1)


def lagu(urut, jeda=.012):
    """urut = [(nada atau (nada, nada), detik), ...]; nada 0 = diam. Nada = setengah langkah dari C5."""
    s = []
    for n, d in urut:
        if n is None:
            s.append(np.zeros(int(SR * d))); continue
        n = n if isinstance(n, tuple) else (n,)
        s.append(sum(corong(523.25 * 2 ** (k / 12), d) for k in n))
        s.append(np.zeros(int(SR * jeda)))
    x = np.concatenate(s)
    g = np.zeros(len(x) + int(SR * .25)); g[:len(x)] = x
    for o, a in ((.07, .16), (.13, .10)):      # gema pendek luar ruang
        k = int(SR * o); g[k:k + len(x)] += x * a
    return halus(g, 4200)


# truk besar: tiga corong rendah, berulang mulus di tengah (loop seperti klakson.ogg)
d = 1.1
x = sum(corong(f, d, .05, .10) * a for f, a in ((146.8, 1), (185.0, .9), (220.0, .7)))
simpan("klakson_truk", halus(x, 2600), .72)
# telolet: tiga lagu pendek karangan sendiri
simpan("telolet_1", lagu([(0, .13), (7, .13), (4, .13), (9, .26), (None, .05), (7, .13), (4, .13), (2, .13), (0, .34)]), .62)
simpan("telolet_2", lagu([(5, .11), (9, .11), (12, .22), (9, .11), (14, .11), (12, .22), (None, .05), (10, .11), (7, .11), (9, .11), (5, .11), ((5, 9), .40)]), .60)
simpan("telolet_3", lagu([((0, 4), .20), (None, .04), ((0, 4), .10), ((2, 7), .20), (11, .10), (9, .10), ((4, 7), .22), (None, .04), (2, .10), (5, .10), (11, .10), ((0, 7), .46)]), .60)
# kain terpal ditarik (dua ragam) dan tali dikencangkan
for n, dd, cp in (("kain_1", .85, 9.0), ("kain_2", .65, 13.0)):
    L = int(SR * dd); t = np.arange(L) / SR
    b = rng.standard_normal(L)
    b = halus(b, 3200) - halus(b, 260)
    g = np.sin(np.pi * t / dd) ** .8 * (.55 + .45 * np.abs(np.sin(2 * np.pi * cp * t + 2 * np.sin(5 * t))))
    simpan(n, b * g, .5)
L = int(SR * .32); t = np.arange(L) / SR
f = 240 + 260 * t / .32
simpan("tali", np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-((t - .12) / .07) ** 2) * .5 + halus(rng.standard_normal(L), 2400) * np.exp(-((t - .13) / .08) ** 2), .42)
print("SELESAI")
