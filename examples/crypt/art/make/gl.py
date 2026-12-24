"""Reads a .glb: joints and clips. clip(name,fps) -> world positions and rotations of every node, frame by frame."""
import json,struct,numpy as np
CT={5120:'i1',5121:'u1',5122:'i2',5123:'u2',5125:'u4',5126:'f4'}; NC=dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4,MAT4=16)
def qm(q):
    x,y,z,w=np.moveaxis(q/np.linalg.norm(q,axis=-1,keepdims=True),-1,0); return np.moveaxis(np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]]),(0,1),(-2,-1))
class GLB:
    def __init__(s,f):
        b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; s.j=json.loads(b[20:20+n]); s.b=b[28+n:]; s.nodes=s.j['nodes']; s.names=[x.get('name','') for x in s.nodes]; s.par=[-1]*len(s.nodes)
        for i,x in enumerate(s.nodes):
            for c in x.get('children',[]): s.par[c]=i
        s.order=[]; st=[i for i,p in enumerate(s.par) if p<0]
        while st: i=st.pop(); s.order.append(i); st+=s.nodes[i].get('children',[])
        s.anims={a['name']:a for a in s.j.get('animations',[])}
    def acc(s,i):
        a=s.j['accessors'][i]; v=s.j['bufferViews'][a['bufferView']]; t=np.dtype(CT[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0)
        if st and st!=t.itemsize*c: r=np.stack([np.frombuffer(s.b,t,c,o+k*st) for k in range(a['count'])])
        else: r=np.frombuffer(s.b,t,a['count']*c,o).reshape(a['count'],c)
        if a.get('normalized'): r=r/np.iinfo(t).max
        return r
    def trs(s,i,n):
        x=s.nodes[i]
        if 'matrix' in x:
            m=np.array(x['matrix']).reshape(4,4).T; sc=np.linalg.norm(m[:3,:3],axis=0); return np.tile(m[:3,3],(n,1)),np.tile(m[:3,:3]/sc,(n,1,1)),np.tile(sc,(n,1))
        return np.tile(np.array(x.get('translation',[0,0,0]),float),(n,1)),np.tile(qm(np.array(x.get('rotation',[0,0,0,1]),float)),(n,1,1)),np.tile(np.array(x.get('scale',[1,1,1]),float),(n,1))
    def clip(s,name=None,fps=60):
        ch={}; end=0
        if name:
            a=s.anims[name]
            for c in a['channels']:
                sm=a['samplers'][c['sampler']]; t=s.acc(sm['input'])[:,0]; v=s.acc(sm['output']); v=v[1::3] if sm.get('interpolation')=='CUBICSPLINE' else v; ch[c['target']['node'],c['target']['path']]=(t,v); end=max(end,t[-1])
        n=int(end*fps)+1; T=np.arange(n)/fps; P=np.zeros((n,len(s.nodes),3)); M=np.zeros((n,len(s.nodes),3,3))
        for i in s.order:
            t,r,sc=s.trs(i,n)
            def at(path):
                k,v=ch[i,path]; v=np.array(v,float)
                if path=='rotation':
                    for q in range(1,len(v)):
                        if v[q]@v[q-1]<0: v[q]*=-1
                return np.stack([np.interp(T,k,v[:,c]) for c in range(v.shape[1])],1)
            if (i,'translation') in ch: t=at('translation')
            if (i,'rotation') in ch: r=qm(at('rotation'))
            if (i,'scale') in ch: sc=at('scale')
            L=r*sc[:,None,:]; p=s.par[i]
            if p<0: P[:,i]=t; M[:,i]=L
            else: P[:,i]=P[:,p]+np.einsum('nij,nj->ni',M[:,p],t); M[:,i]=M[:,p]@L
        R=M/np.linalg.norm(M,axis=2,keepdims=True); return P,R
