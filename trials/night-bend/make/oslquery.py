"""Stands in for OSL's own module: reads the parameters out of a compiled .oso text, as Blender asks for them."""
from types import SimpleNamespace as N
SEM=dict(COLOR='c',POINT='p',VECTOR='v',NORMAL='n'); AG=dict(SCALAR='s'); BT=dict(INT='i',FLOAT='f',STRING='t')
def P(line):
    w=line.split('%')[0].split(); kind,ty,name=w[:3]; v=w[3:]
    b=dict(int='i',float='f',string='t').get(ty,'f')
    if ty=='string': val=line.split('"')[1] if '"' in line else ''
    else: val=[float(x) for x in v] or [0]*(1 if ty in('int','float') else 3); val=(int(val[0]) if ty=='int' else val[0]) if ty in('int','float') else tuple((val*3)[:3])
    t=N(vecsemantics=N(**SEM),aggregate=N(**AG),basetype=N(**BT),arraylen=0)
    class V(str): COLOR,POINT,VECTOR,NORMAL='c','p','v','n'
    class A(str): SCALAR='s'
    class B(str): INT,FLOAT,STRING='i','f','t'
    t.vecsemantics=V(dict(color='c',point='p',vector='v',normal='n').get(ty,'x')); t.aggregate=A('s' if ty in('int','float','string') else 'x'); t.basetype=B(b)
    return N(name=name,isoutput=kind=='oparam',isclosure=False,isstruct=False,varlenarray=False,metadata=[],type=t,value=val)
class OSLQuery:
    def __init__(s,path): s.parameters=[P(l) for l in open(path) if l.split('\t')[0] in('param','oparam')]
    def __bool__(s): return True
