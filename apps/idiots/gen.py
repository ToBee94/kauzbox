#!/usr/bin/env python3
"""Gesichter, Eisschollen, Hallen, Tabellen fuer SIXTEEN IDIOTS -> data.inc, over.bin, *.bin.   gen.py -p ordner: Vorschau"""
import math,random,sys
PAL=[(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)]
# Farben je Platz: (dunkel, mittel); Stufe 0 schwarz, Stufe 3 Farbe des Bodens (hell). Dieselbe Liste steht in server/public/apps/idiots.js
RAMP=[(8,7),(5,13),(2,10),(6,14),(14,3),(9,5),(9,8),(4,10),(12,15),(2,8),(11,15),(11,12),(6,3),(9,10),(11,14),(8,15)]
# ------------------------------------------------------------ Gesichter 20 x 40 (doppelt breite Punkte)
class F:
    def __init__(s,skin=2): s.p=[[skin]*40 for _ in range(40)]
    def el(s,cx,cy,rx,ry,v,cond=None):
        for y in range(40):
            for x in range(40):
                if ((x-cx+.5)/rx)**2+((y-cy+.5)/ry)**2<=1 and (cond is None or cond(x,y)): s.p[y][x]=v
    def box(s,x,y,w,h,v):
        for j in range(y,y+h):
            for i in range(x,x+w):
                if 0<=i<40 and 0<=j<40: s.p[j][i]=v
    def shade(s):
        for y in range(40):
            for x in range(40):
                if s.p[y][x]==2:
                    d=((x-15)/19)**2+((y-15)/19)**2
                    if d>1.18 or (d>1.0 and (x//2+y)%2==0): s.p[y][x]=1
                    if d<.10 and (x//2+y)%2==0 and y<14: s.p[y][x]=3
    def eyes(s,y=17,r=6,dx=0,dy=0,pr=2.4,l=None,sp=8):
        for k in(-1,1):
            cx=20+k*sp; s.el(cx,y,r+1.2,r+1.2,0); s.el(cx,y,r,r,3); s.el(cx+dx,y+dy,pr,pr+.4,0)
    def mouth(s,kind,y=30):
        if kind=='grin': s.el(20,y-2,11,7,0,lambda x,j:j>=y-2); s.el(20,y-2,9,4,3,lambda x,j:j>=y-1)
        elif kind=='o': s.el(20,y,5,5,0); s.el(20,y+1,2.6,2.6,1)
        elif kind=='flat': s.box(12,y,16,2,0)
        elif kind=='sad': s.el(20,y+5,9,7,0,lambda x,j:j<y+4); s.el(20,y+7,7,6,2)
        elif kind=='teeth': s.box(11,y-3,18,7,0); [s.box(x,y-2,2,5,3) for x in(12,16,20,24)]; s.box(27,y-2,1,5,3)
        elif kind=='tongue': s.box(11,y-1,18,2,0); s.box(18,y+1,8,6,1); s.box(18,y+7,8,1,0)
        elif kind=='smirk': [s.box(12+2*i,y-(i//2),2,2,0) for i in range(9)]
    def out(s):
        r=[]
        for y in range(40):
            l=[]
            for x in range(0,40,2):
                a,b=s.p[y][x],s.p[y][x+1]; l.append(a if a==b else (min(a,b) if 0 in(a,b) else max(a,b)))
            r.append(l)
        return r
def faces():
    L=[]
    def f(skin=2): L.append(F(skin));return L[-1]
    a=f();a.shade();a.eyes();a.mouth('grin')                                                          # 0 der Froehliche
    a=f();a.shade();a.box(0,0,40,9,1);[a.box(x,8,2,3,1) for x in range(2,40,6)];a.eyes(18,6,2,1);a.mouth('teeth',31)   # 1 Pony
    a=f();a.shade();a.eyes(17,7,0,-3);a.el(20,24,4,3,1);a.mouth('o',32)                                  # 2 Schreck
    a=f();a.shade();a.box(0,13,40,2,0);[ (a.el(x,17,8,6,0),a.el(x,17,6.5,4.5,1),a.box(int(x)-4,14,4,2,3)) for x in(11,29)];a.mouth('smirk',31)  # 3 Sonnenbrille
    a=f();a.shade();a.eyes(16,6,-2,2);a.el(13,27,8,4,0);a.el(27,27,8,4,0);a.mouth('flat',33)            # 4 Schnauzer
    a=f();a.shade();a.box(0,0,40,10,3);a.box(0,10,40,2,0);a.box(14,2,12,3,1);a.eyes(19,5,0,1);a.mouth('grin',32)      # 5 Koch
    a=f();a.shade();a.eyes(17,6,2,0);a.el(12,17,9,8,0);a.box(0,9,40,2,0);a.mouth('teeth',31)               # 6 Pirat
    a=f();a.shade();[a.el(x,4,5,6,1) for x in(4,12,20,28,36)];a.eyes(18,7,0,2,3);a.el(20,25,3,2,1);a.mouth('grin',31)   # 7 Locken
    a=f();a.shade();a.eyes(16,8,-1,0,2);a.box(18,15,4,2,0);a.mouth('sad',29)                            # 8 Brille traurig
    a=f();a.shade();a.box(0,0,40,12,0);a.box(0,12,40,2,3);a.box(18,3,4,6,3);a.box(15,5,10,2,3);a.eyes(20,5,0,0);a.mouth('smirk',32)  # 9 Muetze
    a=f();a.shade();a.eyes(17,6,3,-1);a.mouth('tongue',29)                                              # 10 Zunge
    a=f(1);[a.box(x,0,2,40,2) for x in range(0,40,8)];a.box(6,11,28,12,0);a.box(9,14,7,6,3);a.box(24,14,7,6,3);a.box(12,16,2,3,0);a.box(27,16,2,3,0);a.mouth('teeth',31)  # 11 Roboter
    a=f();a.shade();a.box(16,0,8,12,1);a.box(18,0,2,12,3);a.eyes(18,6,0,2);a.mouth('flat',31);a.box(12,33,3,3,0);a.box(24,33,3,3,0)  # 12 Irokese
    a=f();a.shade();a.eyes(14,5,1,1);a.el(20,31,17,12,0,lambda x,y:y>24);a.el(20,29,6,3,3)                # 13 Bart
    a=f();a.shade();a.eyes(17,6,0,0);a.el(20,24,5,5,0);a.el(20,24,4,4,3);a.mouth('grin',33)              # 14 Clown
    a=f(1);a.el(20,27,12,13,2);[a.box(x,y,2,2,1) for y in(29,33,37) for x in range(10+(y//4%2)*3,30,6)];a.eyes(15,9,0,1,4,sp=9);a.el(20,24,4,5,0);a.el(20,23,2.6,3.6,3);a.box(2,0,8,6,2);a.box(30,0,8,6,2)   # 15 Kauz
    return [x.out() for x in L]
def oval(shift,inner=0):
    m=[[0]*24 for _ in range(40)]
    for y in range(40):
        for x in range(20):
            if ((x-9.5)*2/(20.2-inner*2))**2+((y-19.5)/(20.2-inner))**2<=1: m[y][x+shift]=1
    return m
def cols(p,n):  # spaltenweise Bytes: n Bytes breit, 40 Zeilen
    return bytes(sum((p[y][c*4+k]&3)<<(6-2*k) for k in range(4)) for c in range(n) for y in range(40))
# ------------------------------------------------------------ Bilder 160 x 200
class Pic:
    def __init__(s,fill=0,col=0x6e): s.p=[[fill]*160 for _ in range(200)];s.c=[[col]*40 for _ in range(25)]
    def bytes(s):
        b=bytearray()
        for j in range(25):
            for i in range(40):
                for k in range(8): b.append(sum(s.p[j*8+k][i*4+q]<<(6-2*q) for q in range(4)))
        return bytes(b)+bytes(s.c[j][i] for j in range(25) for i in range(40))
R=random.Random(4);WOB=[R.uniform(-1,1) for _ in range(9)]
def rad(a): return 1+.022*sum(WOB[k]*math.sin((k+2)*a+WOB[k+4]*6) for k in range(5))
STG=[(150,84),(134,76),(118,68),(102,60),(86,52),(70,43),(54,34),(38,25)]
CX,CY=160,104
def inside(x,y,rx,ry):
    dx,dy=(x-CX)/rx,(y-CY)/ry
    return math.hypot(dx,dy)<rad(math.atan2(dy,dx))
def floe(s):
    rx,ry=STG[s];p=Pic(1,0x6e);r=random.Random(9);XL=[];XR=[]
    for y in range(200):
        lo=hi=None
        for x in range(160):
            if inside(x*2+1,y,rx,ry):
                p.p[y][x]=3
                if lo is None: lo=x
                hi=x
        XL.append(255 if lo is None else lo);XR.append(0 if hi is None else hi)
    th=9
    for x in range(160):                                              # Eiskante nach unten, dunkler Saum
        for y in range(199,0,-1):
            if p.p[y][x]==3:
                for k in range(1,th+1):
                    if y+k<200: p.p[y+k][x]=2 if k<th-1 else 0
                break
    for j in range(25):
        for i in range(40):
            c=[p.p[j*8+k][i*4+q] for k in range(8) for q in range(4)]
            if 3 in c or 2 in c: p.c[j][i]=0x63
    for _ in range(260):                                              # Wellen
        x,y=r.randrange(2,152),r.randrange(9,199);n=r.randrange(2,6)
        if all(p.p[y][x+k]==1 for k in range(-1,n+1)) and p.c[y>>3][x>>2]==0x6e and p.c[y>>3][x+n>>2]==0x6e:
            for k in range(n): p.p[y][x+k]=2
            if y>9 : p.p[y-1][x+n//2]=2
    r=random.Random(7)
    for _ in range(46):                                               # Kratzer im Eis
        x,y=r.randrange(8,150),r.randrange(16,190);n=r.randrange(3,9);d=r.choice((-1,1))
        P=[(x+k,y+d*(k//2)) for k in range(n)]
        if all(0<=a<160 and 0<=b<200 and inside(a*2+1,b,rx*.93,ry*.93) and p.c[b>>3][a>>2]==0x63 for a,b in P):
            for a,b in P: p.p[b][a]=2
    if s<5:                                                          # Eisbaer-Loch und Fahne: Fussspuren
        for k in range(9):
            a=CX/2-28+k*7;b=CY+int(6*math.sin(k*1.1))+(3 if k%2 else -3)
            for q in(0,1): p.p[b][int(a)+q]=2;p.p[b+1][int(a)+q]=2
    for y in range(8): p.p[y]=[0]*160
    for i in range(40): p.c[0][i]=0xf7
    return p,XL[::4],XR[::4]
def yard():                                                          # Bombe: Innenhof aus Beton
    p=Pic(3,0xbc)
    for y in range(200):
        for x in range(160):
            if (y-8)%32==0 and y>16: p.p[y][x]=0 if x%2 else 3
            off=0 if ((y-8)//32)%2 else 10
            if (x+off)%20==0 and y>16: p.p[y][x]=0 if y%2 else 3
    def wall(x0,y0,w,h):
        for j in range(y0,y0+h):
            for i in range(x0,x0+w):
                p.c[j][i]=0x98
                for k in range(8):
                    for q in range(4):
                        X,Y=i*4+q,j*8+k
                        p.p[Y][X]=0 if Y%4==3 or (X+(Y//4%2)*4)%8==0 else (2 if Y%4==0 else 1)
    wall(0,1,40,2);wall(0,24,40,1);wall(0,3,1,21);wall(39,3,1,21)
    for x in(6,14,24,32):                                             # Fenster
        for i in(0,1):
            p.c[1][x+i]=0x97
            for k in range(8):
                for q in range(4): p.p[8+k][(x+i)*4+q]=2 if (q+i*4) not in(0,7) and k not in(0,7) and (q+i*4)!=3 else 0
    for y in range(24): 
        for x in range(4,156):
            if y in(0,1): p.p[24+y][x]=0
    for y in range(8): p.p[y]=[0]*160
    for i in range(40): p.c[0][i]=0xf7
    return p
def hall():                                                          # Stuehle: Tanzsaal
    p=Pic(3,0x89)
    for y in range(200):
        for x in range(160):
            v=3
            if y%16==0: v=0 if x%4 else 3
            if (x+(y//16%3)*13)%40==0: v=0 if y%2 else 3
            p.p[y][x]=v
    r=random.Random(2)
    for i in range(40):
        for j in(1,2):
            p.c[j][i]=0x2a if (i//2)%2 else 0x49
            for k in range(8):
                for q in range(4):
                    X=i*4+q;Y=j*8+k;edge=20+3*math.sin(X*.4)
                    p.p[Y][X]=0 if Y>edge+1 else 1 if X%8<3 else 2
        p.c[24][i]=0x89
        for k in range(8):
            for q in range(4): p.p[192+k][i*4+q]=0 if k==0 or (i*4+q)%10==0 else 1
    for y in range(8): p.p[y]=[0]*160
    for i in range(40): p.c[0][i]=0xf7
    return p
def chair():                                                         # 4 x 4 Zellen, Farben 0x28 rot
    p=[[3]*16 for _ in range(32)]
    def b(x,y,w,h,v):
        for j in range(y,y+h):
            for i in range(x,x+w): p[j][i]=v
    b(2,0,12,14,0);b(3,1,10,12,1);b(4,2,8,4,2);b(5,7,1,6,0);b(10,7,1,6,0);b(1,13,14,9,0);b(2,14,12,6,1);b(2,14,12,2,2);b(2,22,2,9,0);b(12,22,2,9,0);b(5,22,1,5,0);b(10,22,1,5,0)
    return bytes(sum(p[j*8+k][i*4+q]<<(6-2*q) for q in range(4)) for j in range(4) for i in range(4) for k in range(8))
def lz(d,prev=None):              # Versatz 0 = Inhalt des vorigen Bildes stehen lassen
    o=bytearray();i=0;lit=bytearray();tab={}
    def fl():
        nonlocal lit
        while lit: n=min(128,len(lit));o.append(n-1);o.extend(lit[:n]);lit=lit[n:]
    while i<len(d):
        best=0;bp=0
        for p in reversed(tab.get(d[i:i+3],[])[-400:]):
            n=3
            while i+n<len(d) and n<130 and d[p+n]==d[i+n]: n+=1
            if n>best: best,bp=n,p
            if n==130: break
        if prev:
            n=0
            while i+n<len(d) and n<130 and prev[i+n]==d[i+n]: n+=1
            if n>=best and n>=3: best,bp=n,i
        n=best if best>=4 else 0
        if n: fl();o.append(128|n-3);q=i-bp;o.extend((q&255,q>>8))
        else: lit.append(d[i]);n=1
        for k in range(n): tab.setdefault(d[i+k:i+k+3],[]).append(i+k)
        i+=n
    fl();return bytes(o)
def sprite(t,mc=False):
    b=bytearray();L=t.strip('\n').split('\n')
    for y in range(21):
        l=(L[y] if y<len(L) else '').ljust(12 if mc else 24,'.')
        if mc:
            v=0
            for c in l[:12]: v=v<<2|{'.':0,'k':1,'s':2,'w':3}[c]
        else: v=int(l[:24].replace('.','0').replace('#','1'),2)
        b+=v.to_bytes(3,'big')
    b.append(0);return bytes(b)
SPR=[sprite('''
.......ww...
......w.sw..
.....k......
....kkk.....
..kkkkkkk...
.kkskkkkkk..
.ksskkkkkk..
kksskkkkkkk.
kkskkkkkkkk.
kkkkkkkkkkk.
kkkkkkkkkkk.
.kkkkkkkkk..
.kkkkkkkkk..
..kkkkkkk...
....kkk.....''',True),sprite('''
.....w.sw...
......ww....
.....k.s....
....kkk.....
..kkkkkkk...
.kkskkkkkk..
.ksskkkkkk..
kksskkkkkkk.
kkskkkkkkkk.
kkkkkkkkkkk.
kkkkkkkkkkk.
.kkkkkkkkk..
.kkkkkkkkk..
..kkkkkkk...
....kkk.....''',True),sprite('''
s....s.....s
.s...s....s.
..s.ss.s.s..
...ssssss...
.sssswwsss..
..sswwwwss..
sssswwwwwsss
..sswwwwws..
.sssswwwsss.
...ssssss...
..s.ss.s.s..
.s...s....s.
s....s.....s''',True),sprite('''
s..s.s..s..s
.s........s.
...s.ss.s...
s..........s
..s..ww..s..
....w..w....
s.s.w..w.s.s
..s..ww..s..
s..........s
...s.ss.s...
.s........s.
s..s.s..s..s''',True),sprite('''
..kkkkkkkk..
..kssssssk..
..kssssssk..
..kssssssk..
kkkssssssskk
kssssssssssk
.kssssssssk.
..kssssssk..
...kssssk...
....kssk....
.....kk.....''',True),sprite('''
............
............
.....s......
.s.......s..
...s.s.s....
s....s.....s
..s.....s...
....sss.....
.ss.....ss..
............''',True),sprite('''
............
..sss.......
..sss.......
............
............
........ss..
........ss..
............
.s..........
.s..........
.s...ssss...
............
............
..........ss
..........ss
............
..ss........
..ss........
.......s....
.......s....
............''',True),sprite('''
............
...s........
...s....sss.
...s........
............
............
......sss...
......sss...
............
ss..........
ss........s.
..........s.
..........s.
....sss.....
............
............
........ss..
........ss..
.s..........
.sss........
............''',True)]
def gag():                                                            # Augenpaare fuer das Intro: zu, halb, offen, Blick links, rechts
    b=b''
    for k in range(5):
        t=[]
        for y in range(21):
            l=''
            for x in range(24):
                cx=5.5 if x<12 else 18.5;d=math.hypot(x-cx,(y-10)*(1 if k>1 else 2.6 if k else 9));v=d<5.6
                dx={3:-2,4:2}.get(k,0)
                if k and math.hypot(x-cx-dx,y-10-(1 if k>2 else 0))<2.3: v=False
                if k==0: v=(y==10+(abs(x-cx)<4)) and abs(x-cx)<5.6
                l+='#' if v else '.'
            t.append(l)
        b+=sprite('\n'.join(t))
    return b
if __name__=='__main__':
    open('gag.bin','wb').write(gag())
    fc=faces();inn=oval(0,1.6)
    fb=b''
    for p in fc: fb+=cols([[p[y][x]*inn[y][x] for x in range(20)] for y in range(40)],5)
    inner=cols([[3*inn[y][x] for x in range(20)] for y in range(40)],5)
    mask=b''.join(bytes(255^b for b in cols([[3*v for v in l] for l in oval(s)],6)).ljust(256,b'\xff') for s in range(4))
    cov=bytearray()
    for s in range(4):                                               # welche der 6x6 Zellen gehoeren dem Gesicht
        m=[[0]*s+l[:20]+[0]*(4-s) for l in inn]                      # der schwarze Rand braucht keine eigene Farbe
        for o in range(8):
            for j in range(6):
                b=0
                for i in range(6):
                    n=sum(m[j*8+k-o][i*4+q] for k in range(8) for q in range(4) if 0<=j*8+k-o<40)
                    if n>=4: b|=1<<i
                cov.append(b)
    pics=[];rows=b''
    for s in range(8):
        p,a,b=floe(s);pics.append(p);rows+=bytes(a)+bytes(b)
    pics+=[yard(),hall()];ov=b'';adr=[]
    pv=None
    for p in pics: b=p.bytes();c=lz(b,pv);pv=b;adr.append(len(ov));ov+=c
    if '-v' in sys.argv: print('Bilder',len(ov),[b-a for a,b in zip(adr,adr[1:]+[len(ov)])])
    def tab(n,v): return f'{n}:\n'+''.join(' .byte '+','.join(str(x&255) for x in v[i:i+32])+'\n' for i in range(0,len(v),32))
    # Einheitsvektor aus |dx|/2, |dy|/2 (je 0-19), Laenge 64
    NX=[];NY=[]
    for y in range(20):
        for x in range(20):
            d=math.hypot(x,y) or 1;NX.append(round(64*x/d) if x or y else 0);NY.append(round(64*y/d) if x or y else 64)
    over={'pics':ov,'faces':fb,'mask':mask,'cov':bytes(cov),'rows':rows,'nx':bytes(NX),'ny':bytes(NY),'inner':inner,'chair':chair(),'spr':b''.join(SPR)}
    blob=b'';inc=''
    for k,v in over.items(): inc+=f'OV_{k}={len(blob)}\nOL_{k}={len(v)}\n';blob+=v
    open('over.bin','wb').write(blob)
    inc+='PICL: .byte '+','.join(str(a&255) for a in adr)+'\nPICH: .byte '+','.join(str(a>>8) for a in adr)+'\n'
    inc+='RAMP: .byte '+','.join(str(a<<4|b) for a,b in RAMP)+'\n'
    P=[round(16.3516*2**(i/12)*16777216/985248) for i in range(96)]
    inc+=tab('FLO',[p&255 for p in P])+tab('FHI',[p>>8 for p in P])
    inc+=tab('SQL',[min(i*i,65535)&255 for i in range(48)])+tab('SQH',[i*i>>8 for i in range(48)])
    # Startkreis fuer 16 Plaetze (Mitte des Gesichts)
    inc+='RINGX: .byte '+','.join(str(round((CX+105*math.cos(i*math.pi/8))/2)-10) for i in range(16))+'\nRINGY: .byte '+','.join(str(round(CY+58*math.sin(i*math.pi/8))-22) for i in range(16))+'\n'
    inc+='SRX: .byte '+','.join(str(a//2) for a,_ in STG)+'\nSRY: .byte '+','.join(str(b) for _,b in STG)+'\n'
    open('data.inc','w').write(inc)
    if '-v' in sys.argv: print('Ueberlagerung',len(blob))
    if '-p' in sys.argv:
        from PIL import Image
        o=sys.argv[sys.argv.index('-p')+1]
        def draw(im,p,X,Y,c3):
            for y in range(200):
                for x in range(160):
                    c=p.c[y>>3][x>>2];v=p.p[y][x];q=PAL[(0,c>>4,c&15,c3)[v]];im.putpixel((X+x*2,Y+y),q);im.putpixel((X+x*2+1,Y+y),q)
        im=Image.new('RGB',(328*2,208*2+100),(30,30,30))
        for k,(i,c) in enumerate(((0,1),(4,1),(8,15),(9,7))): draw(im,pics[i],k%2*328,k//2*208,c)
        mo=oval(0)
        for k,p in enumerate(fc):
            for y in range(40):
                for x in range(20):
                    if mo[y][x]:
                        v=p[y][x]*inn[y][x];q=PAL[(0,*RAMP[k],1)[v]]
                        for d in(0,1): im.putpixel((k%8*48+4+x*2+d,420+k//8*46+y),q)
        im.resize((im.width*2,im.height*2),0).save(o+'/idi.png')
