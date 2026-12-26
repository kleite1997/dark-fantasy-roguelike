# A ruined nave at night, one drawn pixel per art pixel. Sketch for the look comparison.
from pathlib import Path
import numpy as np
from PIL import Image
W,H=900,170; rng=np.random.default_rng(4)
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))
y,x=np.mgrid[0:H,0:W]; img=np.zeros((H,W,3),np.uint8)
b=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16
d=b[y%4,x%4]
ramp=[h(c) for c in('1a1220','241a2c','31233a','43304a','5b4058')]
mx,my=404,52
t=np.clip(3.6-np.hypot(x-mx,(y-my)*1.1)/85,0,3.99); i=np.clip(np.floor(t+d*.9-.45),0,4).astype(int)
img[:]=np.array(ramp)[i]
r=np.hypot(x-mx,y-my); img[r<30]=h('d8c8b8'); img[(np.hypot(x-mx-9,y-my+7)<24)&(r<30)]=h('f0e2cf')
for cx,cy,cr in((394,60,4),(414,64,3),(398,44,2),(418,40,5)): img[np.hypot(x-cx,y-cy)<cr]=h('c9b3a6')
# far spires
for cx in range(-20,W,58):
    hh=34+rng.integers(0,40); w=9+rng.integers(0,9)
    m=(abs(x-cx)<w)&(y>H-hh); m|=(abs(x-cx)<(y-(H-hh-34))*w/34)&(y<=H-hh)&(y>H-hh-34)
    img[m]=h('241a2c')
    img[(abs(x-cx)<2)&(y>H-hh+10)&(y<H-hh+22)]=h('5b4058')
def arcade(col,lit,line,top,step,colw,off,break_):
    global img
    k=0
    for cx in range(off,W+step,step):
        k+=1; half=(step-colw)//2; mid=cx+step//2
        solid=(x>=cx)&(x<cx+step)&(y>=top+ (break_[k%len(break_)]))
        jag=(np.array([rng.integers(0,5)*3 for _ in range(W//6+2)]))[x//6]
        solid&=y>=top+break_[k%len(break_)]+jag*(break_[k%len(break_)]>0)
        spring=top+46
        # pointed arch: overlap of two circles
        R=half*1.7; ca=(np.hypot(x-(mid-half+R),(y-spring))<R)&(np.hypot(x-(mid+half-R),(y-spring))<R)&(y<=spring)
        hole=ca|((abs(x-mid)<half)&(y>spring)); 
        s=solid&~hole; img[s]=col
        joint=s&(((y%11)==0)|(((x+(y//11%2)*9)%18)==0)); img[joint]=line
        R2=R+4; h2=half+4
        rim=(np.hypot(x-(mid-half+R),(y-spring))<R+3)&(np.hypot(x-(mid+half-R),(y-spring))<R+3)&(y<=spring)&~ca
        img[rim&solid]=lit
        side=1 if cx+step/2<mx else -1
        e=(x==(cx+step-half//99-colw//2-1 if side>0 else cx+colw//2)); img[s&(y>spring)&(x==(cx+colw//2-1))&(cx<mx)]=lit
        img[s&(y>spring)&(x==(cx+step-colw//2))&(cx>mx-step)]=lit
        for bx in(cx,):
            m=(abs(x-bx)<colw//2+4)&(y>spring-2)&(y<spring+5); img[m&(y>=top)]=col; img[m&(y==spring-1)]=lit
            m=(abs(x-bx)<colw//2+5)&(y>H-16); img[m]=col; img[m&(y==H-15)]=lit
arcade(h('2a1e30'),h('6d4c60'),h('201626'),6,104,26,-40,[0,0,14,40,0,24])
for bx in(116,220,532,740): # torn red cloths of the house
    L=70+rng.integers(0,18); w=11
    m=(abs(x-bx)<w)&(y>22)&(y<22+L-np.abs((x-bx+40)%9-4)*3); img[m]=h('561222'); img[m&((x-bx)%8==0)]=h('340a14'); img[m&((x-bx)==-w+1)]=h('902137'); img[m&(abs(x-bx)<3)&(y>42)&(y<66)]=h('b98332')
    img[(abs(x-bx)<w+3)&(y>=20)&(y<23)]=h('160b12')
# mist at the foot
f=np.clip((y-(H-46))/46,0,1); m=f*0.8>d; m&=y>H-46; img[m]=h('31233a')
Image.fromarray(img).save(Path(__file__).parents[2] / 'game/assets/looks/nave.png')
