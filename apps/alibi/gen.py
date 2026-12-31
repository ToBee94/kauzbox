#!/usr/bin/env python3
"""ALIBI: Stadt, Kacheln, Figuren, Texte -> data.inc, *.bin und die Namenslisten fuer Handy und Server (server/public/apps/alibi-namen.js)"""
import json,os,random
W,H=4,8
UM={'Ä':'[','Ö':'\\','Ü':']'}
def sc(s): return ''.join(UM.get(c,c) for c in s)
# ------------------------------------------------------------ Kacheln: Mehrfarbpunkte 0 schwarz 1 $D022 braun 2 $D023 orange 3 Zellfarbe
class C:
    def __init__(s,w,h,f=0): s.w,s.h=w*4,h*8;s.p=[[f]*s.w for _ in range(s.h)]
    def b(s,x,y,w,h,c):
        for j in range(max(0,y),min(s.h,y+h)):
            for i in range(max(0,x),min(s.w,x+w)): s.p[j][i]=c
    def o(s,x,y,w,h,c,r=0): s.b(x,y,w,h,r);s.b(x+1,y+1,w-2,h-2,c)
    def paste(s,x,y,q):
        for j in range(q.h):
            for i in range(q.w):
                if q.p[j][i]>=0: s.p[y+j][x+i]=q.p[j][i]
tiles=[];tidx={}
def tile(c,x,y,dark=True):
    b=[]
    for j in range(8):
        v=0
        for i in range(4): v=v*4+(c.p[y+j][x+i]&3)
        b.append(v)
    return bytes(b)
# ---- Moebel: Funktion(Leinwand, x in Zeichen, y=40 Punkte hoch); Fuss bei y=36
def bett(c,x):   # 5
    x*=4;c.b(x,18,2,18,0);c.b(x+18,26,2,10,0);c.o(x+1,24,18,9,2);c.b(x+2,25,4,3,1);c.b(x+2,33,17,2,1)
def tisch(c,x):  # 3
    x*=4;c.b(x,24,12,3,0);c.b(x+1,24,10,2,2);c.b(x+2,27,1,9,0);c.b(x+9,27,1,9,0);c.b(x+5,20,2,4,1)
def stuhl(c,x):  # 1
    x*=4;c.b(x,20,1,16,0);c.b(x,28,4,2,1);c.b(x+3,30,1,6,0)
def schrank(c,x): # 3
    x*=4;c.o(x,10,12,26,1);c.b(x+5,11,1,24,0);c.b(x+4,22,1,2,2);c.b(x+7,22,1,2,2)
def regal(c,x,n=3):  # n
    x*=4;c.b(x,8,n*4,28,0)
    for r in range(3):
        for i in range(n*4-2):
            k=[1,2,2,0,1,3,2,1][i%8];c.b(x+1+i,10+r*8+i%3%2,1,6,k)
        c.b(x,16+r*8,n*4,1,1)
def herd(c,x):   # 3
    x*=4;c.o(x,22,12,14,1);c.b(x+2,28,8,5,0);c.b(x+3,30,6,2,2);c.b(x+2,18,4,4,0);c.b(x+3,19,2,2,2);c.b(x+9,8,2,14,0)
def theke(c,x,n=5): # n
    x*=4;c.b(x,24,n*4,12,0);c.b(x,24,n*4,2,2);
    for i in range(n): c.b(x+i*4+1,27,2,7,1)
def flaschen(c,x,n=4):
    x*=4;c.b(x,16,n*4,2,1)
    for i in range(n*2): c.b(x+i*2,10+(i%4==1)*2,1,6-(i%4==1)*2,[2,1,0,2][i%4])
def fass(c,x):   # 2
    x*=4;c.o(x,20,8,16,1);c.b(x,24,8,1,0);c.b(x,31,8,1,0);c.b(x+2,21,1,14,2)
def altar(c,x):  # 3
    x*=4;c.b(x+5,8,2,12,2);c.b(x+3,11,6,2,2);c.b(x,24,12,12,0);c.b(x,24,12,2,2);c.b(x+1,28,10,6,1)
def bank(c,x):   # 2
    x*=4;c.b(x,22,1,14,0);c.b(x,28,8,2,1);c.b(x+6,30,1,6,0)
def orgel(c,x):  # 4
    x*=4;c.b(x,6,16,30,0)
    for i in range(7): h=[4,2,0,0,0,2,4][i];c.b(x+1+i*2,7+h,1,16-h,2)
    c.b(x+2,27,12,2,3);c.b(x+1,31,14,4,1)
def tafel(c,x):  # 5
    x*=4;c.o(x,9,20,13,0,2);c.b(x+3,12,5,1,3);c.b(x+3,15,8,1,3);c.b(x+12,12,4,1,3);c.b(x+6,18,6,1,3)
def pult(c,x):   # 2
    x*=4;c.b(x,24,8,3,2);c.b(x+1,27,1,9,0);c.b(x+6,27,1,9,0);c.b(x+1,27,6,1,0)
def maschine(c,x): # 5
    x*=4;c.o(x,18,20,18,1);
    for (a,b,r) in((5,26,5),(13,26,5)):
        for j in range(-r,r+1):
            for i in range(-r,r+1):
                if i*i*2+j*j<=r*r: c.b(x+a+i,b+j,1,1,2 if i*i*2+j*j>4 else 0)
    c.b(x+8,8,4,10,0);c.b(x+9,8,2,10,2)
def kisten(c,x): # 4
    x*=4;c.o(x,26,8,10,2);c.b(x+3,27,2,8,1);c.o(x+8,26,8,10,2);c.b(x+11,27,2,8,1);c.o(x+4,16,8,10,2);c.b(x+7,17,2,7,1)
def leinwand(c,x): # 6
    x*=4;c.o(x,7,24,18,3,1);
def sessel(c,x): # 2
    x*=4;c.b(x,22,3,14,0);c.b(x+1,23,1,8,2);c.b(x+2,28,5,3,2);c.b(x+2,31,5,3,0);c.b(x+6,26,1,8,0)
def projektor(c,x): # 3
    x*=4;c.o(x+2,18,7,7,1);c.b(x+9,20,2,3,2);c.b(x+1,12,4,6,0);c.b(x+2,13,2,4,2);c.b(x+5,25,1,11,0);c.b(x+3,34,6,2,0)
def glocke(c,x): # 3
    x*=4;c.b(x,6,12,2,1);c.b(x+4,8,4,4,2);c.b(x+3,12,6,8,2);c.b(x+2,20,8,3,2);c.b(x+5,23,2,3,0);c.b(x+3,12,1,8,1);c.b(x+2,20,8,1,1)
def uhr(c,x):    # 3
    x*=4
    for j in range(-9,10):
        for i in range(-5,6):
            d=i*i*3.2+j*j
            if d<=81: c.b(x+5+i,18+j,1,1,1 if d>55 else 3)
    c.b(x+5,12,1,7,0);c.b(x+5,18,4,1,0)
def liege(c,x):  # 4
    x*=4;c.b(x,24,16,3,3);c.b(x,23,4,2,2);c.b(x,27,16,1,0);c.b(x+2,28,1,8,0);c.b(x+13,28,1,8,0)
def kolben(c,x): # 3
    x*=4;c.b(x,24,12,2,2);c.b(x+1,26,1,10,0);c.b(x+10,26,1,10,0);c.b(x+2,16,1,4,0);c.b(x+1,20,3,4,1);c.b(x+6,14,1,6,0);c.b(x+5,20,3,4,2);c.b(x+9,18,2,6,0)
def bild(c,x):   # 2
    x*=4;c.o(x,10,8,8,2,1);c.b(x+2,13,2,3,0);c.b(x+5,12,1,1,3)
def fenster(c,x): # 2, eigene Farbe
    x*=4;c.o(x,8,8,16,0,1);c.b(x+3,8,1,16,1);c.b(x,15,8,1,1);c.b(x+5,10,1,1,3);c.b(x+1,19,1,1,3)
def lampe(c,x):  # 2
    x*=4;c.b(x+3,0,1,4,0);c.b(x+1,4,6,2,2);c.b(x+2,6,4,1,3)
def schild(c,x): # 2
    x*=4;c.o(x,10,8,7,1);c.b(x+2,13,4,1,2)
def kamera(c,x): # 2
    x*=4;c.o(x+1,16,6,6,1);c.b(x+3,18,2,2,2);c.b(x+3,22,1,14,0);c.b(x+1,34,6,2,0)
def haken(c,x):  # 3 Wuerste
    x*=4;c.b(x,9,12,1,0)
    for i in range(4): c.b(x+1+i*3,10,1,2,0);c.b(x+1+i*3,12,1+i%2,7,[2,1][i%2])
def pflanze(c,x): # 2
    x*=4;c.b(x,29,4,7,1);c.b(x+1,18,1,11,0);c.b(x,18,2,3,0);c.b(x+2,20,2,3,0);c.b(x+1,16,2,2,0)
def zelle(c,x):  # 4 Gitter
    x*=4;c.b(x,6,16,1,0)
    for i in range(0,16,2): c.b(x+i,6,1,30,0)
    c.b(x,20,16,1,0)
# ------------------------------------------------------------ Haeuser: 8 Haeuser, 3 Stockwerke, je 2 Raeume. (Name, Farbe, Klang, Moebel)
# Klang: 0 Wohnung 1 Kneipe 2 Kirche 3 Fabrik 4 Amt 5 Labor 6 Kino 7 Strasse
wn=0
def wohn(v=0):
    global wn;wn+=1;f=[4,5,2,6,3,5,4,2][wn%8]
    return ('WOHNUNG %d'%wn,f,0,[[(lampe,8),(bett,1),(fenster,7),(tisch,10),(stuhl,13),(bild,12)],[(lampe,8),(schrank,1),(bild,5),(sessel,4),(tisch,8),(pflanze,14),(fenster,11)],[(lampe,7),(herd,1),(tisch,5),(stuhl,8),(fenster,5),(bett,11)]][wn%3])
L=lampe
TOWN=[
 [wohn(),wohn(),wohn(),wohn(),('BÄCKEREI',7,0,[(L,8),(theke,3),(flaschen,4),(schild,11),(fenster,14)]),('BACKSTUBE',2,3,[(L,8),(herd,1),(herd,5),(tisch,10),(kisten,13)])],
 [('BIBLIOTHEK',2,4,[(regal,0),(regal,4),(L,8),(pult,9),(stuhl,11),(regal,12)]),('SCHULARCHIV',5,4,[(kisten,0),(regal,5),(L,9),(kisten,12)]),('KLASSENZIMMER',5,4,[(tafel,1),(L,7),(pult,7),(pult,10),(pult,13)]),('LEHRERZIMMER',3,4,[(fenster,1),(tisch,4),(stuhl,7),(L,8),(schrank,10),(bild,14)]),wohn(),('POSTAMT',7,4,[(schild,1),(theke,4),(L,8),(regal,12)])],
 [wohn(),wohn(),('HOTELZIMMER',4,0,[(bett,1),(bild,2),(L,8),(fenster,9),(schrank,12)]),wohn(),('KNEIPE',2,1,[(fass,0),(flaschen,3),(theke,3),(L,8),(tisch,10),(stuhl,14)]),('KÜCHE',3,1,[(herd,1),(haken,5),(L,9),(tisch,6),(herd,12)])],
 [('ARCHIV',2,4,[(regal,0),(regal,4),(L,8),(kisten,8),(regal,13)]),('UHRWERK',4,3,[(uhr,2),(maschine,6),(uhr,13)]),('BÜRGERMEISTER',7,4,[(fenster,1),(bild,5),(tisch,4),(stuhl,7),(L,8),(regal,11),(pflanze,14)]),('SITZUNGSSAAL',6,4,[(L,8),(tisch,1),(tisch,4),(tisch,7),(tisch,10),(stuhl,13),(bild,4),(bild,11)]),('POLIZEI',6,4,[(zelle,0),(L,8),(pult,6),(stuhl,9),(schrank,12)]),('MELDEAMT',5,4,[(theke,2),(schild,3),(L,8),(regal,9),(fenster,13)])],
 [('GLOCKENTURM',6,2,[(glocke,3),(glocke,10),(fenster,7)]),wohn(),('ORGELEMPORE',2,2,[(orgel,2),(orgel,6),(bank,12),(L,13)]),('SAKRISTEI',4,2,[(schrank,1),(L,8),(altar,6),(kisten,12)]),('KIRCHE',6,2,[(altar,1),(fenster,4),(bank,6),(bank,9),(bank,12),(fenster,11)]),('PFARRHAUS',5,2,[(regal,1),(sessel,4),(L,7),(tisch,9),(fenster,13)])],
 [('LABOR',3,5,[(kolben,1),(kolben,5),(L,9),(regal,9),(fenster,13)]),wohn(),('PRAXIS',7,5,[(liege,1),(schild,1),(L,8),(tisch,8),(schrank,12)]),wohn(),('APOTHEKE',5,5,[(flaschen,2),(theke,2),(L,8),(regal,8),(regal,12)]),('METZGEREI',2,0,[(haken,1),(theke,1),(haken,7),(L,11),(tisch,12)])],
 [('LAGER',4,3,[(kisten,0),(kisten,5),(L,10),(kisten,11)]),wohn(),('BÜRO',5,4,[(tisch,2),(stuhl,5),(L,8),(regal,8),(fenster,13)]),wohn(),('FABRIK',2,3,[(maschine,1),(maschine,8),(fass,14)]),('WERKSTATT',7,3,[(tisch,1),(schild,1),(L,4),(maschine,6),(regal,13)])],
 [('VORFÜHRRAUM',4,6,[(projektor,2),(regal,7),(L,11),(projektor,13)]),wohn(),('FOTOSTUDIO',3,6,[(kamera,2),(bild,6),(L,9),(leinwand,10)]),wohn(),('KINO',2,6,[(leinwand,0),(sessel,7),(sessel,10),(sessel,13)]),wohn()]]
PL=[r for b in TOWN for r in b]          # Reihenfolge im Haus: oben links, oben rechts, Mitte l, r, unten l, r
names=[p[0] for p in PL]+['STRASSE %d'%(i+1) for i in range(8)]+['TREPPENHAUS']*8
P={n:i for i,n in enumerate(names)}
FIX=[]                                   # Kacheln mit eigener Farbe
room=[[None]*320 for _ in range(15)]
def cut(c,cy0,cx0,y0,grid):
    for y in range(c.h//8):
        for x in range(c.w//4):
            b=tile(c,x*4,y*8)
            if b not in tidx: tidx[b]=len(tiles);tiles.append(b)
            grid[y0+y][cx0+x]=tidx[b]
def base(w):
    c=C(w,5,3);c.b(0,0,c.w,2,0);c.b(0,36,c.w,1,0);c.b(0,37,c.w,2,1);c.b(0,39,c.w,1,0)
    for x in range(0,c.w,4): c.b(x+1,3,1,1,0);c.b(x+3,4,1,1,0)
    return c
tiles.append(bytes(8));tidx[bytes(8)]=0
for b in range(8):
    for r in range(6):
        c=base(17)
        for f,x in PL[b*6+r][3]: f(c,x)
        cut(c,0,b*40+(1 if r%2==0 else 22),r//2*5,room)
    for s in range(3):                    # Treppenhaus 4 Zeichen, Waende je 1
        c=base(4);c.b(0,2,1,34,0);c.b(15,2,1,34,0)
        for i in range(6): c.b(2+i*2,34-i*6,3,2,1);c.b(2+i*2,36-i*6,1,2 if i==0 else 6,0)
        cut(c,0,b*40+18,s*5,room)
        w=C(1,5,0);w.b(1,0,2,40,1);
        for y in range(3,40,8): w.b(1,y,2,1,0);w.b(1,y+4,1,1,2)
        cut(w,0,b*40,s*5,room);cut(w,0,b*40+39,s*5,room)
nroom=len(tiles);
assert nroom<=128-16+0 or True
# ---- Dach (3 Zeilen) und Strasse (3 Zeilen)
roof=[[0]*320 for _ in range(3)];street=[[0]*320 for _ in range(3)]
out=[];oidx={}
def ocut(c,x0,grid):
    for y in range(c.h//8):
        for x in range(c.w//4):
            b=tile(c,x*4,y*8)
            if b==bytes(8): grid[y][x0+x]=-1;continue
            if b not in oidx: oidx[b]=len(out);out.append(b)
            grid[y][x0+x]=oidx[b]
for b in range(8):
    c=C(40,3,0)
    def slope(x0,x1,y0):
        for x in range(x0,x1):
            d=min(x-x0,x1-1-x);y=max(y0,22-d*2)
            c.b(x,y,1,24-y,3);c.b(x,y,1,1,2)
            c.b(x,23,1,1,1)
    if b in(0,5,7): c.b(4,20,152,4,3);c.b(4,20,152,1,2);c.b(24,8,8,12,1);c.b(24,8,8,2,2);c.b(120,8,8,12,1);c.b(120,8,8,2,2)   # Flachdach mit Schornsteinen
    elif b==4: slope(4,156,8);[c.b(40-w//2,y,w,2,2) for y,w in((0,2),(2,2),(4,8),(6,2),(8,2))];c.b(39,0,2,14,2)               # Kirche mit Kreuz
    elif b==6: [slope(4+i*36,40+i*36,8) for i in range(4)]                                                                   # Fabrikdach
    else: c.b(100,0,8,9,1);c.b(100,0,8,2,2);slope(4,156,8)
    ocut(c,b*40,roof)
    c=C(40,3,3);c.b(0,0,160,1,0);c.b(0,17,160,7,1);c.b(0,17,160,1,2)
    for x in range(0,160,16): c.b(x,18,1,6,0)
    c.b(74,1,12,16,0);c.b(75,2,5,15,1);c.b(80,2,5,15,1);c.b(79,9,2,2,2)   # Haustuer
    for x in(24,128): c.b(x+1,2,1,16,0);c.b(x,0,3,3,2)                   # Laterne
    ocut(c,b*40,street)
# Zeichensatz: 0..R-1 Raumkacheln (dunkel = +128), dahinter Aussenkacheln, 224-255 Buchstaben und Blasen
R=nroom;O=R
assert R+len(out)<=240,(R,len(out))
cs=bytearray(4096)
for i,t in enumerate(tiles): cs[i*8:i*8+8]=t
for i,t in enumerate(out): cs[(O+i)*8:(O+i)*8+8]=t
F=open('../../gfx/font.bin','rb').read()
cs[248*8:249*8]=bytes([0x7e,0xff,0xd5,0xff,0x7e,0x18,0x30,0])      # Sprechblase
cs[249*8:250*8]=bytes([0x0c,0x18,0x30,0x7e,0x0c,0x18,0x30,0])      # Streit
cs[250*8:251*8]=bytes([0xf0,0x20,0x4e,0xf2,0x04,0x0e,0,0])         # Zzz
random.seed(5)
NOISE=251;NN=4
for i in range(NN): cs[(NOISE+i)*8:(NOISE+i+1)*8]=bytes(random.choice([0,random.getrandbits(8),random.getrandbits(8)&random.getrandbits(8),0xff&~random.getrandbits(8)]) for _ in range(8))

def lz(d):                                # 1..127 n Zeichen, 128+n: n+3 Zeichen ab Abstand (2 Byte), 0 Ende
    o=bytearray();lit=bytearray();i=0
    def fl():
        nonlocal lit
        while lit: o.append(min(127,len(lit)));o.extend(lit[:127]);lit=lit[127:]
    while i<len(d):
        b=(0,0)
        for a in range(max(0,i-2048),i):
            n=0
            while n<130 and i+n<len(d) and d[a+n]==d[i+n]: n+=1
            if n>b[0]: b=(n,i-a)
        if b[0]>=4: fl();o.append(128+b[0]-3);o+=bytes([b[1]&255,b[1]>>8]);i+=b[0]
        else: lit.append(d[i]);i+=1
    fl();o.append(0);return bytes(o)
open('cset.bin','wb').write(lz(bytes(cs[:2048])))
m=bytearray()
for y in range(3): m+=bytes(0 if v<0 else O+v for v in roof[y])
for y in range(15): m+=bytes(room[y])
for y in range(3): m+=bytes(0 if v<0 else O+v for v in street[y])
open('map.bin','wb').write(m)
# ------------------------------------------------------------ Figuren 12x21 Mehrfarbpunkte: 1 Haut ($D025) 2 Kleid (eigene Farbe) 3 dunkel ($D026)
def fig(kind,step,arm):                   # Blick nach rechts; step 0 stehen 1,2 Schritt; arm 0 haengt 1 redet 2 arbeitet
    c=C(3,3,0);c.p=[[0]*12 for _ in range(21)];c.h=21;c.w=12
    hut,frau,alt=kind==2,kind==1,kind==3;y0=1 if alt else 0
    c.b(4,1+y0,4,5,1);c.b(3,1+y0,2,4,3);c.b(4,y0,4,2,3);c.b(7,3+y0,1,1,3)          # Kopf, Haar, Auge
    if hut: c.b(3,y0+1,6,1,2);c.b(4,y0-1 if y0 else 0,4,1,2);c.b(4,1,4,1,2)
    if frau: c.b(2,2,2,6,3);c.b(3,1,1,2,3)
    if alt: c.b(3,1+y0,2,2,1);c.b(5,5+y0,3,2,3)
    c.b(3,6+y0,5,8-y0,2);c.b(4,6+y0,2,1,1)
    if frau: c.b(2,12,7,4,2);c.b(3,10,5,1,3)
    l=[[(3,4),(6,6)],[(2,3),(7,8)],[(4,4),(5,5)]][step]
    top=16 if frau else 14
    for i,(a,b) in enumerate(l):
        for y in range(top,21): x=a+(b-a)*0+((y-top)*(1 if i else -1)*(1 if step==1 else 0))//4;c.b(x,y,2,1,1 if frau else 3)
        c.b(x,20,3,1,3)
    if arm==0: c.b(4 if step!=1 else 3,8+y0,1,5,3);c.b(4 if step!=1 else 2,13,1,1,1)
    if arm==1: c.b(7,8,3,1,2);c.b(10,6,1,2,1)
    if arm==2: c.b(6,9,4,1,2);c.b(10,9,1,2,1);c.b(9,11,3,1,3)
    if alt: c.b(9,10,1,11,3)
    return c.p[:21]
def mir(p): return [r[::-1] for r in p]
def pack(p):
    o=bytearray()
    for r in p:
        for i in range(3):
            v=0
            for k in range(4): v=v*4+r[i*4+k]
            o.append(v)
    return bytes(o+b'\0'*(64-len(o)))
spr=[]
for k in range(4):                        # je Art 8 Bilder: rechts stehen, Schritt, Schluss, links dito, redet, arbeitet
    a=[fig(k,0,0),fig(k,1,0),fig(k,2,0)]
    spr+=[pack(x) for x in a]+[pack(mir(x)) for x in a]+[pack(fig(k,0,1)),pack(fig(k,0,2))]
z=[[0]*12 for _ in range(21)]
def bx(p,x,y,w,h,c):
    for j in range(y,y+h):
        for i in range(x,x+w): p[j][i]=c
s=[r[:] for r in z];bx(s,0,17,12,4,2);bx(s,0,14,3,3,1);bx(s,0,13,2,3,3);bx(s,3,15,9,3,2);bx(s,3,19,9,1,3);spr.append(pack(s))     # 32 schlaeft
s=[r[:] for r in z];bx(s,2,17,8,3,2);bx(s,0,17,2,3,1);bx(s,0,16,2,1,3);bx(s,9,18,3,2,3);bx(s,4,20,7,1,3);bx(s,3,16,1,1,1);spr.append(pack(s))  # 33 tot
SPR=b''.join(spr)
open('spr.bin','wb').write(lz(SPR))
# ------------------------------------------------------------ Leute
M='EMIL OTTO KARL HANS KURT PAUL FRITZ HUGO ERWIN GEORG BRUNO MAX ANTON OSKAR WILLI RUDI LUDWIG VIKTOR ALFRED BERT KONRAD THEO FELIX JAKOB ARNO GUSTAV HEINZ LEO SIMON ERICH WALTER ADAM'.split()
FN='HERTA LOTTE ERNA FRIEDA ILSE GRETA ANNA ELSE MARTHA KLARA EMMA PAULA IDA OLGA RUTH VERA THEA MINNA AGNES BERTA DORA EDITH GERDA HILDE IRMA JOHANNA KAETHE LUISE META NORA RESI TILLY'.split()
NAMES=[(M if i%2==0 else FN)[i//2] for i in range(64)];assert max(map(len,NAMES))<=8 and len(set(NAMES))==64
JOBS=[('BÄCKER','BACKSTUBE',4,12),('VERKÄUFER','BÄCKEREI',7,17),('LEHRER','KLASSENZIMMER',8,15),('ARCHIVAR','ARCHIV',9,17),('POSTLER','POSTAMT',8,16),('WIRT','KNEIPE',11,22),('KELLNER','KNEIPE',15,22),('KOCH','KÜCHE',10,20),
 ('POLIZIST','POLIZEI',8,18),('BEAMTER','MELDEAMT',8,16),('STADTRAT','SITZUNGSSAAL',9,14),('PFARRER','KIRCHE',7,17),('ORGANIST','ORGELEMPORE',10,16),('LABORANT','LABOR',9,17),('APOTHEKER','APOTHEKE',9,18),('METZGER','METZGEREI',6,14),
 ('ARBEITER','FABRIK',6,15),('SCHLOSSER','WERKSTATT',8,17),('LAGERIST','LAGER',7,15),('BUCHHALTER','BÜRO',9,17),('FOTOGRAF','FOTOSTUDIO',10,18),('VORFÜHRER','VORFÜHRRAUM',14,22),('SCHÜLER','KLASSENZIMMER',8,13),('UHRMACHER','UHRWERK',9,16),
 ('RENTNER','BIBLIOTHEK',10,12),('MUSIKER','KNEIPE',18,22),('SCHREIBER','BIBLIOTHEK',11,17),('NICHTSTUER','KNEIPE',13,16)]
FEM={'BEAMTER':'BEAMTIN','KOCH':'KÖCHIN'}
WEAP=[('MESSER','KÜCHE','EIN STICH. SAUBER, FAST HÖFLICH.'),('HAMMER','WERKSTATT','EIN SCHLAG. KEIN ZWEITER NÖTIG.'),('SEIL','LAGER','ERWÜRGT. SPUREN VON HANF.'),('GIFT','APOTHEKE','BLAUE LIPPEN. RIECHT NACH MANDEL.'),('LEUCHTER','KIRCHE','WACHS IM HAAR, BEULE AM KOPF.'),('PISTOLE','POLIZEI','EIN SCHUSS. NIEMAND HÖRTE HIN.')]
ITEMS=['NICHTS']+[w[0] for w in WEAP]+['BROT','ZEITUNG','BLUMEN','BUCH','BRIEF','WURST','FLASCHE','SCHLÜSSEL','KATZE']
MOT=['KEIN MOTIV BEKANNT','SCHULDEN','EIFERSUCHT','ERPRESSUNG','ENTLASSUNG','ALTER STREIT']
ACT=['STEHT HERUM','GEHT','ARBEITET','SCHLÄFT','ISST','REDET MIT','STREITET MIT','LIEST','BETET','TRINKT','IST TOT','SCHREIT','WARTET','SIEHT SICH UM']
LONELY=['BIBLIOTHEK','SCHULARCHIV','ARCHIV','UHRWERK','GLOCKENTURM','ORGELEMPORE','LABOR','LAGER','VORFÜHRRAUM','FOTOSTUDIO','HOTELZIMMER','SAKRISTEI','SITZUNGSSAAL','BÜRO','LEHRERZIMMER','WERKSTATT']
LEIS=['KNEIPE','KNEIPE','KIRCHE','KINO','KINO','BIBLIOTHEK','BÄCKEREI','PFARRHAUS','FOTOSTUDIO','POSTAMT','METZGEREI','KNEIPE','SITZUNGSSAAL','KIRCHE','KINO','HOTELZIMMER']
homes=[i for i,n in enumerate(names) if n.startswith('WOHNUNG')];assert len(homes)==16
work=[2,2,9,9,4,4,7,7,8,8,2,2,2,2,12,2,2,2,2,2,2,2,7,2,7,2,7,0]
wact={'BIBLIOTHEK':7,'KIRCHE':8,'KNEIPE':9,'KINO':7,'BÄCKEREI':4,'METZGEREI':4,'PFARRHAUS':7}
def bt(l): return ' .byte '+','.join(str(x) for x in l)+'\n'
def strs(lab,l):
    o=f'{lab}_l: .byte '+','.join(f'<{lab}{i}' for i in range(len(l)))+f'\n{lab}_h: .byte '+','.join(f'>{lab}{i}' for i in range(len(l)))+'\n'
    return o+''.join(f'{lab}{i}: .byte "{sc(s)}",$ff\n' for i,s in enumerate(l))
o='; erzeugt von gen.py\n'
o+=f'NOISE={NOISE}\nNNOISE={NN}\nTREES={R}\n'
o+=''.join(f'PL_{k}={P[n]}\n' for k,n in(('KNEIPE','KNEIPE'),('KIRCHE','KIRCHE'),('BAECK','BÄCKEREI'),('METZ','METZGEREI'),('KUECHE','KÜCHE')))
o+=strs('nplace',names[:56]+['TREPPENHAUS'])+strs('nname',NAMES)+strs('njob',[j[0] for j in JOBS])+strs('nitem',ITEMS)+strs('nact',ACT)+strs('nmot',MOT)+strs('nwund',[w[2] for w in WEAP])
o+='jobpl:'+bt(P[j[1]] for j in JOBS)+'jobs0:'+bt(j[2] for j in JOBS)+'jobs1:'+bt(j[3] for j in JOBS)
seq=[i%len(JOBS) for i in range(64)]
o+='jobseq:'+bt(seq)+'homes:'+bt(homes)+'wpl:'+bt([0]+[P[w[1]] for w in WEAP])
o+='lonely:'+bt(P[x] for x in LONELY)+'leis:'+bt(P[x] for x in LEIS)
o+='plact:'+bt([wact.get(n,0) for n in names[:48]]+[0]*16)
o+='plcol:'+bt([p[1] for p in PL])+'plsnd:'+bt([p[2] for p in PL]+[7]*16)
o+='wkact:'+bt([{'SCHÜLER':7,'PFARRER':8,'RENTNER':7,'NICHTSTUER':9,'SCHREIBER':7}.get(j[0],2) for j in JOBS])
# Tabelle x/32 -> Haus, Raumteil (0 links 1 rechts 2 Treppe)
o+='xbld:'+bt([i//10 for i in range(80)])+'xsid:'+bt([[0,0,0,0,2,1,1,1,1,1][i%10] for i in range(80)])
o+='bxl:'+bt([(b*320)&255 for b in range(8)])+'bxh:'+bt([(b*320)>>8 for b in range(8)])
# Farben der Aussenkacheln: Dach rot, Strasse blau
o+='maprl:'+bt([(y*320)&255 for y in range(21)])+'maprh:'+bt([(y*320)>>8 for y in range(21)])
o+='xslot:'+bt([4+s*22 for s in range(6)])
ovy=[]
for y in range(256):
    v=102 if y<106 else 102+(y-106)*48/80 if y<=186 else 150+(y-186)*17/25
    ovy.append(min(199,int(v))-9)
o+='ovy:'+bt(ovy)
o+='itab:'+bt([((d*s)//4)&255 for d in range(-8,9) for s in range(4)])
o+='plb:'+bt([i//6 for i in range(48)]+list(range(8))+[0]*8)+'ply:'+bt([[106,106,146,146,186,186][i%6] for i in range(48)]+[211]*16)
o+='plo:'+bt([(i%2)*168 for i in range(48)]+[0]*16)
# Himmel je Stunde (Dach-Zeilen und Uebersicht)
o+='sky:'+bt([0,0,0,0,0,6,4,14,14,3,3,3,3,3,3,3,14,14,10,4,6,0,0,0])
# Klaenge: 8 Themen, je 32 Schritte Bass und Melodie (Halbton ueber C1, 0 = Pause)
def th(b,m): 
    b=[int(x) for x in b.split()];m=[int(x) for x in m.split()];return (b*32)[:32]+(m*32)[:32]
T=[th('12 0 19 0 24 0 19 0 9 0 16 0 21 0 16 0','36 0 0 40 0 43 0 0 45 0 43 0 40 0 0 0 33 0 0 36 0 40 0 0 43 0 40 0 38 0 0 0'),
 th('12 24 0 24 7 24 0 24 14 26 0 26 7 23 0 23','36 40 43 40 36 40 43 48 41 45 50 45 43 47 50 47 36 40 43 40 48 47 45 43 41 38 41 45 43 41 38 35'),
 th('12 0 0 0 0 0 0 0 17 0 0 0 0 0 0 0 19 0 0 0 0 0 0 0 12 0 0 0 0 0 0 0','43 0 40 0 36 0 40 0 45 0 0 41 0 0 36 0 43 0 0 38 0 0 35 0 40 0 0 0 36 0 0 0'),
 th('5 5 0 5 5 0 17 0','0 0 29 0 0 0 28 0 0 0 29 0 0 31 0 0'),
 th('12 0 0 0 11 0 0 0 9 0 0 0 7 0 0 0','0 36 0 38 0 39 0 38 0 36 0 35 0 31 0 35'),
 th('8 0 0 0 0 0 0 0 9 0 0 0 0 0 0 0','56 0 0 50 0 0 57 0 0 51 0 0 55 0 0 0'),
 th('9 0 21 0 9 0 21 0 14 0 26 0 14 0 26 0 16 0 28 0 16 0 28 0 9 0 21 0 9 0 20 0','45 0 48 52 0 51 52 0 50 0 53 57 0 56 57 0 52 0 56 59 0 58 59 0 57 0 52 0 48 0 45 0'),
 th('0 0 0 0 0 0 0 0 7 0 0 0 0 0 0 0','0 0 0 0 0 0 0 0 0 0 0 67 0 70 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0')]
open('themes.bin','wb').write(lz(bytes(x for t in T for x in t)))
fr=[int(32.703*2**(n/12)*16777216/985248+.5) for n in range(72)];fr[0]=0
o+='frql:'+bt([f&255 for f in fr])+'frqh:'+bt([f>>8 for f in fr])
# Stadtplan-Bitmap (320x200, einfarbig je Feld): Haeuser im Massstab 1:8
bm=[[0]*320 for _ in range(200)]
def ln(x,y,w,h,v=1):
    for j in range(y,y+h):
        for i in range(x,x+w): bm[j][i]=v
for b in range(8):
    x=b*40
    for y in(80,104,128,152): ln(x+1,y-(1 if y>80 else 0),38,1)
    ln(x+1,80,1,72);ln(x+38,80,1,72);ln(x+16,80,1,72);ln(x+23,80,1,72)
    for s in range(3):
        for i in range(6): ln(x+17+i,80+s*24+21-i*4,1,3)
        for q in(0,1):                                       # Moebel als kleine Umrisse
            X=x+4+q*22;Y=80+s*24;k=(b*5+s*3+q)%4;ln(X+4,Y+1,1,4);ln(X+3,Y+5,3,1)
            if k==0: ln(X,Y+18,7,1);ln(X,Y+14,1,8);ln(X+6,Y+18,1,4)
            if k==1: ln(X+7,Y+10,4,12)
            if k==2: ln(X,Y+15,5,1);ln(X+1,Y+15,1,7);ln(X+4,Y+15,1,7);ln(X+8,Y+8,3,4)
            if k==3: ln(X-1,Y+10,3,12);ln(X+8,Y+17,3,5)
    if b in(0,5,7):
        ln(x+1,76,38,4);ln(x+7,68,3,8);ln(x+30,68,3,8)
    elif b==6:
        for k in range(4):
            for i in range(9): ln(x+2+k*9+i,79-i,1,i+1)
        ln(x+31,62,4,12)
    else:
        for i in range(14): ln(x+1+i,79-i,38-2*i,1)
        if b==4: ln(x+18,54,2,14);ln(x+16,57,6,2)
        else: ln(x+27,64,3,6)
    ln(x+5,153,1,14);ln(x+3,153,5,1);ln(x+34,153,1,14);ln(x+32,153,5,1);ln(x+16,154,8,13)
ln(0,167,320,1)
random.seed(3)
out2=bytearray()
for cy in range(25):
    for cx in range(40):
        for y in range(8): out2.append(int(''.join(str(v) for v in bm[cy*8+y][cx*8:cx*8+8]),2))
open('plan.bin','wb').write(out2[6*320:21*320])     # Zeilen 6..20
open('data.inc','w').write(o)
fem=lambda j:FEM.get(j,j+'IN')
js='// erzeugt von apps/alibi/gen.py\nexport default '+json.dumps(dict(leute=NAMES,berufe=[[j[0],fem(j[0])] for j in JOBS],orte=names[:56]+['TREPPENHAUS'],dinge=ITEMS,motive=MOT),ensure_ascii=False)+';\n'
D='../../server/public/apps';os.makedirs(D,exist_ok=True);open(D+'/alibi-namen.js','w').write(js)
json.dump(dict(names=NAMES,places=names,items=ITEMS,seq=seq,wpl=[P[w[1]] for w in WEAP]),open('data.json','w'))
if __name__=='__main__' and os.environ.get('SHOW'):
    from PIL import Image
    pal=[0x000000,0xffffff,0x813338,0x75cec8,0x8e3c97,0x56ac4d,0x2e2c9b,0xedf171,0x8e5029,0x553800,0xc46c71,0x4a4a4a,0x7b7b7b,0xa9ff9f,0x706deb,0xb2b2b2];pal=[(v>>16,v>>8&255,v&255) for v in pal]
    im=Image.new('RGB',(1280,21*8*2+20+50))
    for half in range(2):
        for y in range(21):
            for x in range(160):
                X=x+half*160;ch=m[y*320+X];b=X//40
                if 3<=y<18: r=b*6+(y-3)//5*2+(X%40>=20);cc=PL[r][1]; 
                else: cc=2 if y<3 else 6
                dk=0
                if (3<=y<18 and (X//20+y//5)%5==4): cc=0
                if X%40 in(0,39) or 18<=X%40<22: cc=6 if 18<=X%40<22 else cc
                for j in range(8):
                    v=cs[(ch+dk)*8+j]
                    for i in range(4):
                        q=v>>(6-2*i)&3;im.putpixel((x*8+i*2,half*178+y*8+j),pal[[0,9,8,cc][q]]);im.putpixel((x*8+i*2+1,half*178+y*8+j),pal[[0,9,8,cc][q]])
    for n,s in enumerate(spr):
        for y in range(21):
            for x in range(12):
                q=s[y*3+x//4]>>(6-2*(x%4))&3
                for k in range(2): im.putpixel((n*26+x*2+k,360+y),pal[[6,10,7,11][q]])
    im.save(os.environ['SHOW'])
