#!/usr/bin/env python3
"""Tabellen, Koerper und Sprites fuer Wobblers -> tab_*.bin, bodies.inc"""
import math
def w(n,b): open(n,'wb').write(bytes(b))
# Logarithmus von d=(dx*dx+dy*dy)>>4 (Viertelpunkte) in 1/256 Oktave; Seite = d&15, Zeiger = d>>4 (so spart der 6502 das Schieben)
lg=[max(0,round(256*math.log2(i+.5))) for i in range(4096)]
w('tab_lgl.bin',[lg[(i&255)<<4|i>>8]&255 for i in range(4096)]);w('tab_lgh.bin',[lg[(i&255)<<4|i>>8]>>8 for i in range(4096)])
ll=[max(0,round(512*math.log2(max(1,i))-1024)) for i in range(256)]                          # Sollaenge -> gleiches Mass
kp=[round(256*(1-2**(-i/512))) for i in range(256)];kn=[round(256*(2**((256-i)/512)-1)) for i in range(256)]
w('tab_k.bin',[x&255 for x in ll]+[x>>8 for x in ll]+kp+kn)
wv=[]
for i in range(256): wv.append(int(127.5+127.4*math.sin(2*math.pi*i/256)))
for i in range(256): wv.append(int(127.5+127.4*math.tanh(3*math.sin(2*math.pi*i/256))/math.tanh(3)))
for i in range(256): p=i/256;wv.append(int(255*p/.2) if p<.2 else int(255*(1-p)/.8))
for i in range(256): wv.append(int(127.5+127.4*math.sin(4*math.pi*i/256)))
w('tab_wave.bin',wv)
# ---- Koerper: Name, Punkte x, y, Verbindungen a,b,Art (1 = Muskel)
B=[
('DACKEL',[6,14,34,42,16,32,46],[0,16,16,0,0,0,26],[1,2,1,2,0,5,1,2,0,3,4,5,0,5],[2,6,0,3,4,3,4,5,2,1,2,1,1,6],[0,0,0,0,0,0,1,1,1,1,1,1,0,0]),
('HOPPELEI',[8,40,24,10,38],[0,0,20,30,30],[0,1,0,2,2,3,0,1],[2,2,1,3,4,4,3,4],[0,0,1,0,0,1,1,1]),
('WURM',[0,9,18,27,36,45],[0,6,0,6,0,6],[0,1,2,3,4,0,1,2,3],[1,2,3,4,5,2,3,4,5],[0,0,0,0,0,1,1,1,1]),
('STELZE',[12,36,16,32,24,24],[0,0,20,20,34,46],[0,1,2,2,3,4,0,1,0,5,5],[2,3,3,4,4,5,3,2,1,2,3],[0,0,0,0,0,0,1,1,1,1,1]),
('KRABBE',[0,10,24,38,47,14,34],[0,14,20,14,0,2,2],[0,1,2,3,1,1,3,2,2,0,4,5,0],[1,2,3,4,3,5,6,5,6,5,6,6,2],[0,0,0,0,0,0,0,1,1,1,1,0,0]),
('QUALLE',[24,8,40,12,24,36],[40,24,24,0,4,0],[0,0,1,1,2,0,1,2,3,4,0,0],[1,2,2,3,5,4,4,4,4,5,3,5],[0,0,0,0,0,0,1,1,1,1,0,0]),
('GIRAFFE',[4,12,32,40,8,36,46,2],[0,18,18,0,28,28,36,34],[0,3,1,1,2,4,1,2,5,6,0,3,4,0],[1,2,2,4,5,5,5,4,6,3,2,1,7,3],[0,0,0,0,0,0,0,0,0,1,1,1,0,1]),
]
o=[]; c=[]
for n,x,y,a,b,t in B:
    x=[v+8 for v in x]
    r=[len(x),len(a)]+x+[0]*(8-len(x))+y+[0]*(8-len(y))+[p|q<<3|k<<6 for p,q,k in zip(a,b,t)]+[0]*(16-len(a))
    nm=[ord(z)-32 for z in n]; r+=nm+[0]*(12-len(nm))+[255,0]
    assert len(r)==48; o.append(r)
    c.append('{"%s",%d,%d,{%s},{%s},{%s},{%s},{%s}},'%(n,len(x),len(a),*[','.join(map(str,q)) for q in(x,y,a,b,t)]))
open('bodies.inc','w').write('bodies:\n'+'\n'.join('\t.byte '+','.join(map(str,r)) for r in o)+'\nNBODY = %d\n'%len(o))
import os
if os.environ.get('CMODEL'): open(os.environ['CMODEL'],'w').write('Body B[]={\n'+'\n'.join(c)+'\n};\n#define NB %d\n'%len(c))
# ---- Sprites (je 64 Byte)
S=[]
def mc(f): # f(x 0..11,y)-> 0..3
    b=[]
    for y in range(21):
        for i in range(3):
            v=0
            for k in range(4): v=v<<2|f(i*4+k,y)
            b.append(v)
    S.append(b+[0])
def hi(f):
    b=[]
    for y in range(21):
        for i in range(3):
            v=0
            for k in range(8): v=v<<1|(1 if f(i*8+k,y) else 0)
            b.append(v)
    S.append(b+[0])
def eyes(px,py,lid,r=5.2,cx=(5.6,17.4),cy=10,pr=2.6):
    def f(x,y):
        X=x*2+1;Y=y+.5
        for c in cx:
            d=math.hypot(X-c,Y-cy)
            if d<=r:
                if lid==2: return 1 if abs(Y-cy-1)<1 else 2
                if lid==1 and Y<cy-1: return 1
                e=math.hypot(X-c-px,Y-cy-py)
                if e<pr: return 1
                return 2
            if d<=r+1.6: return 1
        return 0
    return f
mc(eyes(1.6,.6,0));mc(eyes(-1.6,.6,0));mc(eyes(0,0,2));mc(eyes(0,2,1))                       # 0-3 Auge rechts, links, zu, muede
sm=dict(r=3.4,cx=(6.4,15.6),cy=6,pr=1.7)
mc(eyes(1,0,0,**sm));mc(eyes(0,0,2,**sm))                                                    # 4,5 klein
def moon(x,y):
    X=x+.5-12;Y=(y+.5-10.5)*1.0
    if math.hypot(X,Y)>10.2: return 0
    for a,b,r in((-4,-3,2.2),(3,3,2.8),(-3,5,1.4),(4,-5,1.5),(0,-1,1.0)):
        if math.hypot(X-a,Y-b)<r and (x+y)&1: return 0
    return 1
hi(moon)                                                                                      # 6
w('spr.bin',sum(S,[]))

# ---- Waldkante: 256 Hoehen (0-23), periodisch
import random
R=random.Random(7);H=[3+int(1.5+1.5*math.sin(i*2*math.pi/64)) for i in range(256)]
x=0
while x<256:
    t=R.randint(10,23);w2=R.randint(4,7)
    for d in range(-w2,w2+1):
        k=(1-abs(d)/(w2+1));lv=t*k;lv=lv-(abs(d)%2)*2 if abs(d)>1 else lv
        H[(x+d)%256]=max(H[(x+d)%256],int(lv))
    x+=R.randint(6,17)
G=[R.choice([0,0,0,1,1,2,3]) for _ in range(256)]
w('tab_wald.bin',[h|0 for h in H]+G)
# ---- Beine fuer das Logo im Vorspann: 4 Schritte, 2 zappelnd in der Luft
S=[]
def leg(hip,knee,foot,toe):
    P=set()
    def ln(a,b):
        n=max(abs(a[0]-b[0]),abs(a[1]-b[1]),1)
        for i in range(n+1):
            x=round(a[0]+(b[0]-a[0])*i/n);y=round(a[1]+(b[1]-a[1])*i/n)
            for q in(0,1): P.add((x+q,y))
    ln(hip,knee);ln(knee,foot);ln(foot,toe);ln((foot[0],foot[1]-1),(toe[0],toe[1]-1))
    return P
for k in range(4):
    a=[(4,18),(9,19),(14,17),(8,14)][k];hi(lambda x,y,P=leg((11,0),((11+a[0])//2+3,9),a,(a[0]+4,a[1])):(x,y) in P)
for k in range(2):
    a=[(5,3),(13,2)][k];hi(lambda x,y,P=leg((9,20),(9+k*3,11),a,(a[0]+k*3-1,0)):(x,y) in P)
w('gagspr.bin',sum(S,[]))
