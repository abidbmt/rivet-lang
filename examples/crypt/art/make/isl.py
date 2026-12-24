import sys;  from gl import *
def mesh(f,k=1.0,mid=(0,0,0)):
    g=GLB(f); out=[]
    P,M=g.clip()
    for i,n in enumerate(g.nodes):
        if 'mesh' not in n: continue
        # world matrix with scale
        t,r,s=g.trs(i,1); W=np.eye(4); L=r[0]*s[0]; W[:3,:3]=L; W[:3,3]=t[0]; p=g.par[i]
        while p>=0:
            t,r,s=g.trs(p,1); A=np.eye(4); A[:3,:3]=r[0]*s[0]; A[:3,3]=t[0]; W=A@W; p=g.par[p]
        for pr in g.j['meshes'][n['mesh']]['primitives']:
            a=pr['attributes']; v=g.acc(a['POSITION']).astype(float); v=v@W[:3,:3].T+W[:3,3]; uv=g.acc(a['TEXCOORD_0']).astype(float); ix=g.acc(pr['indices'])[:,0].astype(int).reshape(-1,3); nr=g.acc(a['NORMAL']).astype(float)@np.linalg.inv(W[:3,:3]); nr/=np.maximum(np.linalg.norm(nr,axis=1,keepdims=True),1e-9)
            out.append(dict(node=g.names[i],mat=pr.get('material'),v=v,uv=uv,i=ix,n=nr,g=g,a=a))
    return g,out
def islands(v,ix,tol=1e-4):
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    _,w=np.unique(np.round(v/tol).astype(int),axis=0,return_inverse=True); w=w.ravel(); e=np.concatenate([w[ix[:,[0,1]]],w[ix[:,[1,2]]]]); n=w.max()+1
    c,l=cc(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(n,n)),directed=False); return c,l[w]
if __name__=='__main__':
    f,H=sys.argv[1],float(sys.argv[2]); g,ms=mesh(f); allv=np.vstack([m['v'] for m in ms]); lo,hi=allv.min(0),allv.max(0); print(lo,hi,'yup'); k=H/(hi[1]-lo[1])
    for m in ms:
        v=(m['v']-[0,lo[1],0])*k; c,l=islands(m['v'],m['i'],1e-4/k); print(m['node'],m['mat'],len(v),len(m['i']),'islands',c)
        for q in np.argsort(-np.bincount(l))[:60]:
            s=v[l==q]; print('  ',q,len(s),s.min(0).round(2),s.max(0).round(2),'uv',m['uv'][l==q].min(0).round(2),m['uv'][l==q].max(0).round(2))
