"""What every fighter's making shares: joints, weights by Blender's heat, smaller sizes, and the .glb that Roblox takes in.
Lengths are metres while a body is made and studs in its file. X is his right, Y up and Z his back."""
import sys,json,struct,io;  import numpy as np
STUDS=1/.28
ORDER=['Hips','Belly','Chest','Neck','Head']+[s+n for s in 'LR' for n in('Collar','Arm','Fore','Hand','Grip')]+[s+n for s in 'LR' for n in('Thigh','Shin','Foot','Toe')]
def unit(v): return v/np.linalg.norm(v)
def frame(p,x,y):
    y=unit(y); x=unit(x-y*(x@y)); m=np.eye(4); m[:3,0],m[:3,1],m[:3,2],m[:3,3]=x,y,np.cross(x,y),p; return m
X,Y=np.array([1.,0,0]),np.array([0.,1,0])
def rests(J,hands):
    """J: joint places. Right-hand side given as R*, mirrored for L when missing. hands[s]: (blade way, towards the wrist) at rest."""
    J={k:np.array(v,float) for k,v in J.items()}
    for k in list(J):
        if k[0]=='R' and 'L'+k[1:] not in J: J['L'+k[1:]]=J[k]*[-1,1,1]
    F={n:frame(J[n],X,Y) for n in('Hips','Belly','Chest','Neck','Head')}
    for s in 'LR':
        a,b,c,g=J[s+'Arm'],J[s+'Fore'],J[s+'Hand'],J[s+'Grip']; hinge=np.cross(a-b,c-b); hinge=hinge if hinge@X>0 else -hinge
        F[s+'Collar']=frame(J[s+'Collar'],X,Y); F[s+'Arm']=frame(a,hinge,a-b); F[s+'Fore']=frame(b,hinge,b-c)
        # A hand's X is the way its blade points, and Y goes back to the wrist.
        F[s+'Hand']=frame(c,np.array(hands[s],float),c-g); F[s+'Grip']=F[s+'Hand'].copy(); F[s+'Grip'][:3,3]=g
        t,k,f=J[s+'Thigh'],J[s+'Shin'],J[s+'Foot']; F[s+'Thigh']=frame(t,X,t-k); F[s+'Shin']=frame(k,X,k-f); F[s+'Foot']=frame(f,X,Y); F[s+'Toe']=frame(J[s+'Toe'],X,Y)
    return F
TAIL=dict(Hips='Belly',Belly='Chest',Chest='Neck',Neck='Head',LCollar='LArm',LArm='LFore',LFore='LHand',LHand='LGrip',LThigh='LShin',LShin='LFoot',LFoot='LToe',RCollar='RArm',RArm='RFore',RFore='RHand',RHand='RGrip',RThigh='RShin',RShin='RFoot',RFoot='RToe')
def heat(V,T,F,weld=1e-4,voxel=.012):
    """Weights for each vertex by Blender's bone heat; a corner it leaves out takes its nearest neighbour's."""
    import bpy; from scipy.spatial import cKDTree
    bpy.ops.wm.read_factory_settings(use_empty=True); C=bpy.context
    _,first,w=np.unique(np.round(V/weld).astype(int),axis=0,return_index=True,return_inverse=True); w=w.ravel(); t=w[T]; t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]
    m=bpy.data.meshes.new('b'); m.from_pydata(V[first].tolist(),[],t.tolist()); m.validate(); o=bpy.data.objects.new('b',m); C.collection.objects.link(o)
    # The heat needs one closed skin: a cast of the body in small cubes, whose weights the body then takes.
    r=o.modifiers.new('r','REMESH'); r.mode='VOXEL'; r.voxel_size=voxel; dg=C.evaluated_depsgraph_get(); cast=bpy.data.meshes.new_from_object(o.evaluated_get(dg),depsgraph=dg); q=np.array([x.co[:] for x in cast.vertices]); cast.calc_loop_triangles(); t=np.array([x.vertices[:] for x in cast.loop_triangles]); from isl import islands; _,l=islands(q,t,1e-6); big=l==np.bincount(l).argmax(); t=t[big[t].all(1)]; u=np.unique(t); back=np.zeros(len(q),int); back[u]=np.arange(len(u)); cast=bpy.data.meshes.new('c'); cast.from_pydata((q[u]*10).tolist(),[],back[t].tolist()); o=bpy.data.objects.new('c',cast); C.collection.objects.link(o)
    a=bpy.data.armatures.new('a'); A=bpy.data.objects.new('a',a); C.collection.objects.link(A); C.view_layer.objects.active=A; bpy.ops.object.mode_set(mode='EDIT')
    for n in ORDER:
        if n.endswith('Grip'): continue
        e=a.edit_bones.new(n); h=F[n][:3,3]; e.head=h*10; e.tail=(F[TAIL[n]][:3,3] if n in TAIL else h+([0,.16,0] if n=='Head' else [0,0,-.08]))*10
    bpy.ops.object.mode_set(mode='OBJECT'); o.select_set(True); A.select_set(True); C.view_layer.objects.active=A; bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    co=np.array([x.co[:] for x in o.data.vertices])/10; W=np.zeros((len(co),len(ORDER))); names=[g.name for g in o.vertex_groups]
    for v in o.data.vertices:
        for g in v.groups: W[v.index,ORDER.index(names[g.group])]=g.weight
    s=W.sum(1); ok=s>1e-3; print('cast',len(s),'left out',(~ok).sum()); W=W[ok]/s[ok][:,None]; d,k=cKDTree(co[ok]).query(V,k=6); u=1/(d+1e-3); u/=u.sum(1,keepdims=True); return (W[k]*u[...,None]).sum(1)
def four(W):
    o=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,o,1); w[w<.02]=0; return o,w/w.sum(1,keepdims=True)
def normals(V,T,deg=50,weld=1e-4):
    """Smooth normals, one for each vertex, that keep an edge sharper than `deg`."""
    _,w=np.unique(np.round(V/weld).astype(int),axis=0,return_inverse=True); w=w.ravel(); fn=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); L=np.linalg.norm(fn,axis=1,keepdims=True); fu=fn/np.maximum(L,1e-12); c=np.cos(np.radians(deg))
    from collections import defaultdict; at=defaultdict(list)
    for f,t in enumerate(T):
        for v in t: at[w[v]].append(f)
    N=np.zeros_like(V); mine=np.zeros_like(V)
    for f,t in enumerate(T):
        for v in t: mine[v]+=fn[f]
    mu=mine/np.maximum(np.linalg.norm(mine,axis=1,keepdims=True),1e-12)
    for v in range(len(V)):
        fs=at[w[v]]
        if fs: k=fu[fs]@mu[v]>c; N[v]=fn[fs][k].sum(0) if k.any() else mine[v]
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
def smaller(m,ratio):
    """The same body with fewer triangles; weights and picture places are kept."""
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); V,T,U,W=m['v'],m['t'],m['uv'],m['w']
    _,first,w=np.unique(np.round(V/1e-5).astype(int),axis=0,return_index=True,return_inverse=True); w=w.ravel(); t=w[T]; ok=(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2]); t=t[ok]; T=T[ok]
    _,q=np.unique(np.sort(t,1),axis=0,return_index=True); q=np.sort(q); t=t[q]; T=T[q]
    b=bpy.data.meshes.new('b'); b.from_pydata(V[first].tolist(),[],t.tolist()); u=b.uv_layers.new(name='u'); u.data.foreach_set('uv',U[T.ravel()].ravel()); o=bpy.data.objects.new('b',b); bpy.context.collection.objects.link(o)
    for k,n in enumerate(ORDER):
        g=o.vertex_groups.new(name=n); 
        for i in np.nonzero(W[first][:,k]>.01)[0]: g.add([int(i)],float(W[first][i,k]),'REPLACE')
    d=o.modifiers.new('d','DECIMATE'); d.ratio=ratio; d.use_collapse_triangulate=True; dg=bpy.context.evaluated_depsgraph_get(); e=bpy.data.meshes.new_from_object(o.evaluated_get(dg),preserve_all_data_layers=True,depsgraph=dg); e.calc_loop_triangles()
    vi=np.array([l.vertex_index for l in e.loops]); uv=np.array([x.uv[:] for x in e.uv_layers[0].data]); co=np.array([x.co[:] for x in e.vertices]); w2=np.zeros((len(co),len(ORDER)))
    for v in e.vertices:
        for g in v.groups: w2[v.index,g.group]=g.weight
    w2/=np.maximum(w2.sum(1,keepdims=True),1e-9); L=np.array([x.loops[:] for x in e.loop_triangles]); _,f,inv=np.unique(np.concatenate([vi[:,None],np.round(uv*4096)],1).astype(int),axis=0,return_index=True,return_inverse=True)
    r=dict(v=co[vi[f]],uv=uv[f],w=w2[vi[f]],t=inv.ravel()[L]); r['n']=normals(r['v'],r['t']); return r
def quat(m):
    from scipy.spatial.transform import Rotation as Q; return Q.from_matrix(m[:3,:3]).as_quat()
def png(img,q=None):
    b=io.BytesIO(); img.save(b,'JPEG',quality=q) if q else img.save(b,'PNG'); return b.getvalue()
BENDS=dict(Belly=(20,20,15),Chest=(20,25,15),Neck=(15,25,12),Head=(20,30,15),Collar=(10,10,15),Arm=(70,40,60),Fore=(70,10,10),Hand=(30,20,20),Thigh=(55,15,20),Shin=(60,0,0),Foot=(25,10,10),Toe=(20,0,0))
def poses(V,W,F,count=14,seed=2):
    """The body as it rests, and in poses by chance about as far as its joints go: what is seen in them is seen in a fight."""
    from scipy.spatial.transform import Rotation as Q; rng=np.random.default_rng(seed); up={b:a for a,b in TAIL.items()}; up.update(LCollar='Chest',RCollar='Chest',LThigh='Hips',RThigh='Hips'); yield V
    for _ in range(count):
        M={}; out=np.zeros_like(V)
        for k,n in enumerate(ORDER):
            b=BENDS.get(n.lstrip('LR') if n[1:] in BENDS else n,(0,0,0)); R=np.eye(4); R[:3,:3]=Q.from_euler('xyz',np.clip(rng.normal(size=3)*.6,-1,1)*b,degrees=True).as_matrix(); own=F[n]@R@np.linalg.inv(F[n]); M[n]=M[up[n]]@own if n in up else own
            on=W[:,k]>0; out[on]+=W[on,k:k+1]*(V[on]@M[n][:3,:3].T+M[n][:3,3])
        yield out
def seen(m,F):
    """Which triangles anybody ever sees, and which of them from behind: lines go out from each side of each, in each pose, and
    one that meets nothing ends in an eye."""
    import bpy; from mathutils.bvhtree import BVHTree; rng=np.random.default_rng(1); V,T=m['v'],m['t']; free=np.zeros((2,len(T)),int); spots=np.array([[1,1,1],[4,1,1],[1,4,1],[1,1,4]],float); spots/=spots.sum(1,keepdims=True); t=T.tolist()
    for P in poses(V,m['w'],F,9):
        tree=BVHTree.FromPolygons(P.tolist(),t); c=P[T]; n=np.cross(c[:,1]-c[:,0],c[:,2]-c[:,0]); n/=np.maximum(np.linalg.norm(n,axis=1),1e-15)[:,None]
        for w in spots:
            at=np.einsum('k,nkd->nd',w,c)
            for side,s in enumerate((1,-1)):
                d=rng.normal(size=(len(T),3)); d/=np.linalg.norm(d,axis=1,keepdims=True); k=(d*n).sum(1)*s; d=np.where((k<0)[:,None],-d,d); ok=abs(k)>.15; o=at+n*s*2e-4
                free[side]+=np.array([g and tree.ray_cast(a,b)[0] is None for a,b,g in zip(o.tolist(),d.tolist(),ok)])
    return free[0]>0,free[1]>0
def bared(m,F):
    """Without what nobody ever sees: the head in a hood, the body in a coat. Fewer triangles, and nothing to show through.
    What touches a seen one stays too: a line by chance misses a narrow crack, and the wall behind him showed under his chin."""
    f,b=seen(m,F); at=np.unique(np.round(m['v']/1e-4).astype(int),axis=0,return_inverse=True)[1].ravel()[m['t']]; near=np.zeros(at.max()+1,bool); near[at[f|b]]=True; T=m['t'][near[at].any(1)]; u,i=np.unique(T,return_inverse=True); print('  of',len(m['t']),'triangles kept',len(T)); return dict({k:a[u] for k,a in m.items() if k!='t'},t=i.reshape(-1,3))
def lined(m,F):
    """Roblox draws only the front of a triangle: what is seen from behind, as the inside of a coat, gains its own back, and so do those beside it."""
    V,T=m['v'],m['t']; at=np.unique(np.round(V/1e-4).astype(int),axis=0,return_inverse=True)[1].ravel()[T]; near=np.zeros(at.max()+1,bool); near[at[seen(m,F)[1]]]=True; b=T[near[at].sum(1)>1][:,::-1]; u,i=np.unique(b,return_inverse=True); r={k:np.concatenate([a,a[u]]) for k,a in m.items() if k!='t'}; r['n'][len(V):]*=-1; r['t']=np.concatenate([T,i.reshape(-1,3)+len(V)]); print('  lined',len(b)); return r
class File:
    """Writes one .glb: a skeleton whose joints all hang from `root`, skinned shapes, and still ones beside them."""
    def __init__(s): s.b=b''; s.views=[]; s.acc=[]; s.nodes=[]; s.meshes=[]; s.mats=[]; s.img=[]; s.top=[]; s.skins=[]
    def put(s,a,kind,comp,target=None,bounds=False):
        s.b+=b'\0'*(-len(s.b)%4); v=dict(buffer=0,byteOffset=len(s.b),byteLength=a.nbytes)
        if target: v['target']=target
        s.b+=a.tobytes(); s.views.append(v); d=dict(bufferView=len(s.views)-1,componentType=comp,count=len(a),type=kind)
        if bounds: d.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        s.acc.append(d); return len(s.acc)-1
    def picture(s,img,q=None):
        s.b+=b'\0'*(-len(s.b)%4); d=png(img,q); s.views.append(dict(buffer=0,byteOffset=len(s.b),byteLength=len(d))); s.b+=d; s.img.append(dict(bufferView=len(s.views)-1,mimeType='image/jpeg' if q else 'image/png')); return len(s.img)-1
    def look(s,name,color,normal,orm):
        t=[dict(index=s.picture(i,94)) for i in(color,orm,normal)]; s.mats.append(dict(name=name,pbrMetallicRoughness=dict(baseColorTexture=t[0],metallicRoughnessTexture=t[1]),normalTexture=t[2])); return len(s.mats)-1
    def skeleton(s,F):
        s.F=F; kids=[]
        for n in ORDER: m=F[n]; s.nodes.append(dict(name=n,translation=(m[:3,3]*STUDS).tolist(),rotation=quat(m).tolist())); kids.append(len(s.nodes)-1)
        s.nodes.append(dict(name='root',children=kids)); s.top.append(len(s.nodes)-1); inv=[]
        for n in ORDER: m=F[n].copy(); m[:3,3]*=STUDS; i=np.linalg.inv(m).T; i[:3,3]=0; i[3,3]=1; inv.append(i)
        inv.append(np.eye(4)); s.skins.append(dict(joints=kids+[len(s.nodes)-1],skeleton=len(s.nodes)-1,inverseBindMatrices=s.put(np.array(inv,'f4').reshape(-1,16),'MAT4',5126)))
    def shape(s,name,m,mat,points={},skin=True):
        if skin: m=lined(bared(m,s.F),s.F)
        at=dict(POSITION=s.put((m['v']*STUDS).astype('f4'),'VEC3',5126,34962,True),NORMAL=s.put(m['n'].astype('f4'),'VEC3',5126,34962),TEXCOORD_0=s.put(m['uv'].astype('f4'),'VEC2',5126,34962))
        if skin: j,w=four(m['w']); at.update(JOINTS_0=s.put(j.astype('u2'),'VEC4',5123,34962),WEIGHTS_0=s.put(w.astype('f4'),'VEC4',5126,34962))
        s.meshes.append(dict(name=name,primitives=[dict(attributes=at,indices=s.put(m['t'].astype('u4').ravel(),'SCALAR',5125,34963),material=mat)])); n=dict(name=name,mesh=len(s.meshes)-1)
        if skin: n['skin']=0
        kids=[]
        for k,p in points.items(): s.nodes.append(dict(name=k,translation=(np.array(p)*STUDS).tolist())); kids.append(len(s.nodes)-1)
        if kids: n['children']=kids
        s.nodes.append(n); s.top.append(len(s.nodes)-1)
    def write(s,path):
        d=dict(asset=dict(version='2.0',generator='make/rig.py'),scene=0,scenes=[dict(nodes=s.top)],nodes=s.nodes,meshes=s.meshes,accessors=s.acc,bufferViews=s.views,buffers=[dict(byteLength=len(s.b)+(-len(s.b)%4))])
        if s.mats: d.update(materials=s.mats,textures=[dict(source=i) for i in range(len(s.img))],images=s.img)
        if s.skins: d['skins']=s.skins
        j=json.dumps(d).encode(); j+=b' '*(-len(j)%4); b=s.b+b'\0'*(-len(s.b)%4); open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(b))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b); print(path,len(b)//1024,'KB')
def curl(v,K,d,n,R,most):
    """Bends what lies past K along d round an axis R towards the palm n: a hand closes."""
    p=v-K; a=p@d; h=p@n; k=np.cross(d,n); side=(p@k)[:,None]*k; th=np.minimum(np.maximum(a,0)/R,most); rest=np.maximum(a-most*R,0); r=(R-h)
    out=K+n*R+side-n*(r*np.cos(th))[:,None]+d*(r*np.sin(th))[:,None]+(d*np.cos(th)[:,None]+n*np.sin(th)[:,None])*rest[:,None]; return np.where((a>0)[:,None],out,v)
