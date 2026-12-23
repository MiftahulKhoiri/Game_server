"""Bentuk kecil yang dipakai bangunan.py dan muatan.py."""
import kd_dasar as k
from bg_dasar import m


def galon(c):
    x, y, z = c
    k.lathe([(0, 0), (.125, 0), (.135, .03), (.128, .12), (.135, .15), (.128, .24), (.13, .32), (.10, .38), (.035, .41), (.03, .47)], m("plastik#5f9fce"), 12, 'Z', (x, y, z))
    k.lathe([(.034, 0), (.034, .05), (0, .055)], m("plastik#1e50a0"), 8, 'Z', (x, y, z + .45))
