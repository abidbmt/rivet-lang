"""A body that came with bones of its own, put on ours: whose weight goes to which of our joints is said by name."""
import sys;  import numpy as np; from PIL import Image; from isl import mesh,GLB; from rig import *
def bind(g):
    """Where each joint of the skins was when the skin was made: name -> matrix."""
    out={}
    for s in g.j['skins']:
        I=g.acc(s['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1).astype(float)
        for q,m in zip(s['joints'],I): out.setdefault(g.names[q],np.linalg.inv(m))
    return out
def raw(g,node):
    """One shape: places as skinned, weights by joint name, triangles, normals, picture places, material."""
    i=g.names.index(node); n=g.nodes[i]; p=g.j['meshes'][n['mesh']]['primitives'][0]; a=p['attributes']; f=lambda k:g.acc(a[k]).astype(float); s=g.j['skins'][n['skin']]; names=[g.names[q] for q in s['joints']]
    W=np.zeros((len(f('POSITION')),len(names))); J=g.acc(a['JOINTS_0']).astype(int); w=f('WEIGHTS_0'); 
    if w.max()>1.5: w/=w.sum(1,keepdims=True)
    for k in range(4): np.add.at(W,(np.arange(len(W)),J[:,k]),w[:,k])
    return dict(v=f('POSITION'),w=W,names=names,t=g.acc(p['indices'])[:,0].astype(int).reshape(-1,3),uv=f('TEXCOORD_0'),mat=p['material'])
def ours(m,to):
    """to(name) -> our joint, or None to take the weight away."""
    W=np.zeros((len(m['v']),len(ORDER)))
    for k,n in enumerate(m['names']):
        q=to(n)
        if q: W[:,ORDER.index(q)]+=m['w'][:,k]
    s=W.sum(1,keepdims=True); return W/np.maximum(s,1e-9)
def pic(g,i):
    t=g.j['textures'][i]; im=g.j['images'][t['source']]; v=g.j['bufferViews'][im['bufferView']]; o=v.get('byteOffset',0); return Image.open(io.BytesIO(bytes(g.b[o:o+v['byteLength']]))).convert('RGBA')
def looks(g,k,size,metal=(.32,.5)):
    """Color, normal and roughness of a material, also of one in the old way of saying it."""
    m=g.j['materials'][k]; sg=m.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness'); r=lambda im:im.resize((size,size),Image.LANCZOS); n=r(pic(g,m['normalTexture']['index']).convert('RGB'))
    if not sg: p=m['pbrMetallicRoughness']; return r(pic(g,p['baseColorTexture']['index'])),n,r(pic(g,p['metallicRoughnessTexture']['index']).convert('RGB'))
    c=np.asarray(r(pic(g,sg['diffuseTexture']['index'])),'f4'); s=np.asarray(r(pic(g,sg['specularGlossinessTexture']['index'])),'f4'); sp=s[...,:3].max(2)/255; M=np.clip((sp-metal[0])/(metal[1]-metal[0]),0,1); col=c.copy(); col[...,:3]=c[...,:3]*(1-M[...,None])+np.maximum(c[...,:3],s[...,:3])*M[...,None]
    orm=np.stack([np.full_like(M,255),255-s[...,3],M*255],-1); u=lambda a,m:Image.fromarray(np.clip(a,0,255).astype('u1'),m); return u(col,'RGBA'),n,u(orm,'RGB')
def atlas(looks,spots,size):
    out=[Image.new('RGB',(size,size),c) for c in((90,80,70),(128,128,255),(255,200,0))]
    for l,(x,y) in zip(looks,spots):
        for o,i in zip(out,l): o.paste(i.convert('RGB'),(x,y))
    return out
def inside(uv,t):
    """Picture places brought into 0 to 1, a triangle's own corners together."""
    U=uv.copy(); 
    for f in t:
        o=np.floor(uv[f].min(0)+1e-3); 
        if (o!=0).any(): U[f]=uv[f]-o
    return np.clip(U,.002,.998)
