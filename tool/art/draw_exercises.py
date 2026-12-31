#!/usr/bin/env python3
"""Draw our own exercise animations.

Usage: draw_exercises.py OUTPUT_FOLDER [NAME ...]
Without names it draws them all. Needs Pillow.
"""
import math,sys,os
from PIL import Image,ImageDraw
S=2;N=480;K=1.2   # logical canvas 400
OUT=sys.argv[1]
BG='#EAF3F1';SK='#D09A76';SK2='#B9805F';TOP='#2F7F79';TOP2='#25655F';PN='#3B3F58';PN2='#2C2F44';HR='#3A2A22';SH='#E9795D';SH2='#CC6249';FL='#CFE0DC';CH='#B9A88C';AR='#E9795D'
Z=S*K
class D:
    def __init__(s): s.im=Image.new('RGB',(int(N*S),int(N*S)),BG); s.d=ImageDraw.Draw(s.im)
    def cap(s,a,b,w,c):
        a=[v*Z for v in a];b=[v*Z for v in b];w*=Z
        s.d.line([tuple(a),tuple(b)],fill=c,width=int(w))
        for p in(a,b): s.d.ellipse([p[0]-w/2,p[1]-w/2,p[0]+w/2,p[1]+w/2],fill=c)
    def path(s,pts,w,c):
        for a,b in zip(pts,pts[1:]): s.cap(a,b,w,c)
    def circ(s,p,r,c): s.d.ellipse([(p[0]-r)*Z,(p[1]-r)*Z,(p[0]+r)*Z,(p[1]+r)*Z],fill=c)
    def rr(s,x0,y0,x1,y1,r,c): s.d.rounded_rectangle([x0*Z,y0*Z,x1*Z,y1*Z],r*Z,fill=c)
    def poly(s,p,c): s.d.polygon([(x*Z,y*Z) for x,y in p],fill=c)
    def ell(s,c0,rx,ry,ang,c,extra=None):
        R=int(max(rx,ry)*Z*1.5);h=Image.new('RGBA',(2*R,2*R),(0,0,0,0));k=ImageDraw.Draw(h)
        k.ellipse([R-rx*Z,R-ry*Z,R+rx*Z,R+ry*Z],fill=c)
        if extra: extra(k,R)
        h=h.rotate(-ang,resample=Image.BICUBIC); s.im.paste(h,(int(c0[0]*Z-R),int(c0[1]*Z-R)),h)
    def arrow(s,a,b,w=6):
        t=math.atan2(b[1]-a[1],b[0]-a[0]);L=16
        e=(b[0]-L*.7*math.cos(t),b[1]-L*.7*math.sin(t)); s.cap(a,e,w,AR)
        s.poly([b]+[(b[0]-L*math.cos(t+q),b[1]-L*math.sin(t+q)) for q in(.55,-.55)],AR)
    def floor(s,y=352): s.rr(24,y,376,y+9,4,FL)
def pol(p,L,a): a=math.radians(a); return(p[0]+L*math.cos(a),p[1]+L*math.sin(a))
def lerp(a,b,t): return a+(b-a)*t
def lp(a,b,t): return(lerp(a[0],b[0],t),lerp(a[1],b[1],t))
def ik(a,b,L1,L2,sg):
    dx,dy=b[0]-a[0],b[1]-a[1];q=max(1e-6,math.hypot(dx,dy));q2=min(q,L1+L2-.5)
    x=(L1*L1-L2*L2+q2*q2)/(2*q2);h=math.sqrt(max(0,L1*L1-x*x))
    return(a[0]+dx/q*x-dy/q*h*sg,a[1]+dy/q*x+dx/q*h*sg)
# side head: up = angle of the skull axis, face = side the face is on (+1 = clockwise from up)
def head(g,c,up=-90,face=1,r=27):
    f=up+90*face
    g.circ(pol(c,3,f+180),r+1,HR)
    g.circ(pol(pol(c,5,f),4,up+180),r-3,SK)
    n=pol(pol(c,r+1,f),4,up+180); g.circ(n,4.5,SK)
    g.circ(pol(pol(c,4,f+180),4,up+180),5,SK2)
def shoe(g,ank,ang,c=SH):  # ang: direction of toes
    q=pol(ank,6,ang+90 if math.cos(math.radians(ang))>0 else ang-90)
    g.cap(pol(q,-6,ang),pol(q,24,ang),16,c)
def bustF(g,tilt=0,turn=0,y=0,arms=True):
    cx=200
    g.rr(122,238+y,278,430,34,TOP); g.cap((140,262+y),(260,262+y),50,TOP)
    if arms:
        g.cap((126,268+y),(110,400),34,TOP2); g.cap((274,268+y),(290,400),34,TOP2)
    b=(cx,226+y); a=-90+tilt
    g.cap(b,pol(b,46,a),42,SK2)
    c=pol(b,96,a)
    def ex(k,R):
        z=Z; o=turn*20
        k.ellipse([R-50*z,R-66*z,R+50*z,R+50*z],fill=HR)
        for sx in(-1,1):
            x=sx*47-turn*30
            if abs(x)<62: k.ellipse([R+(x-8)*z,R-6*z,R+(x+8)*z,R+22*z],fill=SK2)
        w=44-abs(turn)*5
        k.ellipse([R+(o-w)*z,R-44*z,R+(o+w)*z,R+62*z],fill=SK)
        k.pieslice([R+(o-w)*z,R-52*z,R+(o+w)*z,R+16*z],180,360,fill=HR)
        nx=o*1.75; k.ellipse([R+(nx-6)*z,R+4*z,R+(nx+6)*z,R+24*z],fill=SK2)
    g.ell(c,60,60,tilt,(0,0,0,0),ex)
# --- exercises: f(g,t) with t in 0..1 (or -1..1 when two-sided)
E={}
def ex(name,two=False):
    def w(f): E[name]=(f,two); return f
    return w
@ex('neck_tilt',1)
def _(g,t): bustF(g,24*t)
@ex('neck_turn',1)
def _(g,t): bustF(g,0,t)
@ex('chin_tuck')
def _(g,t):
    g.rr(128,250,236,430,46,TOP); g.cap((184,290),(178,400),40,TOP2)
    x=lerp(34,0,t); c=(178+x,140)
    g.path([(178,258),(178+x*.4,216),(174+x,180)],48,SK2)
    g.circ((c[0]-7,c[1]-4),64,HR)
    g.ell((c[0]+16,c[1]+12),46,58,0,SK); g.poly([(c[0]+56,c[1]),(c[0]+76,c[1]+22),(c[0]+54,c[1]+26)],SK)
    g.ell((c[0]-14,c[1]+14),9,14,0,SK2)
    g.arrow((330,150),(278,150),8)
def standF(g,lean=0,arms=None):
    g.floor(368)
    for s in(-1,1):
        h=(200+s*17,232); a=(200+s*24,350)
        g.cap(h,a,30,PN); g.cap((a[0],360),(a[0]+s*9,360),16,SH)
    p=(200,226); g.cap((184,226),(216,226),38,PN)
    n=pol(p,104,-90+lean)
    m=pol(p,14,-90+lean)
    q=lambda o,s:pol(o,s,lean)
    g.poly([q(n,-34),q(n,34),q(m,27),q(m,-27)],TOP); g.cap(q(n,-28),q(n,28),26,TOP); g.cap(q(m,-14),q(m,14),28,TOP)
    c=pol(n,46,-90+lean*1.15); g.cap(n,c,18,SK2); g.circ(c,27,HR); g.ell(pol(c,5,90+lean),22,24,lean,SK)
    return n,q
@ex('crossover_arm')
def _(g,t):
    bustF(g,0,0,0,False)
    g.cap((274,268),(292,392),34,TOP2) if 0 else None
    # arm on viewer's left (their right) comes across the chest, straight
    s=(136,268); a=lerp(62,0,t); e=pol(s,82,a); h=pol(e,80,a-lerp(10,0,t))
    # other arm: upper arm down, forearm lifts behind the stretched arm, hand above its elbow
    s2=(268,268); grip=pol(s,66,a); el=ik(s2,(grip[0],grip[1]+10),76,84,1)
    el=(262,lerp(350,336,t))
    g.cap(s2,el,34,TOP2); g.cap(el,(grip[0]+4,grip[1]+18),24,SK2)
    g.cap(s,e,34,TOP2); g.cap(pol(s,50,a),h,24,SK); g.circ(h,14,SK)
    g.ell((grip[0]+2,grip[1]+2),11,17,a,SK2)
@ex('pendulum',1)
def _(g,t):
    g.floor(); 
    for x in(296,372): g.cap((x,216),(x,348),9,CH)
    g.cap((284,212),(382,212),11,CH)
    hip=(118,204); sho=(212,150)
    for k,a,c,s in(((136,274),(112,338),PN2,SH2),((144,272),(140,338),PN,SH)):
        g.cap(hip,k,32,c); g.cap(k,a,26,c); shoe(g,a,0,s)
    e=ik(sho,(302,200),58,56,1); g.cap(sho,e,22,TOP2); g.cap(e,(302,200),17,SK2); g.circ((302,200),10,SK2)
    g.cap(hip,sho,52,TOP); hd=(254,122); g.cap(sho,hd,20,SK2); head(g,hd,-32,1)
    a=90-20*t; e=pol(sho,58,a); h=pol(e,56,a); g.cap(sho,e,24,TOP2); g.cap(pol(sho,44,a),h,18,SK); g.circ(h,11,SK)
    for q in(1,-1): pass
    g.arrow((206,300),(172,294),5); g.arrow((222,300),(256,294),5)
@ex('scapula_set')
def _(g,t):
    # seen from above, lying on the front
    g.rr(60,30,340,392,22,FL)
    for s in(-1,1): g.cap((200+s*22,300),(200+s*28,400),38,PN)
    g.rr(150,150,250,310,30,TOP); g.cap((158,168),(242,168),46,TOP)
    g.circ((200,98),36,HR); g.cap((200,130),(200,150),30,SK2); g.circ((200,94),36,HR)
    for s in(-1,1):
        x=lerp(0,6,t); sh=(200+s*(66-x),lerp(168,174,t)); e=(200+s*(84-x),238); h=(200+s*(82-x),304)
        g.cap(sh,e,28,TOP2); g.cap(e,h,20,SK); g.circ(h,12,SK)
        o=lerp(34,21,t); g.poly([(200+s*(o-10),182),(200+s*(o+15),186),(200+s*(o-2),232)],'#7FC2B8')
        g.arrow((200+s*62,262),(200+s*30,262),6)
@ex('seated_rotation',1)
def _(g,t):
    g.floor(372)
    g.rr(140,120,260,250,10,CH)
    for x in(136,264): g.cap((x,250),(x,366),9,CH)
    g.rr(128,244,272,262,6,CH)
    o=t*16; w=42-abs(t)*9
    g.poly([(200-w+o,150),(200+w+o,150),(230,250),(170,250)],TOP); g.cap((200-w+o+8,152),(200+w+o-8,152),30,TOP); g.rr(168,220,232,262,12,TOP)
    for s in(-1,1):
        g.cap((200+s*20,256),(200+s*36,274),36,PN); g.cap((200+s*36,276),(200+s*36,352),27,PN2); g.cap((200+s*36,364),(200+s*42,364),17,SH)
    L=(200-w+o,158);R=(200+w+o,158); el=(L[0]-4+t*6,208);er=(R[0]+4+t*6,208)
    g.cap(R,er,23,TOP2); g.cap(er,(L[0]+16+t*6,172),18,SK2); g.circ((L[0]+14+t*6,170),10,SK2)
    g.cap(L,el,23,TOP2); g.cap(el,(R[0]-16+t*6,176),18,SK); g.circ((R[0]-14+t*6,174),10,SK)
    c=(200+o,98); g.cap((200+o,142),c,20,SK2); g.circ(c,29,HR); g.ell((c[0]+t*9,c[1]+5),23-abs(t)*2,26,0,SK); g.circ((c[0]+t*26,c[1]+9),4,SK2)
def lying(g,back=0,legs=None,arms=True,sho=(118,322),hip=(214,326)):
    g.rr(24,346,376,356,5,FL)
    c=(sho[0]-46,sho[1]-1); 
    g.cap(sho,c,19,SK2); head(g,c,180,1)
    mid=((sho[0]+hip[0])/2+10,(sho[1]+hip[1])/2-back)
    g.path([sho,mid,hip],44,TOP)
    if arms:
        e=(sho[0]+44,338); g.cap((sho[0]+6,330),e,19,TOP2); g.cap(e,(e[0]+44,339),15,SK); g.circ((e[0]+48,339),8,SK)
def leg(g,hip,k,a,c=PN,sc=SH,toe=0):
    g.cap(hip,k,34,c); g.cap(k,a,27,c); shoe(g,a,toe,sc)
@ex('pelvic_tilt')
def _(g,t):
    hip=(214,328-3*t)
    leg(g,hip,(272,262),(300,334),PN2,SH2); 
    lying(g,lerp(13,0,t),hip=hip); leg(g,hip,(268,262),(292,334))
    g.arrow((186,248),(186,292),7)
@ex('knee_rolls',1)
def _(g,t):
    g.rr(60,20,340,392,22,FL)
    for s in(-1,1):
        g.cap((200+s*42,140),(200+s*98,150),26,TOP2); g.cap((200+s*98,150),(200+s*140,152),19,SK); g.circ((200+s*142,152),12,SK)
    g.rr(154,118,246,262,28,TOP); g.cap((164,138),(236,138),44,TOP)
    g.cap((200,112),(200,92),26,SK2); g.circ((200,70),35,HR); g.ell((200,76),28,30,0,SK); g.circ((200,82),5,SK2)
    g.cap((176,258),(224,258),42,PN)
    for s in((-1,1) if t>0 else (1,-1)):
        h=(200+s*20,262); k=(200+s*17+t*74,308-abs(t)*8); a=(200+s*17+t*20,352)
        g.cap((a[0],a[1]),(a[0]+t*8,a[1]+16),20,SH); g.cap(k,a,27,PN2); g.cap(h,k,36,PN)
@ex('side_bend',1)
def _(g,t):
    L=22*t
    p=(200,226); n=pol(p,104,-90+L)
    def arm(s):
        q=pol(n,s*38,L); hx=(200+s*(46 if s*t>0 else 50),lerp(248,268,s*t) if s*t>0 else lerp(248,222,-s*t))
        e=ik(q,hx,58,56,s); g.cap(q,e,23,TOP2); g.cap(e,hx,17,SK); g.circ(hx,10,SK)
    standF(g,L); arm(-1); arm(1)
def chair(g):
    for a,b in(((300,190),(300,350)),((300,268),(356,268)),((356,268),(356,350))): g.cap(a,b,9,CH)
def armto(g,sho,h,L=60,sg=1,c=TOP2,s=SK,L2=60):
    e=ik(sho,h,L,L2,sg); g.cap(sho,e,23,c); g.cap(e,h,17,s); g.circ(h,10,s)
@ex('quad_stretch')
def _(g,t):
    g.floor(); chair(g); hip=(196,196); sho=(200,104); hd=(204,58)
    armto(g,sho,(298,190),64,1,TOP2,SK2,62)
    leg(g,hip,(196,268),(194,336),PN2,SH2)
    k=lp((204,268),(194,270),t); an=lp((176,330),(150,216),t)
    ankc=pol(k,72,lerp(96,232,t)); 
    g.cap(hip,k,34,PN); g.cap(k,ankc,27,PN); shoe(g,ankc,lerp(0,232,0) if t<.02 else lerp(5,148,t))
    g.cap(hip,sho,50,TOP); g.cap(sho,hd,20,SK2); head(g,hd)
    armto(g,sho,lp((180,212),(ankc[0]+2,ankc[1]-4),t),58,1,TOP2,SK,58)
@ex('half_squat')
def _(g,t):
    g.floor(); chair(g)
    a=(188,336);k=pol(a,72,-90+20*t);h=pol(k,74,-90-46*t);s=pol(h,90,-90+24*t);hd=pol(s,46,-90+12*t)
    g.cap(h,k,34,PN);g.cap(k,a,27,PN);shoe(g,a,0)
    g.cap(h,s,50,TOP);g.cap(s,hd,20,SK2);head(g,hd,-90+8*t); armto(g,s,(298,190),62,1)
@ex('hamstring_supine')
def _(g,t):
    hip=(214,326)
    leg(g,hip,(262,258),(300,334),PN2,SH2); lying(g,0,arms=False)
    k=pol(hip,74,lerp(-48,-84,t)); a=pol(k,72,lerp(40,-78,t)); 
    leg(g,hip,k,a,toe=lerp(0,-150,t) if t<1 else -150)
    gr=pol(hip,46,lerp(-48,-84,t)+ -14); armto(g,(122,318),(gr[0]-8,gr[1]),58,-1,L2=58)
@ex('leg_raise')
def _(g,t):
    hip=(214,326)
    leg(g,hip,(262,258),(300,334),PN2,SH2); lying(g)
    a=lerp(3,-34,t); k=pol(hip,74,a); an=pol(k,72,a); g.cap(hip,k,34,PN); g.cap(k,an,27,PN); shoe(g,an,a-80)
@ex('calf_wall')
def _(g,t):
    g.floor(); g.rr(318,40,336,352,3,CH)
    hip=lp((168,200),(188,206),t); sho=lp((200,112),(228,120),t); hd=(sho[0]+12,sho[1]-45)
    armto(g,(sho[0]+4,sho[1]),(312,128),58,1,TOP2,SK2,58)
    a=(104,336); g.cap(hip,ik(hip,a,72,80,-1) if 0 else lp(hip,a,.5),34,PN2); g.cap(lp(hip,a,.5),a,27,PN2); shoe(g,a,0,SH2)
    f=(226,336); leg(g,hip,ik(hip,f,74,74,-1),f)
    g.cap(hip,sho,50,TOP); g.cap(sho,hd,20,SK2); head(g,hd,-84); armto(g,sho,(312,146),58,1,L2=58)
@ex('calf_raise')
def _(g,t):
    g.floor(); chair(g); u=20*t; an=(196,336-u); toe=(222,344)
    hip=(200,196-u); sho=(202,106-u); hd=(206,60-u)
    g.cap(hip,(199,266-u),34,PN); g.cap((199,266-u),an,27,PN); g.cap((an[0]-2,an[1]+6),toe,16,SH)
    g.cap(hip,sho,50,TOP); g.cap(sho,hd,20,SK2); head(g,hd); armto(g,sho,(298,190),62,1,L2=60)
    g.arrow((150,320),(150,284),6)
@ex('ankle_bend',1)
def _(g,t):
    g.rr(24,262,376,274,5,FL) if 0 else None
    k=(60,150); a=(214,206); g.cap(k,a,62,PN); g.cap((176,192),a,46,SK2)
    d=-62+t*30; h=pol(a,22,150)
    q=pol(a,18,98); g.cap(q,pol(q,104,d),44,SH); g.cap(q,pol(q,60,d),50,SH); g.circ(q,28,SH)
    g.rr(40,216,150,300,16,CH)
    r=150
    g.arrow(pol(a,r,-44),pol(a,r,-66),6); g.arrow(pol(a,r,-24),pol(a,r,-2),6)
@ex('foot_edges',1)
def _(g,t):
    g.floor(330)
    for s in(-1,1):
        x=200+s*72; g.cap((x,60),(x,220),62,PN); g.cap((x,220),(x,262),44,SK2)
        ang=s*t*20; c=(x,292-abs(t)*5)
        g.ell(c,46,32,ang,SH); g.ell(pol(c,24,90+ang),44,9,ang,SH2)
@ex('elbow_bend')
def _(g,t):
    g.rr(120,190,232,430,46,TOP); g.cap((178,196),(182,140),44,SK2); head(g,(184,98),-90,1,56)
    s=(180,226); e=(184,322); a=lerp(78,-62,t); h=pol(e,92,a)
    g.cap(s,e,42,TOP2); g.cap(e,h,30,SK); g.circ(h,20,SK)
@ex('forearm_turn',1)
def _(g,t):
    # elbow by the side, forearm forward; palm turns up and down
    g.cap((40,60),(70,210),66,TOP2); g.cap((70,214),(236,214),50,SK2); g.cap((90,214),(236,214),46,SK)
    q=(t+1)/2*180; H=lerp(18,46,abs(math.cos(math.radians(q)))) if 0 else 20+28*abs(math.sin(math.radians(q)))
    c=SK if t>0 else SK2
    g.rr(232,214-H,300,214+H,16,c)
    n=4
    for i in range(n):
        y=214+(i-1.5)*(H*2-10)/4; g.cap((296,y),(352-abs(i-1.3)*7,y),max(13,H*2/4.6),c)
    ty=214-math.sin(math.radians(q))*(H+16)
    g.cap((246,214),(286,ty),17,c)
    y=330; r=44
    pts=[pol((270,322),r,v) for v in range(200,341,10)]
    for a,b in zip(pts,pts[1:]): g.cap(a,b,6,AR)
    g.arrow(pol((270,322),r,330),pol((270,322),r,352),6); g.arrow(pol((270,322),r,210),pol((270,322),r,188),6)
@ex('wrist_updown',1)
def _(g,t):
    g.rr(20,236,232,254,5,CH); g.rr(50,254,66,392,3,CH); g.cap((20,204),(110,206),58,TOP2); g.cap((100,207),(232,210),40,SK)
    a=-42*t; w=(238,210); p=pol(w,50,a); g.cap(w,p,34,SK); g.cap(p,pol(p,50,a+4),19,SK); g.cap(pol(w,24,a),pol(pol(w,24,a),42,a+26),14,SK2)
    g.arrow(pol(w,132,-26),pol(w,132,-46),6); g.arrow(pol(w,132,26),pol(w,132,46),6)
def handtop(g,w,a,spread=6,curl=0):
    p=pol(w,44,a); 
    g.cap(pol(w,4,a),p,58,SK)
    for i,L in enumerate((50,60,56,42)):
        o=(i-1.5)*15.5; b=pol(pol(w,62,a),o,a+90); g.cap(b,pol(b,L*(1-curl)+2,a+(i-1.5)*spread),14.5,SK)
    th=pol(pol(w,22,a),-24,a+90); g.cap(th,pol(th,44*(1-.35*curl),a-lerp(48,8,curl)),16,SK2 if curl>.5 else SK)
@ex('wrist_side',1)
def _(g,t):
    g.rr(20,90,380,330,16,CH); g.cap((10,214),(90,214),66,TOP2); g.cap((84,214),(196,212),44,SK); handtop(g,(204,212),20*t,2)
@ex('hand_open')
def _(g,t):
    g.cap((200,400),(200,300),50,SK2); g.cap((200,400),(200,380),70,TOP2)
    w=(200,276); a=-90; c=1-t
    g.cap(pol(w,-4,a),pol(w,48,a),76,SK)
    for i,L in enumerate((74,88,82,62)):
        o=(i-1.5)*20; b=pol(pol(w,74,a),o,a+90); L2=L*(1-c)+4; g.cap(b,pol(b,L2,a+(i-1.5)*8*t),18,SK)
        if c>.4: 
            k=(c-.4)/.6; g.cap(b,pol(b,30*k,90),17,SK2)
    th=(w[0]-32,w[1]-16); g.cap(th,pol(th,lerp(50,62,t),lerp(-38,-142,t)),20,SK2 if t<.5 else SK)
def main():
    names=sys.argv[2:] or list(E); prev=[]
    for n in names:
        f,two=E[n]
        up=[i/11 for i in range(12)]; sm=lambda x:x*x*(3-2*x)
        if two: seq=[(0,500)]+[(sm(x),55) for x in up[1:-1]]+[(1,900)]+[(sm(x),55) for x in up[-2:0:-1]]+[(0,300)]+[(-sm(x),55) for x in up[1:-1]]+[(-1,900)]+[(-sm(x),55) for x in up[-2:0:-1]]
        else: seq=[(0,800)]+[(sm(x),55) for x in up[1:-1]]+[(1,1100)]+[(sm(x),55) for x in up[-2:0:-1]]
        fr=[];du=[]
        for t,ms in seq:
            g=D(); f(g,t); fr.append(g.im.resize((N,N),Image.LANCZOS)); du.append(ms)
        fr[0].save(f'{OUT}/{n}.webp',save_all=True,append_images=fr[1:],duration=du,loop=0,quality=80,method=4)
        os.makedirs(f'{OUT}/thumb',exist_ok=True)
        fr[11].resize((168,168),Image.LANCZOS).save(f'{OUT}/thumb/{n}.webp',quality=85)
        prev.append((n,fr[0] if not two else fr[seq.index((-1,900))],fr[11]))
    C=6; w=200
    P=Image.new('RGB',(C*2*w//1,((len(prev)+C-1)//C)*(w+16)),'white');q=ImageDraw.Draw(P)
    for i,(n,a,b) in enumerate(prev):
        x=(i%C)*2*w;y=i//C*(w+16); P.paste(a.resize((w-2,w-2)),(x,y+14)); P.paste(b.resize((w-2,w-2)),(x+w-1,y+14)); q.text((x+4,y+1),n,fill='black')
    P.save('/tmp/exercise-sheet.png')
main()
