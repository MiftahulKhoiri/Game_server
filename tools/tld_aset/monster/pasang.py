"""Tahap 5: olah/<kulit>_{a,n,o,e}.png -> assets/monster/tek/*.jpg + pengaturan impor (VRAM, mipmap). Pakai: pasang.py kulit... """
import sys,os,cv2,numpy as np
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); D=os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../../client/games/the_last_dragon_2/assets/monster/tek/"); os.makedirs(D,exist_ok=True)
I='''[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.8
compress/hdr_compression=1
compress/normal_map=%d
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
'''
for k in sys.argv[1:]:
    for s in "anoe":
        p=B+"olah/kulit/%s_%s.png"%(k,s); p=p if os.path.exists(p) else B+"olah/%s_%s.png"%(k,s)
        if not os.path.exists(p): continue
        im=cv2.imread(p)
        if im.shape[0]>1024 and not (s=="a" and k in ("naga","naga_kutuk")): im=cv2.resize(im,(1024,1024),interpolation=cv2.INTER_AREA)
        q=D+"%s_%s.jpg"%(k,s); cv2.imwrite(q,im,[cv2.IMWRITE_JPEG_QUALITY,93 if s!="o" else 88])
        if not os.path.exists(q+".import"): open(q+".import","w").write(I%(1 if s=="n" else 2))
