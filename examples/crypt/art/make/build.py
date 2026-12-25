"""The lengths of each body's bones, for builds.rivet."""
import os; WORK=os.environ.get('WORK','work')
import sys,json; import numpy as np
S=1/.28
# How far each boot is modelled outward from its bones, in radians: the long way of its sole's points in art/.
TURNED=dict(KNIGHT=.52,SKELETON=-.1,BEARER=.18,BRUTE=.52)
def build(name,J,size,far=(0,0,0)):
    J={k:np.array(v,float) for k,v in J.items()}; d=lambda a,b:J[b]-J[a]; n=lambda v:round(float(np.linalg.norm(v)*S),3)
    v=lambda a:'Vector3('+', '.join(f'{x*S:.3f}'.rstrip('0').rstrip('.') if abs(x*S)>5e-4 else '0' for x in a)+')'
    # The ankle as somebody has it who looks along the sole.
    t=TURNED[name]; x,y,z=d('RToe','RFoot'); ankle=(x*np.cos(t)+z*np.sin(t),y,z*np.cos(t)-x*np.sin(t))
    L=[('hips',v(J['Hips'])),('belly',v(d('Hips','Belly'))),('chest',v(d('Belly','Chest'))),('neck',v(d('Chest','Neck'))),('head',v(d('Neck','Head'))),('collar',v(d('Chest','RCollar'))),('arm',v(d('RCollar','RArm'))),('upper',n(d('RArm','RFore'))),('fore',n(d('RFore','RHand'))),('fist',n(d('RHand','RGrip'))),('thigh',v(d('Hips','RThigh'))),('leg',n(d('RThigh','RShin'))),('shin',n(d('RShin','RFoot'))),('ankle',v(ankle)),('turned',t),('ball',round(float(J['RToe'][1]*S),3)),('size',size)]
    return f'pub let {name} = Build(\n'+''.join(f'    {k}: {x},\n' for k,x in L)+('    haft: 1.4,\n' if name=='BRUTE' else '')+')\n'
BODIES=dict(KNIGHT=(dict(Hips=(0,.97,.01),Belly=(0,1.08,.01),Chest=(0,1.2,.01),Neck=(0,1.52,.02),Head=(0,1.62,0),RCollar=(.05,1.45,.03),RArm=(.21,1.43,.06),RFore=(.395,1.29,.04),RHand=(.58,1.16,-.03),RGrip=(.622,1.085,-.05),RThigh=(.1,.93,0),RShin=(.147,.5,.01),RFoot=(.2,.1,.03),RToe=(.235,.03,-.09)),1))
import pickle,os
for n,size in (('skeleton',.97),('bearer',1.03),('brute',1.44)):
    J=pickle.load(open(WORK+f'/make/out/{n}-joints.pkl','rb')); mid=lambda a:np.array([0,a[1],a[2]]); J={k:(mid(v) if k in('Hips','Belly','Chest','Neck','Head') else v) for k,v in J.items() if k[0]!='L' or k=='L'}; BODIES[n.upper()]=(J,size)
if __name__=='__main__':
    open('builds.rivet','w').write('use pose.{Build}\n\n-- How long the bones of each body are, as its model in art/ has them. art/make/build.py writes this file.\n\n'+'\n'.join(build(n,*b) for n,b in BODIES.items()))
