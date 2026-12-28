"""Barang nyata Poly Haven (CC0) -> mesh ringan + satu atlas 4096 (barang_a/barang_n) dan /home/claude/kerja/bahan/dalam/barang.npz.
Ukuran nyata (meter) / 1.75 = satuan dunia; alas di y=0, tengah di x=z=0; y ke atas."""
import bpy, json, numpy as np, os, sys, cv2
from PIL import Image
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tekstur import simpan, lin, srgb
PH='/home/claude/kerja/bahan/dalam/ph/'
B='''gothic_statue 2600 1024
lion_head 1500 512
bull_head 1200 512
brass_candleholders 1800 256
lantern_chandelier_01 1500 512
large_castle_door 1400 512
large_iron_gate 3000 256
GothicBed_01 2600 512
GothicCabinet_01 1500 512
GothicCommode_01 700 256
gothic_coffee_table 700 256
treasure_chest 2600 1024
wine_barrel_01 700 512
wooden_crate_01 500 256
wicker_basket_01 700 256
wicker_basket_02 700 256
wooden_bucket_01 600 256
wooden_bookshelf_worn 300 512
vintage_cabinet_01 1500 512
wooden_table_02 200 256
WoodenTable_01 300 256
WoodenTable_03 400 256
round_wooden_table_01 900 256
WoodenChair_01 1500 512
wooden_stool_01 500 256
wooden_stool_02 500 256
painted_wooden_bench 500 256
wooden_ladder 600 256
wooden_lantern_01 700 256
wooden_candlestick 300 256
brass_pot_01 500 256
brass_pot_02 500 256
brass_pan_01 400 256
ceramic_pot 500 256
jug_01 400 256
brass_goblets 700 256
wooden_bowl_01 350 256
wooden_cutting_board 200 256
spinning_wheel_01 2500 512
vintage_oil_lamp 500 256
book_encyclopedia_set_01 600 256
potted_plant_01 2200 512
potted_plant_02 2000 512
potted_plant_04 1200 256
fern_02 1500 512
nettle_plant 2500 512
kite_shield 500 256
antique_estoc 500 256
ornate_medieval_mace 700 256
ornate_medieval_dagger 500 256
ornate_war_hammer 600 256
wooden_axe 350 256
picke_dirty_01 400 256
cross_pein_hammer 300 256
wooden_handle_saber 400 256
stone_fire_pit 700 512
food_apple_01 120 256
food_pears_asian_01 300 256
food_pomegranate_01 150 256
yellow_onion 150 256
sweet_potato 120 256
croissant 120 256
boulder_01 700 512
namaqualand_boulder_04 600 512
namaqualand_boulder_05 600 512
rock_07 500 512
rock_09 500 512
stone_01 500 512
street_rat 700 256
fancy_picture_frame_01 300 512
dry_branches_medium_01 500 256
brass_vase_01 400 256
brass_diya_lantern 400 256
antique_ceramic_vase_01 400 256
bench_vice_01 500 256
scandinavian_masonry_heater 1200 512
carved_wooden_plate 200 256'''
A=4096
def main():
    items=[l.split() for l in B.splitlines()]
    sel=[]; out={}
    for n,t,c in items:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=PH+n+'/m.gltf')
        g=json.load(open(PH+n+'/m.gltf')); mats={m['name']:m for m in g['materials']}
        obs=[o for o in bpy.context.scene.objects if o.type=='MESH']
        VV=[];FF=[];UU=[];MM=[];NN=[];off=0; tot=sum(len(o.data.loop_triangles) or len(o.data.polygons) for o in obs)
        dg=bpy.context.evaluated_depsgraph_get()
        for o in obs:
            o.data.calc_loop_triangles()
        tot=sum(len(o.data.loop_triangles) for o in obs); r=min(1,float(t)/tot)
        for o in obs:
            bpy.context.view_layer.objects.active=o
            if r<1:
                m=o.modifiers.new('w','WELD');m.merge_threshold=1e-5
                m=o.modifiers.new('d','DECIMATE');m.ratio=r
            ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());me=ev.to_mesh();me.calc_loop_triangles()
            V=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',V);V=V.reshape(-1,3)
            M=np.array(o.matrix_world);V=V@M[:3,:3].T+M[:3,3]
            nt=len(me.loop_triangles);F=np.empty(nt*3,np.int32);me.loop_triangles.foreach_get('vertices',F);L=np.empty(nt*3,np.int32);me.loop_triangles.foreach_get('loops',L)
            mi=np.empty(nt,np.int32);me.loop_triangles.foreach_get('material_index',mi)
            uv=np.empty(len(me.loops)*2,np.float32);me.uv_layers.active.data.foreach_get('uv',uv);uv=uv.reshape(-1,2)[L].reshape(-1,3,2)
            cn=np.empty(len(me.loops)*3,np.float32);me.corner_normals.foreach_get('vector',cn);cn=(cn.reshape(-1,3)[L]@np.linalg.inv(M[:3,:3])).reshape(-1,3,3)
            cn/=np.linalg.norm(cn,axis=2,keepdims=True)+1e-9
            names=[s.material.name if s.material else '' for s in o.material_slots] or ['']
            VV.append(V);FF.append(F.reshape(-1,3)+off);UU.append(uv);NN.append(cn);off+=len(V);MM+= [names[k] for k in mi]
        V=np.concatenate(VV);F=np.concatenate(FF);U=np.concatenate(UU);N=np.concatenate(NN)
        V=np.stack([V[:,0],V[:,2],-V[:,1]],1);N=np.stack([N[...,0],N[...,2],-N[...,1]],2)
        lo,hi=V.min(0),V.max(0);V-=np.array([(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2]);V/=1.75
        un=sorted(set(MM));MM=np.array(MM);mm=[]
        for u in un:
            if u=='': continue
            q=mats.get(u) or mats[u.rsplit('.',1)[0]]
            p=q.get('pbrMetallicRoughness',{});tx=lambda d:PH+n+'/'+g['images'][g['textures'][d['index']]['source']]['uri']
            if 'baseColorTexture' not in p: continue
            uu=U[MM==u]; span=(np.floor(uu.min((0,1))),np.ceil(uu.max((0,1))-1e-4))
            sel.append(dict(n=n,m=u,c=int(c) if u==un[0] or int(c)<=256 else max(256,int(c)//2),a=tx(p['baseColorTexture']),nr=tx(q['normalTexture']) if 'normalTexture' in q else None,r=tx(p['metallicRoughnessTexture']) if 'metallicRoughnessTexture' in p else None,al=q.get('alphaMode','OPAQUE')))
            if (span[1]-span[0]).max()>1: print('  uv ulang',n,u,span)
        out[n]=(V,F,U,N,MM); print(n,len(F),'dim',np.round((hi-lo)/1.75,2),len(un),[mats.get(u,{}).get('alphaMode') for u in un])
    # tengkorak pindaian museum CC0 (Objaverse, diolah tools/tld_aset/monster/pindai.py): dipakai gua & benteng
    TKR='/home/claude/kerja/bahan/monster/olah/tengkorak_'
    for n in('serigala','beruang'):
        z=np.load(TKR+n+'.npz');bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('t');me.from_pydata(z['v'].tolist(),[],z['f'].tolist());me.uv_layers.new(name='u').data.foreach_set('uv',z['uv'].reshape(-1).astype(np.float32));o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o);m=o.modifiers.new('d','DECIMATE');m.ratio=.30
        q=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();q.calc_loop_triangles();nt=len(q.loop_triangles);V=np.empty(len(q.vertices)*3,np.float32);q.vertices.foreach_get('co',V);V=V.reshape(-1,3);F=np.empty(nt*3,np.int32);q.loop_triangles.foreach_get('vertices',F);F=F.reshape(-1,3);L=np.empty(nt*3,np.int32);q.loop_triangles.foreach_get('loops',L);u=np.empty(len(q.loops)*2,np.float32);q.uv_layers[0].data.foreach_get('uv',u);U=u.reshape(-1,2)[L].reshape(-1,3,2)
        from dasar import normal_sudut
        V=np.stack([V[:,0],V[:,2],-V[:,1]],1).astype(float)*.30;V-=np.array([0,V[:,1].min(),0]);N=normal_sudut(V,F,70);k='tengkorak_'+n
        a=np.asarray(Image.open(TKR+n+'_a.png').convert('RGB').resize((512,512)),np.float32)/255*(.35+.65*np.asarray(Image.open(TKR+n+'_o.png').convert('L').resize((512,512)),np.float32)[...,None]/255);g_=lin(a);g_=g_/np.median(g_.mean(2));g_=np.clip(g_,.05,2.2)*np.array([.46,.37,.24]);f='/home/claude/kerja/bahan/dalam/'+k+'.png';Image.fromarray((srgb(g_)*255).astype(np.uint8)).save(f)
        sel.append(dict(n=k,m=k,c=512,a=f,nr=TKR+n+'_n.png',r=None,al='OPAQUE'));out[k]=(V,F,U,N,np.array([k]*len(F)));print(k,len(F),V.min(0).round(2),V.max(0).round(2))
    # susun atlas: besar dulu
    sel.sort(key=lambda s:-s['c']); at=np.zeros((A,A,4),np.float32)+np.array([.2,.18,.15,1]);an=np.zeros((A,A,3),np.float32)+np.array([.5,.5,.7]);
    occ=np.zeros((16,16),bool); pos={}
    for s in sel:
        k=s['c']//256; ok=False
        for y in range(0,17-k,k):
            for x in range(0,17-k,k):
                if not occ[y:y+k,x:x+k].any(): occ[y:y+k,x:x+k]=True; ok=True; break
            if ok: break
        if not ok: print('ATLAS PENUH',s['n']);continue
        c=s['c']; a=Image.open(s['a']); al='A' in a.getbands(); a=np.asarray(a.convert('RGBA'),np.float32)/255
        rgb=srgb(cv2.resize(lin(a[...,:3]),(c,c),interpolation=cv2.INTER_AREA)); alp=cv2.resize(a[...,3],(c,c),interpolation=cv2.INTER_AREA) if al and s['al']!='OPAQUE' else np.ones((c,c),np.float32)
        if alp.min()<.5:
            w=(alp>.5).astype(np.float32);b=cv2.blur(rgb*w[...,None],(31,31))/(cv2.blur(w,(31,31))[...,None]+1e-3);rgb=np.where(w[...,None]>0,rgb,np.clip(b,0,1))
        y*=256;x*=256; at[y:y+c,x:x+c]=np.dstack([rgb,alp])
        if s['nr']: nn=cv2.resize(np.asarray(Image.open(s['nr']).convert('RGB'),np.float32)/255,(c,c),interpolation=cv2.INTER_AREA); an[y:y+c,x:x+c,:2]=nn[...,:2]
        if s['r']: an[y:y+c,x:x+c,2]=cv2.resize(np.asarray(Image.open(s['r']).convert('RGB'),np.float32)[...,1]/255,(c,c),interpolation=cv2.INTER_AREA)
        pos[(s['n'],s['m'])]=(x,y,c)
    print('terisi',occ.mean())
    simpan('barang_a',at,q=92);simpan('barang_n',an,q=90)
    sv={}
    for n,(V,F,U,N,MM) in out.items():
        U=U.copy();U[...,1]=1-U[...,1]
        keep=np.ones(len(F),bool)
        for u in set(MM):
            w=MM==u
            if (n,u) not in pos: keep[w]=False;continue
            x,y,c=pos[(n,u)]; uu=U[w]; uu=uu-np.floor(uu.mean(1,keepdims=True)); uu=np.clip(uu,0,1)*(c-6)/A+(np.array([x,y])+3)/A; U[w]=uu
        sv[n+'|V']=V;sv[n+'|F']=F[keep];sv[n+'|U']=U[keep];sv[n+'|N']=N[keep]
    np.savez('/home/claude/kerja/bahan/dalam/barang.npz',**sv)
main()
