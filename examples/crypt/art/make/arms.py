"""Swords by script, and shields: the kite of "Knight with spear and shield" by mykola (fedotov2002nikolai), CC BY 4.0,
https://sketchfab.com/3d-models/f38944bdd22b45b5aad63ea553b2d8f2, and the round one of "Viking/Medieval Game Character" by CGenesis, CC BY 4.0,
https://sketchfab.com/3d-models/a9e99a47d2a24957ab6c08c9e57ad48c. A thing's middle is where the hand holds it."""
import os; WORK=os.environ.get('WORK','work')
import sys;  from isl import *; from rig import *; from PIL import Image
def smooth(m,deg=40): m['n']=normals(m['v'],m['t'],deg); return m
def sword(blade=1.0,wide=.05,steel=(.12,.06,.3,.16),leather=(.62,.02,.72,.1),grip=.105,guard=.18,ragged=0,seed=1):
    """The grip about 0, the point at -blade on Z. `steel` and `leather` are places in the picture."""
    V,T,U=[],[],[]; rng=np.random.default_rng(seed)
    def add(v,t,uv): b=len(V); V.extend(v); T.extend([[b+i for i in q] for q in t]); U.extend(uv)
    def box(lo,hi,uv,taper=1.0):
        lo,hi=np.array(lo,float),np.array(hi,float); c=(lo+hi)/2; h=(hi-lo)/2
        for ax in range(3):
            for s in(-1,1):
                a,b=[k for k in range(3) if k!=ax]; q=[]
                for i,j in((-1,-1),(1,-1),(1,1),(-1,1)):
                    p=c.copy(); p[ax]+=s*h[ax]; p[a]+=i*h[a]; p[b]+=j*h[b]; q.append(p)
                n=np.cross(q[1]-q[0],q[2]-q[0])[ax]*s; t=[(0,1,2),(0,2,3)] if n>0 else [(0,2,1),(0,3,2)]; u0,v0,u1,v1=uv; add([x.tolist() for x in q],t,[(u0,v0),(u1,v0),(u1,v1),(u0,v1)])
    def turned(rs,zs,n,uv,flat=1.0):
        v=[];uvs=[];t=[];u0,v0,u1,v1=uv
        for i,(r,z) in enumerate(zip(rs,zs)):
            for k in range(n+1): a=2*np.pi*k/n; v.append((r*np.cos(a)*flat,r*np.sin(a),z)); uvs.append((u0+(u1-u0)*k/n,v0+(v1-v0)*i/(len(rs)-1)))
        for i in range(len(rs)-1):
            for k in range(n): p=i*(n+1)+k; q=p+n+1; t+=[(p,p+1,q),(p+1,q+1,q)] if zs[-1]>zs[0] else [(p,q,p+1),(p+1,q,q+1)]
        add(v,t,uvs)
    # The guard lies along the edges, or the hand seems to lead with the flat; grip and pommel are flat the same way.
    g=grip/2; turned([.0135,.016,.0155,.0145,.013],[-g,-g*.4,0,g*.6,g],8,leather,flat=.65); turned([.0135,.024,.026,.019,.004],[g,g+.012,g+.026,g+.042,g+.047],10,steel,flat=.65); box((-.009,-guard/2,-g-.017),(.009,guard/2,-g),steel)
    # The blade: a flat diamond with a hollow down its middle; its edges are on Y.
    a=-g-.018; n=9; rows=[]; u0,v0,u1,v1=steel
    for i in range(n+1):
        s=i/n; z=a+(-blade-a)*s; w=wide/2*(1-.38*s)*(1 if s<.86 else max((1-s)/.14,0)**.6); d=.0045*(1-.45*s)*(1 if s<.93 else max((1-s)/.07,0)); f=.55 if s<.7 else 1; e=1-ragged*rng.random()*(0<i<n); e2=1-ragged*rng.random()*(0<i<n); rows.append((z,w,d,f,e,e2))
    for side in(1,-1):
        v=[];uv=[];t=[]
        for i,(z,w,d,f,e,e2) in enumerate(rows):
            for y,x,q in((-w*e,0,0),(-w*.32,d,.35),(0,d*f,.5),(w*.32,d,.65),(w*e2,0,1)): v.append((side*x,y,z)); uv.append((u0+(u1-u0)*q,v0+(v1-v0)*i/n))
        for i in range(n):
            for k in range(4): p=i*5+k; q=p+5; t+=[(p,q,p+1),(p+1,q,q+1)] if side>0 else [(p,p+1,q),(p+1,q+1,q)]
        add(v,t,uv)
    V=np.array(V,float); T=np.array(T); f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); ok=np.linalg.norm(f,axis=1)>1e-12; m=dict(v=V,t=T[ok],uv=np.array(U)); return smooth(m,35)
def pics(name,ids): return [Image.open(WORK+f'/tex/{name}_{i}.png').convert('RGB') for i in ids]
def kite(high=1.02):
    g,ms=mesh(WORK+'/obja/glb/f38944bd.glb'); m=ms[10]; v=m['v']; c=(v.min(0)+v.max(0))/2; v=(v-c)*high/np.ptp(v[:,1])*[-1,1,-1]; i=m['i']
    # The hand is a palm's width behind the board, a little above its middle.
    v=v-[0,high*.12,-.0]; back=v[:,2].max(); v[:,2]-=back+.0; r=dict(v=v,t=i,uv=m['uv']%1.0); r=smooth(r,45); return r,pics('f38944bd',(30,32,31))
if __name__=='__main__':
    s=sword(); print(s['v'].min(0),s['v'].max(0),len(s['t'])); k,p=kite(); print(k['v'].min(0),k['v'].max(0)); f=File(); f.shape('Shield',k,f.look('Shield',p[0],p[1],p[2]),skin=False); f.write(WORK+'/make/out/kite.glb')
