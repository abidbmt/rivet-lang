import numpy as np, re
def load(f):
    t=open(f).read().split('MOTION'); names=[];par=[];off=[];ch=[];st=[];cur=-1
    for l in t[0].splitlines():
        w=l.split()
        if not w: continue
        if w[0] in('ROOT','JOINT'): names.append(' '.join(w[1:])); par.append(cur); off.append(None); ch.append([]); cur=len(names)-1
        elif w[0]=='End': names.append(names[cur]+'_end'); par.append(cur); off.append(None); ch.append([]); cur=len(names)-1
        elif w[0]=='OFFSET': off[cur]=[float(x) for x in w[1:4]]
        elif w[0]=='CHANNELS': ch[cur]=w[2:]
        elif w[0]=='}': cur=par[cur]
    m=t[1].split('\n'); fps=1/float(re.search(r'Frame Time:\s*([\d.]+)',t[1])[1]); D=np.array([[float(x) for x in l.split()] for l in m if l.strip() and l.strip()[0] in '-0123456789'])
    n=len(D); P=np.zeros((n,len(names),3)); R=np.zeros((n,len(names),3,3)); k=0
    def rot(a,x):
        a=np.radians(a); c,s=np.cos(a),np.sin(a); o=np.zeros_like(a); i=np.ones_like(a)
        m={'X':[[i,o,o],[o,c,-s],[o,s,c]],'Y':[[c,o,s],[o,i,o],[-s,o,c]],'Z':[[c,-s,o],[s,c,o],[o,o,i]]}[x]; return np.moveaxis(np.array(m),-1,0)
    for j in range(len(names)):
        L=np.tile(np.eye(3),(n,1,1)); T=np.tile(np.array(off[j]),(n,1))
        pos=[c for c in ch[j] if 'position' in c]
        if pos and par[j]<0: T=np.zeros((n,3))
        for c in ch[j]:
            v=D[:,k];k+=1
            if 'position' in c:
                if par[j]<0: T[:,'XYZ'.index(c[0])]=v
            else: L=L@rot(v,c[0])
        p=par[j]
        if p<0: P[:,j]=T;R[:,j]=L
        else: P[:,j]=P[:,p]+np.einsum('nij,nj->ni',R[:,p],T);R[:,j]=R[:,p]@L
    return names,par,P,R,fps
