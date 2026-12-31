import math,random,struct,sys
sys.path.insert(0,'../planet')
from kolumne import tables,STD
from dorf import dorf
def pack(d):
    H={};o=bytearray();lit=bytearray();i=0
    def fl():
        nonlocal lit
        while lit: o.append(min(128,len(lit))-1);o.extend(lit[:128]);lit=lit[128:]
    while i<len(d):
        best=(0,0)
        for j in H.get(d[i:i+3],[])[-400:]:
            n=3
            while n<129 and i+n<len(d) and d[j+n]==d[i+n]: n+=1
            if n>best[0]: best=(n,i-j)
        n=best[0]
        if n>=4: fl();o.append(0x80|n-3);o.extend(struct.pack('<H',best[1]))
        else: n=1;lit.append(d[i])
        for k in range(i,i+n): H.setdefault(d[k:k+3],[]).append(k)
        i+=n
    fl();o.append(255);return bytes(o)
O,V=STD;W=[0,2,4,5,6,7,8,12]
M=[(11,12,O,V),       # 0 frei
 (2,10,O,W),(12,15,O,[0,3,4,5,6,7,8,12]),(9,8,O,W),(6,14,O,W),(11,5,O,W),(11,12,O,W),(4,10,O,W), # 1 Ziegel 2 hell 3 ocker 4 blau 5 gruen 6 Beton 7 rosa
 (9,2,O,[0,2,3,4,5,6,8,12]),(11,6,O,[0,2,3,4,5,6,8,12]),           # 8 Ziegeldach 9 Schiefer
 (11,5,'0M',[0,1,1,2,2,3,3,4]),(11,15,O,[1,2,3,4,5,6,8,10]),          # 10 Wiese 11 Strasse
 (9,5,O,[1,2,3,4,5,6,7,8]),(6,4,O,[0,1,2,3,4,6,8,12]),             # 12 Laub 13 Himmel oben
 (10,4,'MDY',[0,1,2,3,4,5,6,7]),(6,1,O,[0,2,4,5,6,8,9,12])]        # 14 Abendrot 15 weiss/blau
dt,att=tables(M);c=lambda m,s:m*8+s
C=dict(SCHWARZ=c(13,0),STAR=c(13,7),GLUT=c(13,7),MOND=c(13,7),STAMM=c(3,2),MAST=c(6,3),SCHILD=c(15,5),GEHWEG=c(11,4),STRASSE=c(11,2),STRICH=c(11,6),LICHT=c(11,7),DACH=c(8,5),DACH2=c(9,5))
P=lambda b,n=256:bytes(b)+bytes(n-len(b))
R=random.Random(4)
rl=[65535]*2+[65536//w for w in range(2,256)]
iz=[round(3276800*256/(32768+(y+.5)*128)) for y in range(256)]
sn=[round(math.sin(math.pi*(x+.5)/256)*255) for x in range(256)]
rez=(bytes(v&255 for v in rl)+bytes(v>>8 for v in rl))
win=b''
for n in range(1,9):
    p=bytearray(256)
    for u in range(256):
        k=int(u*n/256);f=u*n/256-k
        if .27<f<.73: p[u]=k+1
        if n>=3 and k==n//2: p[u]=(0x80|k+1) if .24<f<.76 else 0
    win+=p
lg=[0]+[round(32*math.log2(v)) for v in range(1,256)]
ex=[min(255,round(255*2**(-i/32))) for i in range(256)]
ci=[round(255*math.sqrt(max(0,1-((u-127.5)/128)**2))) for u in range(256)]
ha=[R.randrange(256) for _ in range(256)]
def leaf(a): return bytes(c(12,max(0,min(7,a+R.choice([-2,-1,0,0,1,1])))) for _ in range(256))
tw=(win+bytes(ci)+bytes(ha)+leaf(4)+leaf(2))
# Himmel: 200 Stufen von Nacht bis Abendrot; Zeile y zeigt himmel[y+ab]
h=[]
for i in range(200):
    if i<50: k=c(13,0)
    elif i<64: k=c(13,1)
    elif i<80: k=c(13,2)
    elif i<94: k=c(13,3)
    elif i<106: k=c(13,4)
    elif i<117: k=c(13,5)
    elif i<127: k=c(13,6)
    elif i<136: k=c(14,0)
    elif i<143: k=c(14,1)
    elif i<149: k=c(14,2)
    elif i<154: k=c(14,3)
    elif i<159: k=c(14,4)
    elif i<164: k=c(14,5)
    elif i<169: k=c(14,6)
    else: k=c(14,7)
    h.append(k)
vt=(dt+P(bytes(att)+bytes((y+4)<<4|x+4 for y,x in sorted(((y,x) for y in range(-4,5) for x in range(-4,5)),key=lambda q:q[0]**2+q[1]**2)))+P(h)+b''.join(bytes(p) for p in([v&255 for v in iz],[v>>8 for v in iz],sn)))
# Figuren 16x32: . leer, S Hemd, H Haut, B Haare, J Jeans, K schwarz, G grau, Y gelb, W weiss, R rot, F Fell
col={'.':0,'S':0x80,'H':c(3,6),'B':c(3,1),'J':c(4,3),'K':c(13,0),'G':c(6,5),'Y':c(13,7),'W':c(15,5),'R':c(1,5),'F':c(3,4),'D':c(3,2)}
kid="""
................
.....BBBBBB.....
....BBBBBBBB....
....BBBBBBBB....
....BBBBBBBB....
....BHBBBBHB....
.....HHHHHH.....
......HHHH......
....SSSSSSSS....
...SSSSSSSSSS...
..SSSSSSSSSSSS..
..SSSSSSSSSSSS..
..SSSSWWWWSSSS..
..SSSSWWWWSSSS..
.SSSSSSSSSSSSSS.
.HHSSSSSSSSSSHH.
GGGHSSSSSSSSHGGG
.G.JJJJJJJJJJ.G.
...JJJJJJJJJJ...
...JJJJKKJJJJ...
...JJJ.KK.JJJ...
...JJJ.KK.JJJ...
...JJJ.KK.JJJ...
...JJJ.RR.JJJ...
...WWW.KK.JJJ...
..GGGG.KK.JJJ...
.......KK.JJJ...
.......KK.WWW...
.......KK.GGGG..
.......KK.......
.......KK.......
.......KK.......
"""
dog="""
................
...K......K.....
..KFK....KFK....
..KFFKKKKFFK....
..KFFFFFFFFK....
..KFYKFFKYFK....
..KFKKFFKKFK....
...KFFKKFFK.....
...KFFKKFFK.....
...KFFFFFFK..K..
....KFRRFK..KFK.
....KKRRKKKKFFK.
...KFFFFFFFFFK..
..KFFFFFFFFFFK..
..KFFWWWWFFFFK..
..KFFWWWWFFFFK..
..KFFFWWFFFFFK..
..KFFFFFFFFFFK..
..KFFFFFFFFFFK..
..KFKFFFFFKFFK..
..KFKKKKKKKFFK..
..KFK.....KFFK..
..KFK......KFK..
..KFK......KFK..
..KFK......KFK..
..KFK......KFK..
..KFK......KFK..
..KDK......KDK..
.KDDK.....KDDK..
.KKKK.....KKKK..
................
................
"""
pfeil="""
................
................
.....YYYYYY.....
.....YYYYYY.....
.....YYYYYY.....
.....YYYYYY.....
.....YYYYYY.....
.....YYYYYY.....
.....YYYYYY.....
YYYYYYYYYYYYYYYY
.YYYYYYYYYYYYYY.
..YYYYYYYYYYYY..
...YYYYYYYYYY...
....YYYYYYYY....
.....YYYYYY.....
......YYYY......
.......YY.......
................
................
................
................
................
................
................
................
................
................
................
................
................
................
................
"""
kid2=kid.replace("...WWW.KK.JJJ...","...JJJ.KK.JJJ...",1)
L=[l for l in kid.strip().split('\n')]
kid2='\n'.join(l[::-1] if 17<=i<29 else l for i,l in enumerate(L))
pl=pfeil.strip().split('\n')[2:17];pf2='\n'.join(['.'*16]+[l for l in pl for _ in (0,1)]+['.'*16])
def tex(t):
    r=t.strip().split('\n');assert len(r)==32 and all(len(l)==16 for l in r),[len(l) for l in r]
    return bytes(col[r[y][x]] for x in range(16) for y in range(32))
tx=(tex(kid)+tex(kid2)+tex(dog)+tex(pf2))
d,_,_=dorf();all_=tw+vt+rez+tx+d;z=pack(all_);open('alles.bin','wb').write(z);print('gepackt',len(all_),'->',len(z))
open('gen.inc','w').write(''.join(f'C_{k}={v}\n' for k,v in C.items())+f'DORFLEN={len(d)}\n')
T=[min(65535,round(16.3516*2**(n/12)*16777216/985248)) for n in range(72)]
open('ton.bin','wb').write(bytes(t&255 for t in T)+bytes(t>>8 for t in T))
# Lenker: 3 Sprites (je 12x21 Punkte, mehrfarbig) nebeneinander, dazu die Zeitung
import math as mm
g=[[0]*36 for _ in range(21)]
def strich(x0,y0,x1,y1,w,c):
    for i in range(101):
        x=x0+(x1-x0)*i/100;y=y0+(y1-y0)*i/100
        for dy in range(-3,4):
            for dx in range(-3,4):
                if abs(dy)<=w/2 and abs(dx)<=w/3 and 0<=round(x+dx)<36 and 0<=round(y+dy)<21: g[round(y+dy)][round(x+dx)]=c
# 1 dunkelgrau (gemeinsam), 2 hellgrau (eigen), 3 Haut (gemeinsam)
strich(4,7,11,6,2,2);strich(31,7,24,6,2,2);strich(11,6,15,15,2,2);strich(24,6,20,15,2,2);strich(12,9,23,9,1,2);strich(15,15,20,15,3,2);strich(17.5,14,17.5,21,3,1)
for y in range(7,12):
    for x in range(14,22): g[y][x]=1 if y in(7,11) or x in(14,21) else 2
for x0 in(1,29):
    for y in range(4,11):
        for x in range(x0,x0+6):
            if (y in(4,10)) and x in(x0,x0+5): continue
            g[y][x]=3 if y>4 else 1
    for y in(6,8): g[y][x0+1 if x0>10 else x0+4]=1
for y in range(11,21):
    for x in range(0,3+(y-11)//4): g[y][x]=1;g[y][35-x]=1
out=b''
for s_ in range(3):
    b=bytearray(64)
    for y in range(21):
        for x in range(12): b[y*3+x//4]|=[0,1,2,3][g[y][s_*12+x]]<<(6-2*(x%4))
    out+=bytes(b)
z=bytearray(64)
for y in range(8):
    for x in range(20):
        if (y in(0,7) and x in(0,19)): continue
        if y in(2,4) and 3<x<16 and x%5: continue
        z[y*3+x//8]|=128>>(x%8)
open('lenk.bin','wb').write(out+bytes(z))
# Spule: 3 Drehstellungen, 24x21 einfarbig
o=b''
for f in range(3):
    b=bytearray(64)
    for y in range(21):
        for x in range(24):
            dx,dy=(x-11.5),(y-10)*1.0;r=mm.hypot(dx,dy);a=(mm.degrees(mm.atan2(dy,dx))+f*20)%60
            if 7.6<=r<=10.3 or (4.6<=r<7.6 and a<16): b[y*3+x//8]|=128>>(x%8)
    o+=bytes(b)
open('spule.bin','wb').write(o)
