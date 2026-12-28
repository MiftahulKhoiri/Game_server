"""Potret konsep (FLUX, di atas foto kepala baku: FOV 5, jarak 4, tinggi 1,675/1,590) -> rincian kulit pada tekstur kulit_{pria,wanita}.png.
Pencahayaan besar dibuang, alis dihapus (alis = kartu terpisah), warna dinormalkan ke 0,5. python3 wajah.py [m f]"""
from orang_dasar import *
import cv2, shutil
from PIL import Image
from scipy.ndimage import distance_transform_edt
KON = "/home/claude/kerja/bahan/karakter/gen3d/konsep/"
SIM = "/home/claude/kerja/bahan/karakter/hasil/kulit_asal"
TG_ = {"m": 1.675, "f": 1.590}
NM = {"m": "kulit_pria", "f": "kulit_wanita"}


def posisi_uv(b, uk):
    """Letak 3D & normal tiap texel kulit kepala."""
    k = b.kulit(lambda c, f: c[1] > b.kepala["neck"][1] - .03); T, U_ = segitiga(k.f, k.uv); N = normal(k.v, T); pos, nr = np.zeros((uk, uk, 3), "f4"), np.zeros((uk, uk, 3), "f4"); ada_ = np.zeros((uk, uk), bool); P = U_ * [uk, -uk] + [0, uk] - .5
    for t, p in zip(T, P):
        x0, y0 = np.maximum(np.floor(p.min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(p.max(0)).astype(int), uk - 1); d = (p[1, 1] - p[2, 1]) * (p[0, 0] - p[2, 0]) + (p[2, 0] - p[1, 0]) * (p[0, 1] - p[2, 1])
        if abs(d) < 1e-9 or x1 < x0 or y1 < y0: continue
        Y, X = np.mgrid[y0:y1 + 1, x0:x1 + 1]; a = ((p[1, 1] - p[2, 1]) * (X - p[2, 0]) + (p[2, 0] - p[1, 0]) * (Y - p[2, 1])) / d; c = ((p[2, 1] - p[0, 1]) * (X - p[2, 0]) + (p[0, 0] - p[2, 0]) * (Y - p[2, 1])) / d; e = 1 - a - c; m = (a >= -.03) & (c >= -.03) & (e >= -.03)
        if not m.any(): continue
        B = np.stack([a[m], c[m], e[m]], 1); pos[Y[m], X[m]] = B @ k.v[t]; nr[Y[m], X[m]] = B @ N[t]; ada_[Y[m], X[m]] = True
    return pos, u(nr), ada_


def luruskan(D, A):
    """Potret diselaraskan ke foto acuan (afin, ECC pada tepi)."""
    g = lambda I: cv2.GaussianBlur(cv2.magnitude(cv2.Sobel(q := cv2.GaussianBlur(cv2.cvtColor(I, cv2.COLOR_RGB2GRAY).astype("f4"), (0, 0), 2), cv2.CV_32F, 1, 0), cv2.Sobel(q, cv2.CV_32F, 0, 1)), (0, 0), 3)
    M = np.eye(2, 3, dtype="f4")
    try: cc, M = cv2.findTransformECC(g(A), g(D), M, cv2.MOTION_AFFINE, (cv2.TERM_CRITERIA_EPS | cv2.TERM_CRITERIA_COUNT, 300, 1e-6), None, 5); print("  ECC %.3f" % cc, M.round(3).tolist())
    except cv2.error as e: print("  ECC gagal; tanpa geser")
    return cv2.warpAffine(D, M, (768, 768), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)


def buat(jk):
    for akh, kuat_ in (("", 1.0), ("_paruh", .75), ("_tua", .45)): satu(jk, akh, kuat_)


def satu(jk, akh, kuat_):
    f = f"{KON}wajah_{jk}_1.png"
    if not os.path.exists(f): print(jk, "potret belum ada"); return
    b = badan(jk); D = luruskan(np.asarray(Image.open(f).convert("RGB")).copy(), np.asarray(Image.open(f"{KON}acuan_wajah_{jk}.png").convert("RGB")).copy()).astype("f4") / 255
    tek = f"{OUT}/tek/{NM[jk]}{akh}.png"; os.makedirs(SIM, exist_ok=True); asal = f"{SIM}/{NM[jk]}{akh}.png"
    if not os.path.exists(asal): shutil.copy(tek, asal); shutil.copy(tek.replace(".png", "_n.png"), asal.replace(".png", "_n.png"))
    T0 = np.asarray(Image.open(asal).convert("RGB")).astype("f4") / 255; uk = T0.shape[0]; pos, nr, ada_ = posisi_uv(b, uk); fk = 384 / math.tan(math.radians(2.5)); d = 4 - pos[..., 2]; px = (384 + pos[..., 0] / d * fk).astype("f4"); py = (384 - (pos[..., 1] - TG_[jk]) / d * fk).astype("f4")
    mt = b.pakai(MH + "/eyes/low-poly").v; my = mt[:, 1].mean(); ex = np.abs(mt[:, 0]).mean(); s = b.ukur
    # alis pada potret ditutup kulit di sekitarnya
    L = D @ np.array([.3, .59, .11], "f4"); ey = 384 - (my - TG_[jk]) / 3.9 * fk; e1 = ex / 3.9 * fk; msk = np.zeros((768, 768), "u1")
    for sx in (-1, 1): cv2.ellipse(msk, (int(384 + sx * e1), int(ey - .0265 / 3.9 * fk)), (int(.037 / 3.9 * fk), int(.0165 / 3.9 * fk)), 0, 0, 360, 1, -1)
    gelap = cv2.dilate(((L < cv2.GaussianBlur(L, (0, 0), 24) * .96) & (msk > 0)).astype("u1"), np.ones((9, 9), "u1")); D8 = cv2.inpaint((D * 255).astype("u1"), gelap, 7, cv2.INPAINT_TELEA).astype("f4") / 255
    lo = cv2.GaussianBlur(D8, (0, 0), 46); md = np.median(D8[int(ey) + 40:int(ey) + 120, 300:468].reshape(-1, 3), 0); q = D8 / np.maximum(lo, .05) * (lo / md) ** .30 * .5
    q = np.clip(D8 / np.maximum(cv2.GaussianBlur(D8, (0, 0), 20), .05), .35, 1.7) * .5          # hanya rincian; rona besar dari kulit dasar
    W = cv2.remap(q, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    a = np.clip((nr[..., 2] - .30) / .30, 0, 1) * ada_ * np.clip((np.abs(pos[..., 0]) - .078 * s) / -.012, 0, 1) * np.clip((my + .085 * s - pos[..., 1]) / .02, 0, 1) * np.clip((pos[..., 1] - (my - .125 * s)) / .02, 0, 1)
    for sx in (-1, 1): a *= np.clip((np.hypot((pos[..., 0] - sx * ex) / .0155, (pos[..., 1] - my) / .0075) - .75) / .3, 0, 1)      # bukaan mata tetap
    a = cv2.GaussianBlur(a.astype("f4"), (0, 0), uk / 340)[..., None] * kuat_; w0 = cv2.GaussianBlur(T0, (0, 0), 30); C = T0 * (1 - a) + np.clip(cv2.GaussianBlur(T0, (0, 0), uk / 128) * W * 2, 0, 1) * a; iy, ix = distance_transform_edt(~ada_, return_distances=False, return_indices=True)
    Image.fromarray((np.clip(C, 0, 1) * 255 + .5).astype("u1")).save(tek)
    H = W @ np.array([.3, .59, .11], "f4"); H = (H - cv2.GaussianBlur(H, (0, 0), 4)) * 2.0; gx, gy = np.gradient(H, axis=1) * 5, np.gradient(H, axis=0) * 5; N0 = np.asarray(Image.open(asal.replace(".png", "_n.png")).convert("RGB")).astype("f4") / 255 * 2 - 1; N0[..., 0] -= gx * a[..., 0]; N0[..., 1] += gy * a[..., 0]; N0 /= np.linalg.norm(N0, axis=-1, keepdims=True); Image.fromarray(((N0 * .5 + .5) * 255 + .5).astype("u1")).save(tek.replace(".png", "_n.png")); print(jk, "kulit diperbarui")


if __name__ == "__main__":
    for j in sys.argv[1:] or ["m", "f"]: buat(j)
