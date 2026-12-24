import json,urllib.request,os,sys,concurrent.futures as cf
UA={'User-Agent':'aset-permainan/1.0'}
def get(u):
    for i in range(4):
        try: return urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=90).read()
        except Exception as e: err=e
    raise err
def model(id,res='1k'):
    d='/home/claude/kerja/bahan/dalam/ph/'+id
    if os.path.exists(d+'/ok'): return id
    f=json.loads(get('https://api.polyhaven.com/files/'+id))
    g=f['gltf'][res]['gltf'];os.makedirs(d,exist_ok=True)
    open(d+'/m.gltf','wb').write(get(g['url']))
    for p,v in g['include'].items():
        q=os.path.normpath(os.path.join(d,p)); assert q.startswith(d)
        os.makedirs(os.path.dirname(q),exist_ok=True);open(q,'wb').write(get(v['url']))
    open(d+'/ok','w').close();return id
def tex(id,res='1k'):
    d='/home/claude/kerja/bahan/dalam/tex/'+id
    if os.path.exists(d+'/ok'): return id
    f=json.loads(get('https://api.polyhaven.com/files/'+id));os.makedirs(d,exist_ok=True)
    for k,o in [('Diffuse','d'),('nor_gl','n'),('Rough','r'),('AO','a'),('Displacement','h')]:
        if k in f:
            r=f[k][res]; e='png' if 'png' in r and k=='Displacement' else 'jpg'
            open(f'{d}/{o}.{e}','wb').write(get(r[e]['url']))
    open(d+'/ok','w').close();return id
if __name__=='__main__':
    fn={'m':model,'t':tex}[sys.argv[1]]
    with cf.ThreadPoolExecutor(8) as ex:
        fs={ex.submit(fn,i):i for i in sys.argv[2:]}
        for x in cf.as_completed(fs):
            try:x.result()
            except Exception as e:print('GAGAL',fs[x],repr(e)[:120])
    print('selesai')
