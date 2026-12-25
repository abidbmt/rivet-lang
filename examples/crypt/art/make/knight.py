"""The knight in mail: "Knight" by Blueprint Games (Vahil), CC BY 4.0, https://sketchfab.com/3d-models/cfb5bf837527435dabfa43a0361e3770
Changed: a skeleton, hands closed round a grip and a shield, a coat that hangs, blue and linen; smaller sizes."""
import os; WORK=os.environ.get('WORK','work')
import sys,io;  from isl import *; from rig import *; from PIL import Image,ImageDraw,ImageFilter; from scipy.spatial import cKDTree; import pickle
g,ms=mesh(WORK+'/obja/glb/cfb5bf83.glb'); m=ms[0]; v=(m['v']+[0,1,0])*.9; v[:,0]+=.0698*.9; V=v*[-1,1,-1]-[0,0,.09]; T=m['i']; U=m['uv']%1.0; c,l=islands(m['v'],T,1e-4/.9)
J=dict(Hips=(0,.97,.01),Belly=(0,1.08,.01),Chest=(0,1.2,.01),Neck=(0,1.52,.02),Head=(0,1.62,0),RCollar=(.05,1.45,.03),RArm=(.21,1.43,.06),RFore=(.395,1.29,.04),RHand=(.58,1.16,-.03),RGrip=(.622,1.085,-.05),RThigh=(.1,.93,0),RShin=(.147,.5,.01),RFoot=(.2,.1,.03),RToe=(.235,.03,-.09))
# The coat below the belts flew: it is taken off, and hangs again.
r=np.hypot(V[:,0],V[:,2]-.02); coat=l==0; low=coat[T].all(1)&((V[T][:,:,1].min(1)<1.0)|(r[T].max(1)>.33)); T=T[~low]
F=rests(J,dict(R=(0,0,-1),L=(0,0,-1))); u=np.unique(T); back=np.zeros(len(V),int); back[u]=np.arange(len(u)); W0=np.zeros((len(V),len(ORDER))); W0[u]=heat(V[u],back[T],F)
T=T[~np.isin(l,(43,53,52,61,55,54,62))[T].any(1)]
s=~np.isin(l,(0,43,46,53,49,48,52,50,51,54,55,57,58,61,62))&(abs(V[:,0])<.3)&(V[:,1]>.55)&(V[:,1]<1.05); b=np.clip((V[:,1]-.56)/.1,0,1)*np.clip((1.05-V[:,1])/.05,0,1); k=np.where(s,1-.17*b,1); V[:,0]*=k; V[:,2]=.02+(V[:,2]-.02)*k
def hull(phi,y,of=(34,39),wide=.05):
    B=V[np.isin(l,of)]; B=B[(abs(B[:,1]-y)<wide)&(abs(B[:,0])<.3)&(np.hypot(B[:,0],B[:,2]-.02)<.34)]; a=np.arctan2(B[:,0],-(B[:,2]-.02)); d=np.abs((a-phi+np.pi)%(2*np.pi)-np.pi); r=np.hypot(B[:,0],B[:,2]-.02); return (r*np.exp(-(d/.6)**2)).max(initial=.14)
PV,PT,PU,PW=[],[],[],[]; rng=np.random.default_rng(3); TOP,LOW=1.055,.47; NC,NR=9,11
# Front right, front left, back left, back right: each a panel between two slits.
for a0,a1,(u0,u1,v0,v1) in ((.03,1.5,(.66,.735,.395,.455)),(-1.5,-.03,(.76,.84,.395,.455)),(-3.11,-1.58,(.66,.735,.395,.455)),(1.58,3.11,(.76,.84,.395,.455))):
    b=len(PV); 
    was=np.zeros(NC)
    for i in range(NR):
        y=TOP+(LOW-TOP)*i/(NR-1)
        for k in range(NC):
            t=k/(NC-1); phi=a0+(a1-a0)*t; q=i/(NR-1); R=hull(phi,max(y,.62))+.02+.006*min(q*3,1)
            if i==0: R=hull(phi,1.05,(0,),.03)-.002
            was[k]=R=max(R,was[k] if i>1 else 0); R+=.03*q*q+.012*q*np.sin(phi*7+1)
            yy=y+(.018*np.sin(phi*5)*q)-.02*q*np.sin(np.pi*t); PV.append((R*np.sin(phi),yy,-R*np.cos(phi)+.02)); PU.append((u0+(u1-u0)*t,v0+(v1-v0)*q)); PW.append(q)
    for i in range(NR-1):
        for k in range(NC-1):
            p=b+i*NC+k; n=p+NC; PT+=[(p,n+1,n),(p,p+1,n+1)]
PV=np.array(PV); PT=np.array(PT)
# Outside looks outwards; the inside is the same cloth a hair further in.
f=np.cross(PV[PT[:,1]]-PV[PT[:,0]],PV[PT[:,2]]-PV[PT[:,0]]); o=PV[PT].mean(1)-[0,0,.02]; o[:,1]=0
if (f*o).sum()<0: PT=PT[:,::-1]
inn=PV.copy(); rr=np.hypot(inn[:,0],inn[:,2]-.02); inn[:,0]*=(rr-.004)/rr; inn[:,2]=.02+(inn[:,2]-.02)*(rr-.004)/rr; n0=len(PV); PV=np.vstack([PV,inn]); PT=np.vstack([PT,PT[:,::-1]+n0]); PU=np.array(PU+PU); 
base=len(V); V=np.vstack([V,PV]); T=np.vstack([T,PT+base]); U=np.vstack([U,PU]); l=np.concatenate([l,np.full(len(PV),-1)])
W=np.vstack([W0,np.zeros((len(PV),len(ORDER)))]); used,T=np.unique(T,return_inverse=True); T=T.reshape(-1,3); V,U,l,W=V[used],U[used],l[used],W[used]; keep=l!=-1
O=ORDER.index
for q in np.unique(l):
    s=l==q
    if q in(-1,0,39,34) or np.ptp(V[s][:,0])>.45: continue
    if q in(47,60,56,59): W[s]=0; W[s,O('Head')]=1; continue
    if q in(44,): continue
    if q in(7,69): continue
    a=W[s].mean(0); W[s]=a/a.sum()
hanging=~keep|(np.isin(l,(34,41,59))&(V[:,1]<1.0)&(abs(V[:,0])<.36)); q=np.clip((1.0-V[:,1])/.4,0,1); side=np.where(V[:,0]>0,O('RThigh'),O('LThigh')); mid=np.clip(abs(V[:,0])/.12,0,1); share=np.clip(q*1.7,0,.97)
W[hanging]=0; h=np.nonzero(hanging)[0]; W[h,O('Hips')]=1-share[h]; W[h,side[h]]+=share[h]*(.5+.5*mid[h]); other=np.where(side==O('RThigh'),O('LThigh'),O('RThigh')); W[h,other[h]]+=share[h]*(.5-.5*mid[h])
if '--list' in sys.argv:
    for q in np.unique(l):
        a=V[l==q]
        if a[:,1].min()<1.05 and a[:,1].max()>.5 and abs(a[:,0]).min()<.3: print(q,len(a),a.min(0).round(2),a.max(0).round(2))
    sys.exit()
# What the coat hides of the thighs is thin, so that no thigh comes through it.
th=(l==39)&(V[:,1]>.5); cx=np.where(V[:,0]>0,1,-1)*np.interp(V[:,1],(.5,.93),(.147,.1)); thin=1-.42*np.clip((V[:,1]-.5)/.15,0,1); V[:,0]=np.where(th,cx+(V[:,0]-cx)*thin,V[:,0]); V[:,2]=np.where(th,.01+(V[:,2]-.01)*thin,V[:,2])
# The hood goes with the head, and its collar with the cloth it lies on, or an arm that rises brings the cloth through it.
hd=(l==44); t=np.clip((V[hd][:,1]-1.5)/.08,0,1)[:,None]; w=np.zeros((hd.sum(),len(ORDER))); w[:,O('Head')]=t[:,0]; u=l==0; d,k=cKDTree(V[u]).query(V[hd],k=6); d=1/(d+.004); W[hd]=w+(1-t)*(W[u][k]*(d/d.sum(1,keepdims=True))[...,None]).sum(1)
# A plate doesn't bend: the one on the forearm goes with it whole, and so does the mail under it, a little thinner.
for s,q in(('R',29),('L',66)):
    e,f=F[s+'Fore'][:3,3],F[s+'Hand'][:3,3]; way=unit(f-e); mail=(l==34)&(V[:,0]*e[0]>.3*abs(e[0])); a=(V[mail]-e)@way; t=np.clip((a+.045)/.06,0,1); t=t*t*(3-2*t); w=np.zeros((mail.sum(),len(ORDER))); w[:,O(s+'Fore')]=t; w[:,O(s+'Arm')]=1-t; on=a>-.045; i=np.nonzero(mail)[0][on]; W[i]=w[on]
    axis=e+a[on,None]*way; V[i]=axis+(V[i]-axis)*(1-.14*np.clip(a[on]/.03,0,1))[:,None]; W[l==q]=0; W[l==q,O(s+'Fore')]=1
# Hands close.
for s,sg in(('R',1),('L',-1)):
    hand=(V[:,0]*sg>.5)&(V[:,1]<1.19)&(W[:,[O(s+'Hand')]].sum(1)>.3); K=np.array([sg*.650,1.09,-.05]); n=np.array([-sg,0,0.]); th=hand&(V[:,0]*sg<.614)&(V[:,2]<-.085)&(V[:,1]<1.125); fi=hand&~th
    V[fi]=curl(V[fi],K,np.array([0,-1.,0]),n,.0285,3.7); V[th]+=[sg*.012,.0,.018]
    W[hand]=0; W[hand,O(s+'Hand')]=1
    cuff=(V[:,0]*sg>.5)&(V[:,1]<1.24)&(V[:,1]>1.0)&~hand; W[cuff]=0; W[cuff,O(s+'Fore')]=1
V=V.astype(float); N=normals(V,T); m=dict(v=V,t=T,uv=U,w=W,n=N); print(len(V),len(T),V.min(0),V.max(0))
# Pictures: the yellow turns blue, the grey turns linen.
im=np.asarray(Image.open(WORK+'/tex/cfb5bf83_0.png').convert('RGB'),'f4'); H,Wd=im.shape[:2]; yy,xx=np.mgrid[0:H,0:Wd]/1024; box=(xx>.505)&(yy>.18)&(yy<.535); mx,mn=im.max(2),im.min(2); lum=im@np.array([.3,.59,.11],'f4')
yel=np.clip((mx-mn-45)/40,0,1)*box; gry=np.clip((26-(mx-mn))/12,0,1)*np.clip((95-lum)/20,0,1)*box*((yy>.25)&((xx<.68)|(yy>.295)|(xx>.92))); out=im.copy()
lin=np.array([178,170,150],'f4')[None,None]*np.clip(lum/52,.55,1.35)[...,None]; blu=np.array([30,62,138],'f4')[None,None]*np.clip(lum/142,.5,1.3)[...,None]
out=out*(1-yel[...,None])+blu*yel[...,None]; out=out*(1-gry[...,None])+lin*gry[...,None]; color=Image.fromarray(np.clip(out,0,255).astype('u1'))
import arms
def dye(img):
    a=np.asarray(img,'f4'); r,g,b=a[...,0],a[...,1],a[...,2]; lum=a@np.array([.3,.59,.11],'f4'); red=np.clip((r-np.maximum(g,b)-70)/50,0,1); mint=np.clip((g-b-25)/20,0,1)*np.clip((lum-150)/30,0,1); o=a.copy()
    blue=np.array([30,62,138],'f4')*np.clip(lum/105,.4,1.4)[...,None]; pale=np.array([205,198,180],'f4')*np.clip(lum/225,.5,1.1)[...,None]; o=o*(1-red[...,None])+blue*red[...,None]; o=o*(1-mint[...,None])+pale*mint[...,None]; return Image.fromarray(np.clip(o,0,255).astype('u1'))
# An eye was seven dots across and as smooth as a mirror: white from three metres. Both take one that is painted here, 34 across and dull.
rough,bumps=(Image.open(WORK+f'/tex/cfb5bf83_{i}.png').convert('RGB') for i in(1,2)); AT=(545,110,641,206)
eye=Image.new('RGB',(384,384),(152,136,124)); pen=ImageDraw.Draw(eye)
for r,c in((68,(24,18,15)),(60,(74,50,32)),(42,(96,66,40)),(28,(8,7,7))): pen.ellipse((192-r,192-r,192+r,192+r),fill=c)
shade=np.clip(1-.5*np.clip((172-np.mgrid[0:384,0:384][0])/60,0,1)-.35*np.clip((abs(np.mgrid[0:384,0:384][1]-192)-90)/80,0,1),.3,1); eye=Image.fromarray((np.asarray(eye)*shade[...,None]).astype('u1')).filter(ImageFilter.GaussianBlur(3)).resize((96,96),Image.LANCZOS)
color.paste(eye,AT[:2]); rough.paste((255,120,0),AT); bumps.paste((128,128,255),AT)
for q,x in((60,.5337),(56,.597)): s=l==q; U[s]=np.array([593,158])/1024+np.clip((U[s]-[x,.2004])*4.4,-44/1024,44/1024)
m['uv']=U; color.save(WORK+'/make/out/knight-color.png')
half=lambda p:p.resize((512,512),Image.LANCZOS)
kite,kp=arms.kite(); blade=arms.sword(steel=(.1,.03,.4,.2),leather=(.66,.485,.72,.505))
pack=dict(F=F,near=smaller(m,.8),middle=smaller(m,.33),far=smaller(m,.09)); pickle.dump(pack,open(WORK+'/make/out/knight.pkl','wb'))
f=File(); mat=f.look('Knight',color,bumps,rough); wood=f.look('Kite',half(dye(kp[0])),half(kp[1]),half(kp[2])); f.skeleton(F)
for n in('near','middle','far'): f.shape(n.title(),pack[n],mat); print(n,len(pack[n]['t']))
f.shape('Sword',blade,mat,dict(Low=(0,0,-.1),Tip=(0,0,-1)),skin=False); f.shape('Shield',kite,wood,skin=False); f.write(WORK+'/make/out/knight.glb')
