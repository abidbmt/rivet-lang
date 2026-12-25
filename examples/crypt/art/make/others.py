"""The skeleton, the shield-bearer and the brute. Each is on the same 23 joints as the knight.
Skeleton: "Skeleton" by soidev. Shield-bearer: "Strong Knight" by DJMaesen, with the round shield of "Viking/Medieval Game Character" by CGenesis. Brute: "Troll" by SJunior3d. All CC BY 4.0."""
import os; WORK=os.environ.get('WORK','work')
import sys,io,pickle;  from worn import *; from isl import islands; import arms; from scipy.spatial import cKDTree
FLIP=np.array([-1,1,-1.]); O=ORDER.index; KN=Image.open(WORK+'/tex/cfb5bf83_0.png').convert('RGB'); KNN=Image.open(WORK+'/tex/cfb5bf83_2.png').convert('RGB'); KNR=Image.open(WORK+'/tex/cfb5bf83_1.png').convert('RGB')
def lum(a): return a[...,:3]@np.array([.3,.59,.11],'f4')
def dyed(im,to,base,lo=.35,hi=1.7,only=None):
    a=np.asarray(im.convert('RGB'),'f4'); c=np.array(to,'f4')*np.clip(lum(a)/base,lo,hi)[...,None]; o=c if only is None else a*(1-only[...,None])+c*only[...,None]; return Image.fromarray(np.clip(o,0,255).astype('u1'))
def spot(uv,at,size,whole): return (uv*size+np.array(at))/whole
def fist(m,mask,K,d,n,R,most=3.6): m['v'][mask]=curl(m['v'][mask],np.array(K,float),unit(np.array(d,float)),unit(np.array(n,float)),R,most)
def steel(at,size,whole,rect): return tuple((np.array(rect)*size+np.array([at[0],at[1]]*2))/whole)
def save(name,m,F,look,others,ratios):
    f=File(); mat=f.look(name.title(),*look); f.skeleton(F); m['n']=normals(m['v'],m['t'])
    for n,r in zip(('Near','Middle','Far'),ratios): q=m if r>=1 else smaller(m,r); f.shape(n,q,mat); print(name,n,len(q['t']))
    for n,q in others.items(): f.shape(n,q,mat,skin=False); print(name,n,len(q['t']),q['v'].min(0).round(2),q['v'].max(0).round(2))
    f.write(WORK+f'/make/out/{name}.glb')
def ragged(rings,uv,seed,weights,folds=7):
    """Torn cloth: rings of (height, radius beside, radius ahead, middle z); a hem that is torn."""
    rng=np.random.default_rng(seed); NC=40; NR=len(rings); V,U,Q=[],[],[]; hem=np.interp(np.arange(NC),np.arange(0,NC,2),rng.random(NC//2)); hem=(hem*(rng.random(NC)*.5+.6)); 
    for i,(y,rx,rz,z0) in enumerate(rings):
        q=i/(NR-1)
        for k in range(NC+1):
            a=2*np.pi*k/NC; w=1+.09*q*np.sin(folds*a)+.03*q*np.sin(13*a+1); yy=y+(q**4)*hem[k%NC]*.2*(rings[0][0]-rings[-1][0]); V.append((rx*w*np.sin(a),yy,z0-rz*w*np.cos(a))); U.append((uv[0]+(uv[2]-uv[0])*(k/NC),uv[1]+(uv[3]-uv[1])*q)); Q.append(q)
    T=[]
    for i in range(NR-1):
        for k in range(NC): p=i*(NC+1)+k; n=p+NC+1; T+=[(p,n+1,n),(p,p+1,n+1)]
    V=np.array(V); T=np.array(T); f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); o=V[T].mean(1); o[:,1]=0
    if (f*o).sum()<0: T=T[:,::-1]
    I=V.copy(); I[:,[0,2]]*=.97; n=len(V); W=weights(V,np.array(Q)); return dict(v=np.vstack([V,I]),t=np.vstack([T,T[:,::-1]+n]),uv=np.array(U+U),w=np.vstack([W,W]))
def add(a,b): n=len(a['v']); return dict(v=np.vstack([a['v'],b['v']]),t=np.vstack([a['t'],b['t']+n]),uv=np.vstack([a['uv'],b['uv']]),w=np.vstack([a['w'],b['w']]))
def skirt(V,q,hip=.95,deep=.3,most=.95):
    W=np.zeros((len(V),len(ORDER))); s=np.clip((hip-V[:,1])/deep,0,1)*most; mid=np.clip(abs(V[:,0])/.1,0,1); a=np.where(V[:,0]>0,O('RThigh'),O('LThigh')); b=np.where(V[:,0]>0,O('LThigh'),O('RThigh')); r=np.arange(len(V)); W[:,O('Hips')]=1-s; W[r,a]+=s*(.5+.5*mid); W[r,b]+=s*(.5-.5*mid); return W
def skeleton():
    g,ms=mesh(WORK+'/obja/glb/b8e05af2.glb'); m=ms[0]; k=1.75/np.ptp(m['v'][:,1]); V=(m['v']-[0,m['v'][:,1].min(),0])*k; c,l=islands(m['v'],m['i'],1e-4/k); V=V*FLIP; V0=V.copy(); T=m['i']; uv=inside(m['uv'],T)
    J=dict(Hips=(0,.94,0),Belly=(0,1.05,.035),Chest=(0,1.17,.045),Neck=(0,1.5,.03),Head=(0,1.6,.01),RCollar=(.02,1.45,.0),RArm=(.165,1.425,.03),RFore=(.222,1.125,.012),RHand=(.27,.848,.0),RGrip=(.3,.773,-.0385),RThigh=(.12,.885,-.035),RShin=(.085,.49,-.02),RFoot=(.085,.055,.0),RToe=(.095,.015,-.1))
    W=np.zeros((len(V),len(ORDER))); y=V[:,1]
    for q in range(c):
        s=l==q; C=V[s].mean(0); x=abs(C[0]); S='R' if C[0]>0 else 'L'; big=s.sum()
        if big>5000:
            a=np.clip((y[s]-1.05)/.12,0,1); b=np.clip((y[s]-1.0)/.08,0,1); n=np.clip((y[s]-1.48)/.05,0,1); h=np.clip((y[s]-1.57)/.03,0,1); W[s,O('Hips')]=1-b; W[s,O('Belly')]=b*(1-a); W[s,O('Chest')]=a*(1-n); W[s,O('Neck')]=n*(1-h); W[s,O('Head')]=h; continue
        if x<.075 and C[1]>1.5: j='Head'
        elif q in(31,114,32,107): j=S+'Collar'
        elif q in(29,142): j=S+'Arm'
        elif q in(27,143,14,144): j=S+'Fore'
        elif x>.2 and C[1]<.87: j=S+'Hand'
        elif q in(30,113): j=S+'Thigh'
        elif q in(43,112,35,129,53,115): j=S+'Shin'
        elif C[1]<.08: j=S+('Toe' if C[2]<-.1 else 'Foot')
        elif C[1]<1.06: j='Hips'
        else: j='Chest'
        W[s,O(j)]=1
    # Thin bones a little thicker, so that they show in a dark hall.
    N=normals(V,T,180); limb=W[:,[O(a+b) for a in 'LR' for b in('Arm','Fore','Thigh','Shin','Hand')]].sum(1); V=V+N*(.0045*limb+.002)[:,None]
    m=dict(v=V,t=T,uv=spot(uv,(0,0),1024,2048),w=W)
    # Each finger is bent at its joints, bone by bone: round a grip on the right, half open on the left.
    mids=np.array([V0[l==q].mean(0) for q in range(c)])
    def bone(q,s): return l==(q if s>0 else int(np.argmin(np.linalg.norm(mids-mids[q]*[-1,1,1],axis=1))))
    for s,close,over in((1,(80,172,235),(80,12,8)),(-1,(22,58,88),(25,15,20))):
        for chain,turns in(((5,4,3),close),((10,9,8),close),((18,17,16),close),((24,23,22),close),((2,1,0),over)):
            at=None
            for q,a in zip(chain,turns):
                b=bone(q,s); old=V[b].copy(); top=old[old[:,1]>old[:,1].max()-.004].mean(0); low=old[old[:,1]<old[:,1].min()+.004].mean(0); a=np.radians(a); R=np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])
                at=top if at is None else at; m['v'][b]=(old-top)@R.T+at; at=(low-top)@R.T+at
    rag=(1034/2048,10/2048,2038/2048,1014/2048); half=(rag[0],rag[1],rag[2],(rag[1]+rag[3])/2); m=add(m,ragged([(1.0,.165,.115,-.01),(.94,.19,.145,-.012),(.85,.215,.165,-.02),(.75,.215,.17,-.022),(.66,.215,.17,-.024),(.56,.22,.175,-.024)],half,4,lambda V,q:skirt(V,q,.97,.2,1)))
    def cape(V,q):
        W=np.zeros((len(V),len(ORDER))); a=np.clip((abs(V[:,0])-.1)/.12,0,1)*.55*np.clip(q*2,0,1); r=np.arange(len(V)); W[:,O('Chest')]=1-a; W[r,np.where(V[:,0]>0,O('RArm'),O('LArm'))]=a; return W
    m=add(m,ragged([(1.525,.06,.06,.02),(1.5,.1,.08,.02),(1.475,.17,.1,.02),(1.44,.222,.125,.015),(1.36,.24,.145,.0),(1.26,.235,.155,-.005)],(rag[0],half[3],rag[2],rag[3]),9,cape,5))
    bone=[Image.open(WORK+f'/tex/b8e05af2_{i}.png').convert('RGB') for i in(0,2,1)]; bone[0]=dyed(bone[0],(196,182,150),165,.25,1.25); cloth=KN.crop((676,404,752,466)).resize((1024,1024),Image.LANCZOS); cloth=dyed(cloth,(112,46,24),lum(np.asarray(cloth,'f4')).mean(),.45,1.5); flat=Image.new('RGB',(1024,1024),(128,128,255)); mat=Image.new('RGB',(1024,1024),(255,235,0))
    rust=dyed(KN,(120,98,80),105,.2,1.5); look=atlas([bone,(cloth,flat,mat),(rust,KNN,KNR)],[(0,0),(1024,0),(0,1024)],2048); at=(0,1024)
    sw=arms.sword(.95,.052,steel(at,1024,2048,(.1,.03,.4,.2)),steel(at,1024,2048,(.66,.485,.72,.505)),ragged=.22,seed=5)
    F=rests(J,dict(R=(1,0,0),L=(-1,0,0))); save('skeleton',m,F,look,dict(Sword=sw),(.3,.13,.045)); return J
def bearer():
    g=GLB(WORK+'/obja/glb/9d912e0f.glb'); B=bind(g); k=1.85/206.2; at=lambda n:B[n][:3,3]*k*FLIP
    def to(n):
        S={'L':'L','R':'R'}.get(n[0]) if n[1:2]=='_' else None
        for a,b in(('hips','Hips'),('spine','Belly'),('chest','Chest'),('neck','Neck'),('head','Head')):
            if n.startswith(a): return b
        if not S: return None
        for a,b in(('leg','Thigh'),('knee','Shin'),('anke','Foot'),('foot','Toe'),('shoulder','Collar'),('arm','Arm'),('elbow','Fore')):
            if n[2:].startswith(a): return S+b
        return S+'Hand'
    # His right is what the file has at X below 0.
    J=dict(Hips=at('hips_01'),Belly=(at('hips_01')*.45+at('spine_012')*.55),Chest=at('spine_012'),Neck=at('neck_061'),Head=at('head_062'))
    for s,S in(('R_','R'),('L_','L')):
        N={q.rsplit('_',1)[0]:q for q in B if q.startswith(s)}
        for a,b in((s+'shoulder','Collar'),(s+'arm','Arm'),(s+'elbow','Fore'),(s+'wrist','Hand'),(s+'leg','Thigh'),(s+'knee','Shin'),(s+'anke','Foot'),(s+'foot','Toe')): J[S+b]=at(N[a])
    J['RToe'][1]=J['LToe'][1]=.03; parts=[]
    for node,sp in(('Object_9',(0,0)),('Object_7',(1024,0))): q=raw(g,node); parts.append((q,dict(v=q['v']*k*FLIP,t=q['t'],uv=spot(inside(q['uv'],q['t']),sp,1024,2048),w=ours(q,to))))
    hands={}; body=parts[0][1]; q=parts[0][0]
    for s,S in(('R_','R'),('L_','L')):
        f=lambda n:at(next(x for x in B if x.startswith(s+n))); kn=np.mean([f(a+'1') for a in('pink','ring','middle','point')],0); tip=np.mean([f(a+'3') for a in('pink','ring','middle','point')],0); d=unit(tip-kn); a=unit(f('point1')-f('pink1')); a=unit(a-d*(a@d)); n=np.cross(d,a); inn=np.array([-np.sign(kn[0]),0,0]); n=n if n@inn>0 else -n; R=.024
        w=sum(q['w'][:,i] for i,x in enumerate(q['names']) if x.startswith((s+'pink',s+'ring',s+'middle',s+'point'))); base=kn+d*.004; mask=w>.5; h=(body['v'][mask]-base)@n; print(S,'palm',h.min().round(3),h.max().round(3),'d',d.round(2),'a',a.round(2),'n',n.round(2)); fist(body,mask,base+n*(h.max()*.5+h.min()*.5),d,n,R,3.3); J[S+'Grip']=base+n*(R); hands[S]=a
    m=add(body,parts[1][1]); kd=np.asarray(looks(g,1,1024)[0].convert('RGB'),'f4')
    robe=looks(g,0,1024); body_l=looks(g,1,1024); c=dyed(robe[0],(158,58,28),40,.35,1.6); b=np.asarray(body_l[0].convert('RGB'),'f4'); orm=np.asarray(body_l[2],'f4'); notsteel=1-orm[...,2]/255; brown=dyed(body_l[0].convert('RGB'),(92,62,46),42,.25,2.2,notsteel*.75); brown=Image.fromarray(np.clip(np.asarray(brown,'f4')*np.where(orm[...,2:]>128,1.0,1.15),0,255).astype('u1'))
    G,sh=mesh(WORK+'/obja/glb/a9e99a47.glb'); s=sh[1]; v=s['v']; c0=(v.min(0)+v.max(0))/2; print('shield',np.ptp(v,axis=0)); look=atlas([(brown,body_l[1],body_l[2]),(c,robe[1],robe[2]),tuple(i.convert('RGB') for i in looks(G,1,1024)),(KN,KNN,KNR)],[(0,0),(1024,0),(0,1024),(1024,1024)],2048)
    v=(v-c0)*(.82/np.ptp(v[:,1])); v=np.stack([v[:,2],v[:,1],-v[:,0]],1) if np.ptp(v[:,0])<np.ptp(v[:,2]) else v; board=dict(v=v,t=s['i'],uv=spot(inside(s['uv'],s['i']),(0,1024),1024,2048),w=np.eye(len(ORDER))[np.zeros(len(v),int)]); board['n']=normals(board['v'],board['t']); board=smaller(board,.22); np.save(WORK+'/board.npy',board['v'])
    # The boss looks away from him: it is where the board is furthest from its rim.
    r=np.hypot(board['v'][:,0],board['v'][:,1]); mid=board['v'][r<.08][:,2]; rim=board['v'][r>.35][:,2]
    if mid.mean()>rim.mean() if abs(mid).max()==mid.max() else False: board['v']=board['v']*[-1,1,-1]
    board['v'][:,2]-=np.percentile(board['v'][:,2],97)
    F=rests(J,hands); sw=arms.sword(1.0,.058,steel((1024,1024),1024,2048,(.1,.03,.4,.2)),steel((1024,1024),1024,2048,(.66,.485,.72,.505)),guard=.24); save('bearer',m,F,look,dict(Sword=sw,Shield=board),(1,.5,.15)); return J
def brute():
    g=GLB(WORK+'/obja/glb/bceb1cb4.glb'); B=bind(g); k=2.6/381; at=lambda n:next(B[x][:3,3] for x in B if x.startswith('cave_troll_'+n) or x==n)*k*FLIP
    def to(n):
        n=n.replace('cave_troll_',''); S=n[0] if n[0] in 'LR' else None
        if n.startswith('_033'): return 'LFore'
        for a,b in(('Hub001Bone','Hips'),('Hub001','Hips'),('Spine1_027','Hips'),('Spine2_028','Belly'),('Spine3','Chest'),('Hub002','Chest'),('Spine1_065','Neck'),('Spine2_066','Head'),('Hub003','Head')):
            if n.startswith(a): return b
        if S:
            for a,b in(('LegDigit1','Foot'),('LegDigit','Toe'),('LegAnkle','Foot'),('Leg1','Thigh'),('Leg2','Shin'),('ArmCollarbone','Collar'),('Arm1','Arm'),('Arm2','Fore'),('Arm','Hand')):
                if n[1:].startswith(a): return S+b
        return None
    J=dict(Hips=at('Hub001_05'),Belly=at('Spine1_027'),Chest=at('Spine2_028'),Neck=at('Spine1_065'),Head=at('Spine2_066'))
    J['Head']=J['Neck']*.45+J['Head']*.55
    for S in 'RL':
        for a,b in(('ArmCollarbone','Collar'),('Arm1_','Arm'),('ArmPalm','Hand'),('Leg1_','Thigh'),('Leg2_','Shin'),('LegAnkle','Foot')): J[S+b]=at(S+a)
        J[S+'Fore']=at('RArm21') if S=='R' else at('_033'); t=(at(S+'LegDigit21')+at(S+'LegDigit31'))/2; J[S+'Toe']=np.array([t[0],.085,t[2]])
    hands={}; out=None; P=[]
    for node,sp in(('Object_9',(0,0)),('Object_11',(0,0)),('Object_13',(0,0)),('Object_15',(0,0)),('Object_7',(1024,0))):
        q=raw(g,node); b=dict(v=q['v']*k*FLIP,t=q['t'],uv=spot(inside(q['uv'],q['t']),sp,1024,2048),w=ours(q,to))
        if node=='Object_7': b=add(b,dict(b,t=b['t'][:,::-1]))  # The cloth has an inside.
        if node=='Object_9':
            for S in 'RL':
                f=lambda n:at(S+'ArmDigit'+n); kn=np.mean([f(a+'1') for a in '234'],0); tip=np.mean([f(a+'3') for a in '234'],0); d=unit(tip-kn); a=unit(f('21')-f('41')); a=unit(a-d*(a@d)); n=np.cross(d,a); inn=np.array([-np.sign(kn[0]),-.3,0]); n=n if n@inn>0 else -n; w=sum(q['w'][:,i] for i,x in enumerate(q['names']) if any(S+'ArmDigit'+c in x for c in '234')); mask=w>.5; base=kn; h=(b['v'][mask]-base)@n; R=.055; print(S,'palm',h.min().round(3),h.max().round(3),d.round(2),a.round(2),n.round(2)); fist(b,mask,base,d,n,R,2.4); J[S+'Grip']=base+n*R*1.1+d*.03; hands[S]=a
        out=b if out is None else add(out,b)
    body,cl=looks(g,1,1024),looks(g,0,1024); sk=np.asarray(body[0].convert('RGB'),'f4'); mx=sk.max(2)-sk.min(2); skin=dyed(body[0].convert('RGB'),(112,92,84),lum(sk).mean(),.3,1.5,np.clip(1.2-(mx/90),0,1)*.92); cloth=dyed(cl[0].convert('RGB'),(96,20,26),30,.4,2.2)
    G,ms=mesh(WORK+'/obja/glb/bceb1cb4.glb'); w=next(x for x in ms if x['node'].startswith('mace')); v=w['v']; C=v.mean(0); U,S_,A=np.linalg.svd(v-C,full_matrices=False); p=(v-C)@A.T; far=np.hypot(p[:,1],p[:,2]); z=p[:,0]; 
    if far[z>0].mean()>far[z<0].mean(): z=-z; p[:,1]*=-1
    s=1.95/np.ptp(z); p=np.stack([p[:,2],p[:,1],z],1)*s; p[:,2]-=p[:,2].min()+1.5
    if np.linalg.det(np.cov(p.T))==0: pass
    t=w['i']; f=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]); 
    if (f*(p[t].mean(1)*[1,1,0])).sum()<0: t=t[:,::-1]
    maul=dict(v=p,t=t,uv=spot(inside(w['uv'],t),(0,1024),1024,2048)); maul['n']=normals(p,t); print('haft',np.hypot(p[:,0],p[:,1])[abs(p[:,2])<.3].max().round(3))
    look=atlas([(skin,body[1],body[2]),(cloth,cl[1],cl[2]),tuple(i.convert('RGB') for i in looks(G,3,1024))],[(0,0),(1024,0),(0,1024)],2048); F=rests(J,hands); save('brute',out,F,look,dict(Sword=maul),(1,.5,.17)); return J
if __name__=='__main__':
    for n in sys.argv[1:]: J=globals()[n](); pickle.dump({k:np.array(v,float) for k,v in J.items()},open(WORK+f'/make/out/{n}-joints.pkl','wb')); print({k:np.round(v,2).tolist() for k,v in J.items() if k[0]!='L'})
