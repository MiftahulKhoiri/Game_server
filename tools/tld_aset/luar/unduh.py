import json,os,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
H="https://api.polyhaven.com/files/"
def j(k):
    f=f"/tmp/raw/f_{k}.json"
    if not os.path.exists(f) or os.path.getsize(f)<50: subprocess.run(["curl","-s","-m","60","-o",f,H+k])
    return json.load(open(f))
def get(u,o):
    os.makedirs(os.path.dirname(o),exist_ok=True)
    if not os.path.exists(o) or os.path.getsize(o)<100: subprocess.run(["curl","-s","--retry","3","-m","900","-o",o,u])
def tex(k):
    d=j(k); 
    for n,c in (("Diffuse","d"),("nor_gl","n"),("Rough","r"),("AO","a"),("Displacement","h")):
        if n in d and "1k" in d[n]: get(d[n]["1k"]["jpg"]["url"],f"/tmp/raw/tex/{k}_{c}.jpg")
        elif n in ("Diffuse","nor_gl","Rough"): print("kurang",k,n,list(d)[:12])
def model(k,res="1k"):
    d=j(k); g=d["gltf"][res]["gltf"]; b=f"/tmp/raw/model/{k}/"
    get(g["url"],b+k+".gltf")
    for p,v in g["include"].items(): get(v["url"],b+p)
if __name__=="__main__":
    f=tex if sys.argv[1]=="tex" else model
    with ThreadPoolExecutor(6) as e: list(e.map(f,sys.argv[2:]))
