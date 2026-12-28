"""Tekstur kulit (ternormalisasi: rata-rata = 0,5 linear, dikali warna kulit di shader), mata, rambut, alis. python3 -I tekstur_orang.py"""
import glob, os, sys
import numpy as np
from PIL import Image, ImageFilter
K = "/tmp/k/dl"
O = "/home/claude/kerja/Game_server/client/games/the_last_dragon_2/assets/orang/tek"
os.makedirs(O, exist_ok=True)
lin = lambda a: np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
srgb = lambda a: np.where(a <= .0031308, a * 12.92, 1.055 * np.clip(a, 0, None) ** (1 / 2.4) - .055)
buka = lambda f, m="RGB": Image.open(f).convert(m)
simpan = lambda a, n, m="RGB": Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype("u1")).save(f"{O}/{n}.png")
KULIT = {"kulit_pria": ("mh/skins/young_caucasian_male/young_lightskinned_male_diffuse.png", 2048), "kulit_wanita": ("mh/skins/young_caucasian_female2/young_lightskinned_female_diffuse2.png", 2048),
         "kulit_pria_paruh": ("mh/skins/middleage_caucasian_male/*.png", 1024), "kulit_wanita_paruh": ("mh/skins/middleage_caucasian_female/*.png", 1024),
         "kulit_pria_tua": ("mh/skins/old_caucasian_male/*.png", 1024), "kulit_wanita_tua": ("mh/skins/old_caucasian_female/*.png", 1024)}
nr = np.asarray(buka(K + "/pk/skins/mindfront_aksel_skin/Aksel_Skin_NRM.png")).astype(float) / 255


def blur(a, r):
    from scipy.ndimage import gaussian_filter
    return gaussian_filter(a.astype("f4"), (r, r) + (0,) * (a.ndim - 2))


def relief(h, kuat):
    gx, gy = np.gradient(h, axis=1) * kuat, np.gradient(h, axis=0) * kuat
    n = np.stack([-gx, gy, np.ones_like(h)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


def kulit():
    for n, (f, uk) in KULIT.items():
        im = buka(glob.glob(f"{K}/{f}")[0]).resize((2048, 2048), Image.LANCZOS)
        a = np.asarray(im).astype(float) / 255      # renderer Compatibility bekerja di ruang sRGB: dinormalkan di sRGB
        muka = a[int(2048 * .30):int(2048 * .62), int(2048 * .76):int(2048 * .95)].reshape(-1, 3)
        m = np.median(muka, 0)
        q = a / m * .5
        lo = blur(q, 60)                     # beda rona besar diredam sedikit, rincian dikuatkan
        q = (q - lo) * 1.12 + lo * .85 + .5 * .15
        im2 = Image.fromarray((np.clip(q, 0, 1) * 255).astype("u1"))
        im2.resize((uk, uk), Image.LANCZOS).save(f"{O}/{n}.png")
        L = a.mean(-1) / m.mean()
        h = (L - blur(L, 7)) * 2
        rng = np.random.default_rng(3)
        pori = blur(rng.random((2048, 2048)), 1.1); pori = (pori - pori.mean()) / pori.std()
        N = relief(h * 6 + pori * .10, 1.0)
        if "pria" in n:
            A = nr * 2 - 1
            N[..., :2] = N[..., :2] * .8 + A[..., :2] * .28
        N /= np.linalg.norm(N, axis=-1, keepdims=True)
        Image.fromarray(((N * .5 + .5) * 255 + .5).astype("u1")).resize((uk, uk), Image.LANCZOS).save(f"{O}/{n}_n.png")


def mata():
    a = lin(np.asarray(buka(K + "/mh/eyes/materials/brown_eye.png").resize((512, 512), Image.LANCZOS)).astype(float) / 255)
    y, x = np.mgrid[0:512, 0:512] / 512
    al = np.zeros((512, 512))
    for cx, cy in ((.7057, .2982), (.289, .7105)):
        r = np.hypot(x - cx, y - cy)
        m = np.clip((.119 - r) / .008, 0, 1)
        al = np.maximum(al, m)
        L = a.mean(-1); pola = L / np.median(L[(r < .105) & (r > .05)]) * .34
        pupil = np.clip((r - .037) / .006, 0, 1); limbus = np.clip((.119 - r) / .022, .25, 1)
        terang = 1 + .75 * np.clip((y - cy) / .11, -.4, 1)      # bagian bawah pelangi lebih terang
        isi = np.clip(pola, .12, .8) * pupil * limbus * terang
        a = np.where((m > 0)[..., None], a * (1 - m[..., None]) + isi[..., None] * m[..., None], a)
        luar = np.clip((r - .13) / .09, 0, 1) * (m == 0) * (r < .27)
        a = a * (1 - .35 * luar[..., None])
    simpan(np.concatenate([srgb(a), al[..., None]], -1), "mata", "RGBA")


def rambut(n, f, uk=1024, O="/home/claude/kerja/bahan/karakter/hasil/rambut"):
    im = buka(f, "RGBA")
    a = np.asarray(im).astype(float) / 255
    al = a[..., 3]
    L = a[..., :3] @ [.3, .59, .11]
    k = al > .5
    med = np.median(L[k])
    L = L / med; kk = k.astype(float); lo = blur(L * kk, 34) / (blur(kk, 34) + 1e-3); L = L / np.clip(lo, .25, 4) * np.clip(lo, .25, 4) ** .30          # belang besar diratakan, helai dipertahankan
    hl = L - blur(L * kk, 3) / (blur(kk, 3) + 1e-3); L = np.clip(L + hl * .8, .05, 4)
    L = np.clip(L ** .95 * .46, 0, 1)          # ditampilkan x2 di shader
    r = 12                                          # warna merembes ke luar alfa
    w = blur(k.astype(float), r) + 1e-4; isi = blur(L * k, r) / w
    L = np.where(k, L, isi)
    t = np.repeat(L[..., None], 3, -1)
    simpan(np.asarray(Image.fromarray((np.concatenate([t, al[..., None]], -1) * 255).astype("u1")).resize((uk, uk), Image.LANCZOS)) / 255, "../../../../../../../bahan/karakter/hasil/rambut/" + n, "RGBA")


def helai():
    """Lembar helai: 8 kolom kartu; tiap kartu puluhan helai meruncing."""
    rg = np.random.default_rng(7); a, g = np.zeros((1024, 1024), "f4"), np.full((1024, 1024), .46, "f4"); y = np.arange(1024) / 1023.
    for k in range(8):
        for _ in range(34):
            x0 = 64 + rg.normal() * 21; x1 = x0 + rg.normal() * 16; L = rg.uniform(.55, 1.0); w0 = rg.uniform(1.6, 3.0); c = rg.uniform(.30, .66); m = rg.normal() * 9
            x = k * 128 + x0 + (x1 - x0) * y + m * np.sin(y * np.pi); w = w0 * np.clip((L - y) / L, 0, 1) ** .55 * np.clip((y - rg.uniform(0, .10)) / .30, 0, 1) ** .8; X = np.arange(1024)[None]; d = np.abs(X - x[:, None]); al = np.clip(w[:, None] - d + .5, 0, 1) * ((X >= k * 128 + 2) & (X < k * 128 + 126)); g = np.where(al > a * .6, c, g) * (al > 0) + g * (al <= 0); a = np.maximum(a, al)
    simpan(np.stack([g, g, g, a], -1), "../../../../../../../bahan/karakter/hasil/rambut/helai", "RGBA")


RAMBUT = {"r_pendek": "mh/hair/short02/short02_diffuse.png", "r_pendek2": "mh/hair/short04/short04_diffuse.png", "r_pendek3": "mh/hair/short01/short01_diffuse.png", "r_lurus": "mh/hair/bob02/bob02_diffuse.png", "r_gelombang": "mh/hair/bob01/bob01_diffuse.png",
          "r_panjang": "mh/hair/long01/long01_diffuse.png", "r_ikal": "mh/hair/afro01/afro_diffuse.png", "r_kepang": "mh/hair/braid01/braid01_diffuse.png", "r_kuncir": "mh/hair/ponytail01/ponytail01_diffuse.png", "jenggot": "pk/clothes/rehmanpolanski_beard_viking/BeardViking.png", "kumis": "pk/clothes/rehmanpolanski_moustache_viking/MoustacheViking.png"}


def rambut_semua():
    for n, f in RAMBUT.items():
        g = glob.glob(f"{K}/{f}") or sorted(glob.glob(f"{K}/{os.path.dirname(f)}/*diff*.png"))
        rambut(n, g[0])


if __name__ == "__main__":
    for x in sys.argv[1:] or ["kulit", "mata"]:
        globals()[x]()
