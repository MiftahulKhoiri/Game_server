"""Semua suara Juragan Cargo disintesis sendiri (numpy). Pakai: python3 suara.py <folder assets/suara>"""
import os
import subprocess
import sys
import wave

import numpy as np

OUT = sys.argv[1]
SR = 32000
rng = np.random.default_rng(4)


def simpan(n, x, vol=.8, q=4):
    x = np.asarray(x, float)
    x = x / (np.abs(x).max() + 1e-9) * vol
    p = f"/tmp/jc_{n}.wav"
    with wave.open(p, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", p, "-c:a", "libvorbis", "-q:a", str(q), f"{OUT}/{n}.ogg"], check=True)
    os.remove(p)


def bising(n, lo, hi, tilt=0.0):
    """Derau pita yang mulus berulang (dibuat di ranah frekuensi)."""
    f = np.fft.rfftfreq(n, 1 / SR)
    a = ((f > lo) & (f < hi)).astype(float)
    a *= np.maximum(f, 20.0) ** tilt
    s = a * np.exp(2j * np.pi * rng.random(len(f)))
    x = np.fft.irfft(s, n)
    return x / np.abs(x).max()


def mesin(n, rpm, kasar, dur=2.0):
    """Mesin 4 silinder: denyut ledakan + harmonik + desis, panjang kelipatan siklus supaya berulang mulus."""
    siklus = 120.0 / rpm                       # dua putaran
    k = max(1, round(dur / siklus))
    N = int(k * siklus * SR)
    t = np.arange(N) / N * k                    # dalam siklus
    x = np.zeros(N)
    amp = [1.0, .93, 1.05, .97]
    for c in range(4):
        ph = (t - c / 4) % 1.0
        x += amp[c] * np.exp(-ph * 26) * np.sin(2 * np.pi * ph * (7.0 + kasar * 3))
        x += .45 * amp[c] * np.exp(-ph * 60) * np.sin(2 * np.pi * ph * 23)
    for h, a in ((1, .10), (2, .34), (4, .50), (6, .20), (8, .18), (12, .10), (16, .06)):
        x += a * np.sin(2 * np.pi * t * h + h)
    denyut = .5 + .5 * np.cos(2 * np.pi * t * 4)
    x += bising(N, 300, 5200, -.5) * (.10 + .30 * kasar) * (.4 + denyut)
    x = np.tanh(x * 1.1)
    simpan(n, x, .8, 5)


mesin("mesin_rendah", 850, .25)
mesin("mesin_sedang", 2000, .55)
mesin("mesin_tinggi", 3600, .9)

N = SR * 3
simpan("ban_jalan", bising(N, 60, 1600, -.75) * (1 + .15 * np.sin(2 * np.pi * np.arange(N) / N * 9)), .7)
k = np.arange(N) / N
decit = sum(np.sin(2 * np.pi * (f * 3) * k + 2.2 * np.sin(2 * np.pi * 15 * k + f)) * a for f, a in ((780, 1), (1130, .6), (1560, .35)))
simpan("ban_selip", decit * .5 + bising(N, 900, 5200, -.3) * 1.1, .6)
h = bising(N, 700, 11000, -.35)
tetes = np.zeros(N)
for _ in range(900):
    i = rng.integers(0, N)
    L = rng.integers(60, 240)
    e = np.exp(-np.arange(L) / (L / 5)) * np.sin(np.arange(L) * rng.uniform(.3, .9)) * rng.uniform(.1, .5)
    tetes[(i + np.arange(L)) % N] += e
simpan("hujan", h * .7 + tetes * .5, .7)
simpan("angin", bising(N, 80, 700, -.9), .6)

# klakson dua nada
L = int(SR * .9)
t = np.arange(L) / SR
x = sum(np.sign(np.sin(2 * np.pi * f * t)) * .22 + np.sin(2 * np.pi * f * t) + .5 * np.sin(4 * np.pi * f * t) for f in (392, 494))
simpan("klakson", x * np.minimum(1, t / .02) * np.minimum(1, (t[-1] - t) / .06), .75)
L = int(SR * .05)
t = np.arange(L) / SR
simpan("sein", np.exp(-t * 130) * np.sin(2 * np.pi * 2100 * t) + .4 * np.exp(-t * 200) * rng.standard_normal(L), .6)
simpan("klik", np.exp(-t * 90) * np.sin(2 * np.pi * 900 * t), .5)
L = int(SR * .5)
t = np.arange(L) / SR
simpan("benturan", np.exp(-t * 14) * np.sin(2 * np.pi * 75 * t * (1 - .4 * t)) + .7 * np.exp(-t * 22) * rng.standard_normal(L), .85)
L = int(SR * .28)
t = np.arange(L) / SR
simpan("taruh", np.exp(-t * 24) * np.sin(2 * np.pi * 130 * t) + .35 * np.exp(-t * 40) * rng.standard_normal(L), .7)


def nada(fs, d=.13, ek=.5):
    L = int(SR * (len(fs) * d + ek))
    x = np.zeros(L)
    for i, f in enumerate(fs):
        o = int(i * d * SR)
        t = np.arange(L - o) / SR
        x[o:] += np.exp(-t * 6) * (np.sin(2 * np.pi * f * t) + .35 * np.sin(4 * np.pi * f * t) + .15 * np.sin(6 * np.pi * f * t))
    return x


simpan("uang", nada([1046, 1318, 1568, 2093], .08, .5), .6)
simpan("berhasil", nada([523, 659, 784, 1046], .13, .7), .6)
simpan("gagal", nada([392, 330], .2, .5), .5)

# suara hewan sintetis: lenguh sapi, embik kambing, kotek ayam
def vokal(d, f0, f1, forman, getar=0.0, laju=0.0, desis=.05):
    L = int(SR * d)
    t = np.arange(L) / SR
    u = t / d
    f = f0 + (f1 - f0) * np.sin(np.pi * u) + getar * np.sin(2 * np.pi * laju * t)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.zeros(L)
    for h in range(1, 28):
        fh = f.mean() * h
        g = sum(a * np.exp(-((fh - c) / w) ** 2) for c, w, a in forman)
        x += np.sin(ph * h) * g
    x += rng.standard_normal(L) * desis * np.abs(x).max()
    return x * np.clip(u / .12, 0, 1) * np.clip((1 - u) / .25, 0, 1)


simpan("sapi", vokal(1.5, 105, 175, ((260, 150, 1), (700, 220, .55), (1500, 400, .15))), .7)
simpan("kambing", vokal(.8, 330, 390, ((700, 260, 1), (1500, 380, .7), (2700, 500, .3)), 45, 8.5), .6)
simpan("ayam", np.concatenate([vokal(.09, 480, 640, ((900, 350, 1), (2100, 600, .6)), 0, 0, .12) if i % 2 == 0 else np.zeros(int(SR * .10)) for i in range(7)] + [vokal(.28, 560, 900, ((1000, 400, 1), (2300, 600, .7)), 0, 0, .1)]), .5)

simpan("kucing", vokal(.62, 520, 760, ((900, 300, 1), (1900, 500, .6), (3100, 700, .25)), 12, 6, .03), .5)
simpan("camar", np.concatenate([np.concatenate([vokal(.24, 1050, 1500 - i * 90, ((1500, 500, 1), (3000, 900, .5)), 0, 0, .08), np.zeros(int(SR * .10))]) for i in range(4)]), .45)
N = SR * 9
k = np.arange(N) / N
gulung = .25 + .75 * np.clip(np.sin(2 * np.pi * k * 2), 0, 1) ** 1.6 * .8 + .35 * np.clip(np.sin(2 * np.pi * k * 3 + 1.4), 0, 1) ** 3
simpan("ombak", bising(N, 90, 2600, -.75) * gulung + bising(N, 1500, 8000, -.5) * np.clip(gulung - .5, 0, 1) * .5, .6, 3)
N = SR * 8
x = bising(N, 50, 900, -.95) * .9
for f0, o, d in ((392, .6, .22), (349, 2.9, .30), (440, 5.4, .16), (311, 6.6, .24)):
    L = int(SR * d)
    t = np.arange(L) / SR
    x[int(o * SR):int(o * SR) + L] += (np.sin(2 * np.pi * f0 * t) + .5 * np.sin(2 * np.pi * f0 * 1.26 * t)) * np.sin(np.pi * np.arange(L) / L) * .10
simpan("ramai", x, .5, 3)

# burung siang & jangkrik malam (berulang mulus)
N = SR * 8
x = np.zeros(N)
for _ in range(26):
    o = rng.integers(0, N)
    f0 = rng.uniform(2300, 4600)
    for j in range(rng.integers(2, 6)):
        L = int(SR * rng.uniform(.05, .12))
        t = np.arange(L) / SR
        s = np.sin(2 * np.pi * (f0 * t + rng.uniform(-9000, 9000) * t * t)) * np.sin(np.pi * np.arange(L) / L) ** 2
        x[(o + j * int(SR * .15) + np.arange(L)) % N] += s * rng.uniform(.2, 1)
simpan("siang", x + bising(N, 200, 1500, -.8) * .12, .4, 3)
t = np.arange(N) / SR
x = sum(np.sin(2 * np.pi * f * t) * np.clip(np.sin(2 * np.pi * r * t), 0, 1) ** 2 * np.clip(np.sin(2 * np.pi * g * t + f), 0, 1) for f, r, g in ((4200, 31, .5), (4700, 27, .375), (3900, 35, .625)))
simpan("malam", x + bising(N, 100, 900, -.8) * .15, .35, 3)
print(sorted(os.listdir(OUT)), sum(os.path.getsize(f"{OUT}/{f}") for f in os.listdir(OUT) if f.endswith("ogg")) // 1024, "KB")
