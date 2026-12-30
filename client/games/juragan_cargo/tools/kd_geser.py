"""Memakai detail kabin satu kendaraan pada kabin kendaraan lain yang digeser dan dilebarkan."""
import bpy
from mathutils import Matrix, Vector


class Geser:
    """Koordinat masuk dan keluar tetap koordinat kabin asal; proyeksi dilakukan pada badan yang baru."""

    def __init__(self, s, sx, dy, dz):
        self.s, self.sx, self.dy, self.dz = s, sx, dy, dz

    def line(self, pts, w, mat="karet", d=(-1, 0, 0), **k):
        sisi = abs(d[0]) > .5
        return self.s.line([(p[0] + self.dy if sisi else p[0] * self.sx, p[1] + self.dz) for p in pts], w, mat, d, **k)

    def patch(self, bentuk, c, *a, **k):
        return self.s.patch(bentuk, (c[0] * self.sx, c[1] + self.dy, c[2] + self.dz), *a, **k)

    def hit(self, o, d):
        h, n = self.s.hit((o[0] * self.sx, o[1] + self.dy, o[2] + self.dz), d)
        return Vector((h.x / self.sx, h.y - self.dy, h.z - self.dz)), n


def pakai(sh, sx, dy, dz, *fungsi):
    """Jalankan fungsi(sh) pembuat detail lalu pindahkan bagian yang tidak diproyeksikan."""
    g = Geser(sh, sx, dy, dz)
    lama = set(bpy.data.objects)
    for f in fungsi:
        f(g)
    m = Matrix.Translation((0, dy, dz)) @ Matrix.Diagonal((sx, 1, 1, 1))
    for o in set(bpy.data.objects) - lama:
        if not o.name.startswith(("ln", "pt")):
            o.data.transform(m)
