"""How a body goes in each blow, measured from recordings and from clips anybody may use, as rows of numbers: strokes.rivet.
A row holds, in hundredths of a metre and of a radian, for a body of 1.8 m that looks along -Z: where the hips are off their place
(right, up, back) and how they turn; how the chest turns; where the left and the right hand are from the middle between the shoulders; each foot's
place and which way it points and how its heel is up."""
import os; WORK=os.environ.get('WORK','work')
import sys,glob;  import numpy as np; from gl import *; from bvh import load; from scipy.spatial.transform import Rotation as Q
U2=GLB(glob.glob(WORK+'/ual/universal_animation_library_2standard/*/Unreal-Godot/UAL2_Standard.glb')[0]); U1=GLB(glob.glob(WORK+'/ual/u1/*/Godot/*.glb')[0])
def unit(v): return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def basis(x,y):
    y=unit(y); x=unit(x-y*(x*y).sum(-1,keepdims=True)); return np.stack([x,y,np.cross(x,y)],-1)
NAMES=dict(pel='pelvis',lh='thigh_l',rh='thigh_r',mid='spine_02',neck='neck_01',ls='upperarm_l',rs='upperarm_r',le='lowerarm_l',re='lowerarm_r',lw='hand_l',rw='hand_r',la='foot_l',ra='foot_r',lt='ball_l',rt='ball_r',lk='calf_l',rk='calf_r')
CMU=dict(pel='Hips',lh='LeftUpLeg',rh='RightUpLeg',mid='Spine',neck='Neck',ls='LeftArm',rs='RightArm',le='LeftForeArm',re='RightForeArm',lw='LeftHand',rw='RightHand',la='LeftFoot',ra='RightFoot',lt='LeftToeBase',rt='RightToeBase',lk='LeftLeg',rk='RightLeg')
TURN=np.diag([-1.,1,-1])
def lib(*clips):
    out={k:[] for k in NAMES}
    for g,a in clips:
        P,_=g.clip(a,60); N=[n.lower() for n in g.names]
        for k,n in NAMES.items(): out[k].append(P[:,N.index(n if n in N else n.replace('-','_'))]@TURN.T)
    return {k:np.concatenate(v) for k,v in out.items()},60
def cmu(f,face):
    """face: the seconds between which he looks at what he strikes."""
    n,_,P,_,fps=load(WORK+f'/rec/{f}.bvh'); P=P[5:]; d={k:P[:,n.index(v)] for k,v in CMU.items()}; a,b=int(face[0]*fps),int(face[1]*fps); x=(d['rh']-d['lh'])[a:b+1].mean(0); x[1]=0; x=unit(x); R=np.stack([x,[0,1,0],np.cross(x,[0,1,0])]); return {k:v@R.T for k,v in d.items()},fps
def rest(d,i):
    j=slice(i,i+1); return basis(d['rh'][j]-d['lh'][j],d['mid'][j]-d['pel'][j])[0],basis(d['rs'][j]-d['ls'][j],d['neck'][j]-d['mid'][j])[0]
T0,_=lib((U2,'A_TPose')); REST=rest(T0,0)
def rows(d,fps,times,at=None,base=None,soles=None):
    leg=np.linalg.norm(d['lh'][0]-d['lk'][0])+np.linalg.norm(d['lk'][0]-d['la'][0]); k=.83/leg; arm=np.linalg.norm(d['rs'][0]-d['re'][0])+np.linalg.norm(d['re'][0]-d['rw'][0]); q=.52/arm
    hr,cr=base or REST; ix=np.clip(np.array(times)*fps,0,len(d['pel'])-1.001); lo=ix.astype(int); f=(ix-lo)[:,None]; g={n:v[lo]*(1-f)+v[lo+1]*f for n,v in d.items()}
    ground=soles if soles is not None else min(d['lt'][:,1].min(),d['rt'][:,1].min()); o=np.array(at if at is not None else [*(g['lt'][0]+g['rt'][0])/2]); o[1]=ground
    rv=lambda A,B:Q.from_matrix(A@B.T).as_rotvec(); H=basis(g['rh']-g['lh'],g['mid']-g['pel']); C=basis(g['rs']-g['ls'],g['neck']-g['mid']); hip=((g['rh']+g['lh'])/2-o)*k-[0,.93,0]; sh=(g['ls']+g['rs'])/2; R=[]
    for i in range(len(ix)):
        r=[*hip[i],*rv(H[i],hr),*rv(C[i],cr),*((g['lw'][i]-sh[i])*q),*((g['rw'][i]-sh[i])*q)]
        for s in 'lr': t,a=g[s+'t'][i],g[s+'a'][i]; w=t-a; p=(t-o)*k; p[1]=max(p[1]-.0,0); r+=[*p,np.arctan2(-w[0],-w[2]),np.arctan2(a[1]-t[1],np.hypot(w[0],w[2]))-.42]
        R.append(r)
    return np.array(R)
P=[0,.25,.5,.75,1,1.2,1.4,1.6,1.8,2,2.2,2.4,2.6,2.8,3]
def times(start,wound,cut,through,end,hold=0):
    """From the clip's seconds to the blow's own: a wind-up, a cut and a recovery, each stretched by itself."""
    t=[]
    for p in P:
        if p<=1: t.append(start+(wound-start)*p)
        elif p<=2: t.append(cut+(through-cut)*(p-1))
        else: t.append(through+hold+(end-through-hold)*(p-2))
    return t
BLOWS={}
def blow(name,src,*marks,hold=0,**k): d,fps=src; BLOWS[name]=rows(d,fps,times(*marks,hold=hold),**k)
O=[0,0,0]
blow('CUT',lib((U2,'Sword_Regular_A'),(U2,'Sword_Regular_A_Rec')),0,.17,.18,.33,1.35,hold=.1,at=O,soles=0)
blow('BACK',lib((U2,'Sword_Regular_B'),(U2,'Sword_Regular_B_Rec')),0,.2,.21,.35,1.5,hold=.1,at=O,soles=0)

d,fps=cmu('79_01',(2.0,3.4)); i=int(2.0*fps); blow('DOWN',(d,fps),2.05,2.72,2.76,2.95,3.6,hold=.1,base=rest(d,int(.1*fps)))
d,fps=cmu('124_07',(2.95,3.1)); blow('SWEEP',(d,fps),1.9,2.62,2.68,2.98,4.0,hold=.1)
d,fps=cmu('80_71',(3.4,4.8)); blow('CHOP',(d,fps),3.62,4.2,4.21,4.42,5.0,hold=.05)
if __name__=='__main__':
    np.set_printoptions(linewidth=220,precision=2,suppress=True)
    for n,r in BLOWS.items(): print(n); print(r[[0,2,4,7,9,11,14]])
def soft(x,most): return most*np.tanh(x/most)
def settle(r,trunk=1.0):
    r=r.copy(); mid=(r[:,15:18]+r[:,20:23])/2; mid[:,1]=0
    for k in (0,2): r[:,k]-=mid[:,k]; r[:,15+k]-=mid[:,k]; r[:,20+k]-=mid[:,k]
    for k,m in ((3,.4),(4,.7),(5,.4),(6,.5*trunk),(7,1.0),(8,.5)): r[:,k]=soft(r[:,k],m)
    r[:,1]*=.28; r[:,0]=soft(r[:,0],.2); r[:,2]=soft(r[:,2],.35)
    for k in (18,23): r[:,k]=(r[:,k]+np.pi)%(2*np.pi)-np.pi; r[:,k]=np.where(abs(r[:,k])>2.2,0,r[:,k]); r[:,k]=soft(r[:,k],.9)
    for k in (19,24): r[:,k]=np.clip(r[:,k],0,.7)
    return r
def hand(r,keys):
    """The other hand by our own, at places of the blow: those two people held their tool with both."""
    k=np.array(sorted(keys)); return np.stack([np.interp(P,k,[keys[q][i] for q in k]) for i in range(3)],1)
OURS=dict(DOWN={0:(-.26,-.44,-.3),.75:(-.16,-.5,-.4),1.1:(-.14,-.5,-.42),2:(-.56,-.4,-.05),2.3:(-.56,-.4,-.05),3:(-.26,-.44,-.3)},CHOP={0:(-.26,-.44,-.3),.4:(-.56,-.06,-.2),1:(-.6,-.02,-.16),2:(-.5,-.42,.05),2.3:(-.5,-.42,.05),3:(-.26,-.44,-.3)})
def ours(n,r):
    r=settle(r)
    # The feet a third nearer to each other than in the clips: people who fight don't stand in a lunge.
    r[:,[17,22]]*=.62; r[:,[15,20]]*=.85
    # A brute stands broad to swing a club.
    if n=='SWEEP': r[:,15]-=.08; r[:,20]+=.08
    if n in OURS: r[:,9:12]=hand(r,OURS[n])
    if n=='CHOP': r[:5,6]=[0,.14,.24,.26,.2]; r[:5,3]=[0,.02,.05,.05,0]
    if n=='CHOP':
        # Those who recorded it stood still at a block of wood. Ours stride out, lean back under the blade and come down with it.
        for keys,cols in (({0:(-.17,-.12,.0),.4:(-.18,-.24,.1),1:(-.18,-.27,.3),1.3:(-.18,-.34,0),2.1:(-.18,-.34,0),3:(-.2,-.2,0)},(15,17,19)),({0:(.19,.12,-.3),.4:(.19,.23,-.6),1:(.19,.25,-.6),1.3:(.18,.25,-.5),2.1:(.18,.25,-.5),3:(.2,.2,-.5)},(20,22,23)),({0:(-.03,.02),.5:(-.07,.13),1:(-.05,.15),1.5:(-.17,-.12),2.1:(-.17,-.12),3:(-.04,0)},(1,2)),({1.5:(.55,),2.1:(.55,),1:(.05,),0:(0,),3:(.1,)},(24,))):
            k=np.array(sorted(keys)); r[:,list(cols)]=np.stack([np.interp(P,k,[keys[q][i] for q in k]) for i in range(len(cols))],1)
    return r
def whole(src,a,b,base=None,at=None,rise=0):
    d,fps=src; t=np.linspace(a,b,15); r=rows(d,fps,t,base=base,at=at if at is not None else O,soles=None if at is not None else 0)
    r[:,1]=np.maximum(r[:,1],-.8)
    for k in (18,23): r[:,k]=np.where(r[:,k+1]<-.6,0,np.clip(r[:,k],-.6,.6))
    for k in (19,24): r[:,k]=np.clip(r[:,k]+rise,-1.5,.7)
    return r
d,fps=cmu('90_18',(0,.3)); FALLS=dict(FALL=whole((d,fps),.5,1.35,base=rest(d,0),at=[*(d['lt'][0]+d['rt'][0])/2],rise=.35),RISE=whole(lib((U2,'LayToIdle')),0,1.4))
def emit(path):
    o=['-- How a body goes in each blow, measured from recordings of people and from clips anybody may use: credits.toml says whose.','-- art/make/strokes.py writes this file.','--','-- A blow is 15 rows, five of its wind-up, five of its cut and five of its recovery, and a row is 25 numbers, in','-- hundredths of a metre and of a radian, for a body of 1.8 m that looks along -Z: where the hips are off their place, and','-- how they turn; how the chest turns; where the left and the right hand are from the middle between the shoulders; and for','-- the left foot and the right one its place, which way it points, and how far its heel is up.','']
    for n,r in BLOWS.items():
        q=np.round(ours(n,r)*100).astype(int); o.append(f'pub let {n}: [number] = ['); o+=['    '+', '.join(map(str,x))+',' for x in q]; o+=[']','']
    o+=['-- Falling on the back in 15 rows, evenly apart, and coming up again.','']
    for n,r in FALLS.items(): q=np.round(r*100).astype(int); o.append(f'pub let {n}: [number] = ['); o+=['    '+', '.join(map(str,x))+',' for x in q]; o+=[']','']
    open(path,'w').write('\n'.join(o[:-1])+'\n')
emit('strokes.rivet')
