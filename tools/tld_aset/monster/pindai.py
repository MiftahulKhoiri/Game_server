"""Pindaian museum CC0 (Objaverse) -> tri/<nama>.npz: baca, luruskan, separuh terbaik dicermin, warna titik. pindai.py belalang|tengkorak_serigala|tengkorak_beruang"""
import sys,os,numpy as np,bpy
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/")
def baca(f):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f); V=[];F=[];C=[];o=0
    for ob in list(bpy.data.objects):
        if ob.type!="MESH": continue
        me=ob.data; M=np.array(ob.matrix_world); v=np.empty(len(me.vertices)*3); me.vertices.foreach_get("co",v); v=v.reshape(-1,3)@M[:3,:3].T+M[:3,3]; me.calc_loop_triangles(); f_=np.empty(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get("vertices",f_); c=np.full((len(v),3),.75)
        im=next((i for i in bpy.data.images if i.size[0]>0 and "ormal" not in i.name),None)
        if im is not None and me.uv_layers:
            px=np.empty(im.size[0]*im.size[1]*im.channels,np.float32); im.pixels.foreach_get(px); px=px.reshape(im.size[1],im.size[0],-1)[...,:3]; uv=np.empty(len(me.loops)*2); me.uv_layers[0].uv.foreach_get("vector",uv); uv=uv.reshape(-1,2)%1; li=np.empty(len(me.loops),int); me.loops.foreach_get("vertex_index",li); c[li]=px[(uv[:,1]*(im.size[1]-1)).astype(int),(uv[:,0]*(im.size[0]-1)).astype(int)]
        V.append(v);F.append(f_.reshape(-1,3)+o);C.append(c);o+=len(v)
    return np.concatenate(V),np.concatenate(F),np.concatenate(C)
def las(V,F,C):
    q=np.round(V/np.ptp(V,0).max()*2e5).astype(np.int64); _,i,j=np.unique(q,axis=0,return_index=True,return_inverse=True); F=j.reshape(-1)[F]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]; return V[i],F,C[i]
def normal(V,F):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); N=np.zeros_like(V)
    for k in range(3): np.add.at(N,F[:,k],n)
    return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-12)
def R(ax,d):
    a=np.radians(d);c,s=np.cos(a),np.sin(a); return {"x":np.array([[1,0,0],[0,c,-s],[0,s,c]]),"y":np.array([[c,0,s],[0,1,0],[-s,0,c]]),"z":np.array([[c,-s,0],[s,c,0],[0,0,1]])}[ax]
def cermin(V,F,C,sisi):
    """simpan sisi x*sisi>0 lalu cerminkan (potong tepat di bidang)"""
    k=(V[F][:,:,0]*sisi).max(1)>0; F=F[k]; V=V.copy(); V[:,0]=np.where(V[:,0]*sisi<0,0,V[:,0]); n=len(V); V2=np.r_[V,V*[-1,1,1]]; F2=np.r_[F,F[:,::-1]+n]; return V2,F2,np.r_[C,C]
def simpan(nm,V,F,C):
    V=V-[(V[:,0].max()+V[:,0].min())/2*0,(V[:,1].max()+V[:,1].min())/2,(V[:,2].max()+V[:,2].min())/2]; V=V/np.ptp(V,0).max(); u,i=np.unique(F,return_inverse=True); V,C,F=V[u],C[u],i.reshape(-1,3)
    np.savez(B+"tri/%s.npz"%nm,v=V,f=F.astype(np.int32),a=np.c_[C,normal(V,F)*.5+.5]); print(nm,len(V),len(F),V.min(0).round(3),V.max(0).round(3))
if __name__=="__main__":
    for nm in sys.argv[1:]:
        V,F,C=las(*baca(B+"obj/glb/%s.glb"%{"belalang":"c6477f41","tengkorak_serigala":"f9430188","tengkorak_beruang":"e01dc94d","tengkorak_kera":"6ef86b9a"}[nm])); V=V-(V.max(0)+V.min(0))/2; V/=np.ptp(V,0).max()
        if nm=="belalang":
            V=V@R("z",float(os.environ.get("Z","-152"))).T
            V=V@R("y",float(os.environ.get("Y","0"))).T; V=V@R("x",float(os.environ.get("X","0"))).T; V[:,0]-=float(os.environ.get("DX","0"))
            s=float(os.environ.get("SISI","0"))
            if s: V,F,C=cermin(V,F,C,s)
        if nm.startswith("tengkorak"):
            for ax in "zyx": V=V@R(ax,float(os.environ.get(ax.upper(),"0"))).T
            if len(F)>400000:  # rapatkan: gabung titik ke kisi
                g=np.round(V/.0032).astype(np.int64); _,i,j=np.unique(g,axis=0,return_index=True,return_inverse=True); F=j.reshape(-1)[F]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]; V,C=V[i],C[i]
            if nm!="tengkorak_kera": V,F,C=cermin(V,F,C,-1)
        simpan(nm,V,F,C)
