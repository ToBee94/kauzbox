import math,struct
from kolumne import tables,STD
# ---- Materialien (dunkel, mittel, Slots, 8 Stufen)
O,V=STD
M=[(6,14,O,[2,3,4,5,6,7,8,11]),      # 0 Wasser
 (5,13,O,[1,2,3,4,5,6,7,8]),         # 1 Wiese
 (5,13,O,[1,1,2,2,3,4,5,6]),         # 2 Wald
 (9,8,O,[1,2,3,4,6,7,8,9]),          # 3 Fels
 (14,1,O,[2,3,4,5,6,7,8,8]),         # 4 Schnee
 (9,8,O,[4,5,6,7,8,9,10,11]),        # 5 Sand
 (11,12,O,V),                        # 6 Grau
 (2,10,O,V),                         # 7 Rot
 (6,4,O,[0,1,2,3,4,6,7,8]),          # 8 Himmel oben
 (10,4,'MDY',[0,1,2,3,4,6,7,8]),     # 9 Himmel am Horizont
 (10,4,'0M',[0,1,1,2,2,3,3,4]),      # 10 Dunst
 (15,1,O,V),                         # 11 Weiss
 (4,10,O,V),                         # 12 Violett
 (3,1,O,V),                          # 13 Neon
 (11,12,O,V),                        # 14 Haus mit Fenstern
 (8,7,'0Y',[0,1,2,3,3,4,4,4])]       # 15 Licht
c=lambda m,s:m*8+s
dt,att=tables(M)
fog1=bytes([c(k>>3,max(0,(k&7)-1)) if k>>3 not in(8,9,10,15) else k for k in range(128)])
fog2=bytes([c(10,min(7,2+(k&7)//2+(3 if k>>3==4 else 1 if k>>3 in(1,3,5) else 0))) if k>>3 not in(8,9,10,15) else k for k in range(128)])
S=61.;Z=[z for z in range(2,32)]+[z for z in range(33,65,2)]+[z for z in range(67,133,4)]
lz=[max(0,min(255,round(35*math.log2(2*S/z)-1))) for z in Z]+[0]*(64-len(Z));assert len(lz)==64
log=bytes([0,0]+[round(35*math.log2(d/2)) for d in range(2,256)]);exp=bytes([min(255,round(2**(s/35))) for s in range(256)])
sky=bytearray(256)
for i in range(256):
    d=100-i     # Zeilen ueber dem Horizont
    if d<=0: k=c(9,1) if d>-2 else c(10,7) if d>-6 else c(10,6) if d>-12 else c(10,5)
    elif d<4: k=c(9,7)
    elif d<7: k=c(9,6)
    elif d<11: k=c(9,5)
    elif d<15: k=c(9,4)
    elif d<19: k=c(9,3)
    elif d<23: k=c(9,2)
    elif d<27: k=c(9,1)
    elif d<33: k=c(9,0)
    elif d<39: k=c(8,7)
    elif d<43: k=c(8,6)
    elif d<48: k=c(8,5)
    elif d<55: k=c(8,4)
    elif d<62: k=c(8,3)
    elif d<71: k=c(8,2)
    elif d<84: k=c(8,1)
    else: k=c(8,0)
    sky[i]=k
sn=[min(65535,round(65536*math.sin((i+.5)*math.pi/512))) for i in range(256)]
s=[0x4B5A]
def rn(): s[0]=(s[0]*5+0x3113)&65535; return s[0]>>8
T=bytes(rn() for _ in range(256));seed2=s[0]
pg=lambda b:bytes(b)+bytes(-len(b)%256)
tab=dt+att+fog1+pg(fog2+bytes(lz))+log+exp+bytes(sky)+bytes(256)+bytes(v&255 for v in sn)+bytes(v>>8 for v in sn)+T
open('tabs.bin','wb').write(tab)
# ---- Erzeugung: Form der Hoehe, Grundstoff
sea=126;shape=[];matA=[];matB=[]
for h in range(256):
    if h<sea: shape.append(40)
    else: shape.append(min(250,round(41+(h-sea)*1.3+((h-sea)/40)**2.4*14)))
    def mat(forest):
        if h<sea: return c(0,max(0,min(3,3-(sea-h)//9)))
        if h<sea+3: return c(5,3)
        if h<sea+24: return c(2 if forest else 1,3)
        if h<sea+44: return c(3 if not forest else 2 if h<sea+32 else 3,3)
        return c(4,3)
    matA.append(mat(0));matB.append(mat(1))
slope=[max(-3,min(4,round((d if d<128 else d-256)*.55)))&255 for d in range(256)]
open('gen.bin','wb').write(bytes(shape)+bytes(matA)+bytes(matB)+bytes(slope))
open('gen.inc','w').write(f'SEED2=${seed2:04x}\nSEA={sea}\nNZ0=30\nNZ1=46\nNZ2={len(Z)}\n')
# ---- Farben der Baukacheln 0-15 und Hoehen
pal=[c(1,4),c(2,5),c(0,4),c(5,4),c(3,4),c(4,5),c(6,2),c(6,5),c(7,3),c(7,5),c(11,6),c(12,3),c(13,4),c(14,4),c(15,7),c(6,0)]
open('pal.bin','wb').write(bytes(pal))

# ---- Sprites: Mond (hires, mit Kratern wie Pupillen), 21 Zeilen
import random
random.seed(7);spr=[]
def moon(cr):
    b=bytearray(64)
    for y in range(21):
        for x in range(24):
            dx,dy=x-11.5,y-10;r=math.hypot(dx,dy)
            on=r<10.6
            for (ax,ay,ar) in cr:
                q=math.hypot(x-ax,y-ay)
                if q<ar and ((x+y)&1 or q<ar-1.6): on=False
            if r<10.6 and dx+dy*.6>8.2 and (x+y)&1: on=False
            if on: b[y*3+x//8]|=128>>(x&7)
    return bytes(b)
open('moon.bin','wb').write(moon([(14,8,4.6),(6,15,2.2),(7,5,1.6)])+moon([(9,11,4.4),(17,5,1.9),(16,16,1.7)]))

# ---- Noten (PAL), Pentatonik ab C2, 5 Oktaven
fr=[round(65.406*2**(o+s/12)*16777216/985248) for o in range(5) for s in (0,3,5,7,10)]
open('noten.bin','wb').write(bytes(f&255 for f in fr)+bytes(f>>8 for f in fr))
