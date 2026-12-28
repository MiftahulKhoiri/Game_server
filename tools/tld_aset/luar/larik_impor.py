import sys
for f,h,v in (("alam/flora.webp",4,4),("bahan/larik_d.jpg",8,4),("bahan/larik_n.jpg",8,4),("alam/tanah_d.jpg",4,3),("alam/tanah_n.jpg",4,3)):
    r="res://games/the_last_dragon_2/assets/"+f
    open("/home/claude/kerja/Game_server/client/games/the_last_dragon_2/assets/"+f+".import","w").write(f'''[remap]

importer="2d_array_texture"
type="CompressedTexture2DArray"

[deps]

source_file="{r}"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
slices/horizontal={h}
slices/vertical={v}
''')
import glob
A = "/home/claude/kerja/Game_server/client/games/the_last_dragon_2/assets/"
for f in glob.glob(A + "alam/peta/*.png") + [A + "alam/derau.png"]:     # data, bukan gambar: tanpa susut & tanpa ubah warna di bawah alfa
    r = "res://games/the_last_dragon_2/assets/" + f[len(A):]
    mip = "true" if "derau" in f else "false"
    open(f + ".import", "w").write(f'''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="{r}"

[params]

compress/mode=0
compress/normal_map=2
mipmaps/generate={mip}
process/fix_alpha_border=false
process/premult_alpha=false
detect_3d/compress_to=0
''')
