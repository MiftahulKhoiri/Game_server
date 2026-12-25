"""Hasil sementara (pkl, png) -> berkas antara K/antara/*.json+bin untuk jadikan.gd, dan kisi lapisan tekstur (webp). python3 jadikan.py [data] [tekstur]"""
from inti import *
import pickle
from PIL import Image
KERJA = "/home/claude/kerja/bahan/karakter/hasil"
URUT = ["k_linen", "k_gambeson", "k_rantai", "c_kain", "c_kulit", "c_tempur", "t_kain", "rp_kain", "j_kain", "j_bintang", "sr_kulit", "st_kulit", "st_besi", "sg_kulit", "sg_besi", "sg_naga", "z_ksatria", "z_besi", "z_berat", "z_legenda", "z_kulit", "z_lamela",
        "r_kulit", "rr_kulit", "mt_kain", "mp_kain", "d_beludru", "tb_kain", "sl_kain", "bb_bulu", "kl_kulit", "jb_polos", "jb_bangsawan", "jb_bintang", "td_kain", "tt_kain", "tp", "senjata_a", "senjata_b", "senjata_c", "perisai", "helm", "topi", "aksesori", "sayap", "kecil_a", "kecil_b", "kecil_c", "bs_ksatria", "bs_penyihir", "bs_pemanah", "bs_tombak", "bs_kapak", "bs_ksatria2", "bs_ksatria3", "bs_x", "sr_besi", "bs_warga", "bs_wargi", "bs_bangsawan"]
RAMBUT = ["r_pendek", "r_pendek2", "r_pendek3", "r_lurus", "r_gelombang", "r_panjang", "r_ikal", "r_kepang", "r_kuncir", "jenggot", "kumis", "bulu", "helai"]


def sudut(q):
    """Muka poligon -> titik unik per (posisi, uv, warna) + normal, garis singgung, 4 bobot."""
    v = q["v"]; T, Ut = segitiga(q["f"], q["uv"]); Ct = segitiga(q["f"], q["c"])[1] if q.get("c") is not None else None
    N = q["n"] if q.get("n") is not None else normal(v, T); e1, e2 = v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]]; U_ = Ut * [1, -1] + [0, 1]; d1, d2 = U_[:, 1] - U_[:, 0], U_[:, 2] - U_[:, 0]
    dt = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]; bk = dt < 0; r = 1 / np.where(np.abs(dt) < 1e-14, 1e-14, dt)
    tg = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) * np.sign(r)[:, None]; bt = (e2 * d1[:, :1] - e1 * d2[:, :1]) * np.sign(r)[:, None]
    k = np.concatenate([T.reshape(-1, 1), np.round(Ut.reshape(-1, 2), 5), np.repeat(bk, 3)[:, None]] + ([np.round(Ct.reshape(-1, 4), 3)] if Ct is not None else []), 1)
    _, pt, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); n = len(pt); vi = T.reshape(-1)[pt]
    tt, bb = np.zeros((n, 3)), np.zeros((n, 3)); np.add.at(tt, inv, np.repeat(tg, 3, 0)); np.add.at(bb, inv, np.repeat(bt, 3, 0))
    nn = N[vi]; tt = u(tt - nn * (tt * nn).sum(1, keepdims=True)); tt[~np.isfinite(tt).all(1) | (np.abs(tt).sum(1) < .1)] = [1, 0, 0]
    w4 = np.where((np.cross(nn, tt) * bb).sum(1) < 0, -1.0, 1.0)      # Godot: binormal = cross(n, t) * w, arah V ke atas tekstur
    w = q["w"][vi]; o = np.argsort(-w, 1)[:, :4]; ww = np.take_along_axis(w, o, 1); ww[ww < .02] = 0; ww /= np.maximum(ww.sum(1, keepdims=True), 1e-9); o[ww == 0] = 0
    I = inv.reshape(-1, 3)[:, [0, 2, 1]]        # Godot: searah jarum jam = depan
    out = {"P": v[vi], "N": nn, "T": np.concatenate([tt, -w4[:, None]], 1), "U": Ut.reshape(-1, 2)[pt] * [1, -1] + [0, 1], "B": o, "W": ww, "I": I.ravel()}
    if Ct is not None: out["C"] = Ct.reshape(-1, 4)[pt]
    out["M"] = {m: d[vi] for m, d in (q.get("morf") or {}).items() if np.abs(d).max() > 3e-4}
    return out


def data():
    os.makedirs(K + "/antara", exist_ok=True)
    for jk in "mfab":
        blob, ix = bytearray(), {"rangka": json.load(open(f"{KERJA}/rangka_{jk}.json")), "pot": {}, "lapis": {n: i for i, n in enumerate(URUT)}, "rambut": {n: i for i, n in enumerate(RAMBUT)}}
        def tulis(a, t):
            o = len(blob); blob.extend(np.ascontiguousarray(a, t).tobytes()); return [o, len(blob) - o]
        for f in sorted(glob.glob(f"{KERJA}/pot/{jk}/*.pkl")):
            e = []
            for q in pickle.load(open(f, "rb")):
                if q is None: e.append(None); continue
                s = sudut(q); r = {k: tulis(s[k], "f4") for k in "PNTUW"}; r["B"] = tulis(s["B"], "i4"); r["I"] = tulis(s["I"], "i4")
                if "C" in s: r["C"] = tulis(s["C"], "f4")
                r["M"] = {m: tulis(d, "f4") for m, d in s["M"].items()}; e.append(r)
            ix["pot"][os.path.basename(f)[:-4]] = e
        open(f"{K}/antara/{jk}.bin", "wb").write(blob); json.dump(ix, open(f"{K}/antara/{jk}.json", "w")); print(jk, len(ix["pot"]), "potongan", len(blob) // 1024, "KB")


IMP = """[remap]

importer="2d_array_texture"
type="CompressedTexture2DArray"

[deps]

source_file="res://games/adventure/assets/orang/tek/%s"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.8
compress/hdr_compression=1
compress/channel_pack=%d
mipmaps/generate=true
mipmaps/limit=-1
slices/horizontal=%d
slices/vertical=%d
"""


def kisi(nama, fs, kol, uk, mode, kosong, q):
    br = (len(fs) + kol - 1) // kol; im = Image.new(mode, (kol * uk, br * uk), kosong)
    for i, f in enumerate(fs):
        if f and os.path.exists(f): im.paste(Image.open(f).convert(mode).resize((uk, uk), Image.LANCZOS), (i % kol * uk, i // kol * uk))
    p = f"{OUT}/tek/{nama}.webp"; im.save(p + ".tmp", "WEBP", quality=q, method=4, exact=True); os.replace(p + ".tmp", p)
    if os.path.exists(p + ".import") and "valid=false" in open(p + ".import").read(): os.remove(p + ".import")          # impor sebelumnya gagal: ulangi
    if os.path.exists(p + ".import"):
        import re
        t = open(p + ".import").read(); t = re.sub(r"slices/horizontal=\d+", f"slices/horizontal={kol}", t); t = re.sub(r"slices/vertical=\d+", f"slices/vertical={br}", t); open(p + ".import", "w").write(t)
    else: open(p + ".import", "w").write(IMP % (nama + ".webp", 0, kol, br))
    print(nama, im.size, os.path.getsize(p) // 1024, "KB")


def tekstur():
    for t, md, uk, q in (("a", "RGBA", 1024, 90), ("n", "RGB", 1024, 90), ("o", "RGB", 512, 88)): kisi("busana_" + t, [f"{KERJA}/lapis/{n}_{t}.png" for n in URUT], 8, uk, md, (128,) * len(md), q)
    kisi("rambut", [f"{KERJA}/rambut/{n}.png" for n in RAMBUT], 4, 1024, "RGBA", (0, 0, 0, 0), 90)


if __name__ == "__main__":
    for x in sys.argv[1:] or ["data", "tekstur"]: globals()[x]()
