"""Pembaca GLB kecil."""
import json, struct
import numpy as np
JT = {5126: "f4", 5123: "u2", 5121: "u1", 5125: "u4", 5122: "i2", 5120: "i1"}
JK = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


class Glb:
    def __init__(self, f):
        b = open(f, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; self.j = json.loads(b[20:20 + n]); self.b = b[28 + n:]

    def acc(self, i):
        a = self.j["accessors"][i]; v = self.j["bufferViews"][a["bufferView"]]; t, k = np.dtype(JT[a["componentType"]]), JK[a["type"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); st = v.get("byteStride", 0)
        if st and st != t.itemsize * k:
            x = np.lib.stride_tricks.as_strided(np.frombuffer(self.b, "u1", offset=o, count=st * (a["count"] - 1) + t.itemsize * k), (a["count"], t.itemsize * k), (st, 1)).copy().view(t).reshape(-1, k)
        else: x = np.frombuffer(self.b, t, a["count"] * k, o).reshape(-1, k)
        return x / np.iinfo(t).max if a.get("normalized") else x

    def gambar(self, i):
        v = self.j["bufferViews"][self.j["images"][i]["bufferView"]]; return self.b[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
