"""writes assets/handframe.json: the rest frame and length of Laven's left hand, the hand that grasp.json and pinch.json
were solved on (both: laven.base(), S='L'). laven.hframe() maps a solved grip from this frame onto any other hand.
The published repository reads this file but had no script that writes it; this reconstructs it with the exact
definition hframe() uses, so for Laven's own left hand the mapping is the identity."""
from rt.core import *
from rt import skel
import laven,json
reset(); o,a=laven.base(); K=skel.Skel(o,a); S='L'
h=lambda b:K.rest[K.ix[b+'.'+S]][:3,3]; fd=h('finger3-1')-h('wrist'); hl=float(np.linalg.norm(fd)); fd/=hl
pn=K.flex['palm.'+S]; pn=pn-fd*(pn@fd); pn/=np.linalg.norm(pn); F=np.stack([fd,pn,np.cross(fd,pn)],1)
json.dump(dict(F=F.tolist(),hl=hl),open(ROOT+'/assets/handframe.json','w'))
print('handframe hl',round(hl,4),'F',F.round(3).tolist())
