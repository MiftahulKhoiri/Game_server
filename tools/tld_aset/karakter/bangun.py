"""Bangun potongan & lapisan: python3 bangun.py [jk=m|f] [nama...]; tanpa nama = semua. Hasil sementara di KERJA/{pot,lapis}; lalu jadikan.py merakit .res."""
from lapisan import *
import time, traceback


def ambil_ao(U, bg, jauh=.09):
    return np.clip(.10 + 1.05 * ao(bg, [U.badan], jauh=jauh, n=20), 0, 1)


def simpan_pot(jk, nama, bg, tris, lod):
    for x in ("asal", "dari"): setattr(bg, x, None)
    k_ = [i for i, f in enumerate(bg.f) if len(set(f)) == len(f)]          # pipih_buang: muka tanpa luas hanya dipakai pelukis
    if len(k_) < len(bg.f): bg.c = [bg.c[i] for i in k_] if bg.c is not None else None; bg.f, bg.uv = [bg.f[i] for i in k_], [bg.uv[i] for i in k_]
    q0 = kurangi(bg, tris, False) if tris else bg
    q1 = kurangi(bg, lod, False) if lod else None
    os.makedirs(f"{KERJA}/pot/{jk}", exist_ok=True)
    def isi(q): return dict(v=q.v, f=q.f, uv=q.uv, w=q.w, morf={m: d for m, d in q.morf.items() if m.startswith("tubuh")})
    pickle.dump([isi(q0), isi(q1) if q1 else None], open(f"{KERJA}/pot/{jk}/{nama}.pkl", "wb"))
    return q0.nsegi(), q1.nsegi() if q1 else 0


def tulis_lapis(n, K_):
    A, N, O = K_.hasil(); os.makedirs(KERJA + "/lapis", exist_ok=True)
    for t, x in (("a", A), ("n", N), ("o", O)): Image.fromarray((np.clip(x, 0, 1) * 255 + .5).astype("u1")).save(f"{KERJA}/lapis/{n}_{t}.png")


if __name__ == "__main__":
    jks = [a[3:] for a in sys.argv[1:] if a.startswith("jk=")] or ["mf"]; mau = [a for a in sys.argv[1:] if "=" not in a]
    M = badan("m")
    for jk in jks[0]:
        b = M if jk == "m" else badan(jk); U = Ukur(b)
        sumber = {}
        for n, (f, tris, lod, j_) in POT.items():
            lp = [q for q, v in LAPIS.items() if v[1] == n]
            if mau and n not in mau and not (set(lp) & set(mau)): continue
            try:
                t = time.time(); bg = f(U); a = ambil_ao(U, bg)
                for q in lp:
                    if jk == "m" and (not mau or n in mau or q in mau):
                        K_ = Kanvas(bg, 1024, a); LAPIS[q][0](K_, getattr(bg, "petak", None), U); tulis_lapis(q, K_)
                for kc, isi in KECIL.items():
                    if n in isi and jk == "m":
                        K_ = Kanvas(bg, 1024, a); KECIL_F.get(n, lambda K_, pt, U: bahan(K_, pt))(K_, bg.petak, U); tulis_lapis("_" + n, K_)
                    if n in isi:
                        i = isi.index(n); bg.uv = [[(x * .5 + .5 * (i % 2), y * .5 + .5 * (1 - i // 2)) for x, y in p] for p in bg.uv]
                print(jk, n, bg.nsegi(), "->", simpan_pot(jk, n, bg, tris, lod), "%.1fs" % (time.time() - t), flush=True)
            except Exception: print('GAGAL', jk, n); traceback.print_exc(limit=-3)
        for n, (f, isi, j_) in KELOMPOK.items():
            if mau and n not in mau or (j_ == "m" and jk == "f" and False): continue
            try:
                t = time.time(); P = f(U); bagian = [x[3].split("/")[0] for x in P.isi]; bg, pt = P.susun(tata=TATA, kunci=n); a = ambil_ao(U, bg, .06)
                if jk == "m": K_ = Kanvas(bg, 1024, a); LAPIS[n][0](K_, pt, U); tulis_lapis(n, K_)
                for x in isi:
                    g = gabung(*[q[0] for q, z in zip(P.isi, bagian) if z == x]); print(jk, x, g.nsegi(), simpan_pot(jk, x, g, min(g.nsegi(), {"sayap_malaikat": 2600, "perisai_legenda": 700}.get(x, 1300)), max(120, g.nsegi() // 4)), end="; ")
                print("%.1fs" % (time.time() - t), flush=True)
            except Exception: print('GAGAL', jk, n); traceback.print_exc(limit=-3)
    for kc, isi in KECIL.items():
        if all(x is None or os.path.exists(f"{KERJA}/lapis/_{x}_a.png") for x in isi):
            for t in "ano":
                im = Image.new("RGBA" if t == "a" else "RGB", (1024, 1024), (128, 128, 128, 0) if t == "a" else ((128, 128, 255) if t == "n" else (255, 200, 0)))
                for i, x in enumerate(isi):
                    if x: im.paste(Image.open(f"{KERJA}/lapis/_{x}_{t}.png").resize((512, 512), Image.LANCZOS), (512 * (i % 2), 512 * (i // 2)))
                im.save(f"{KERJA}/lapis/{kc}_{t}.png")
    json.dump(TATA, open(TATA_F, "w"))
