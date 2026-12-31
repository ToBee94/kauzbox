"""Eigene Stuecke als PSID bauen (ton/) und fuer das Programm packen; dazu Tabellen und Sprites"""
import os,sys,subprocess,struct,tempfile
D=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,D+'/ton');os.chdir(D)
sys.dont_write_bytecode=True;import satz
LIED=[('dusk','DUNKELWALD'),('finale','HEIMFLUG'),('uhrwerk','UHRWERK'),('riff','VERSUNKEN'),('frost','FROSTGIPFEL'),('ember','GLUTMORGEN'),('blutmond','BLUTMOND'),('swamp','GIFTSUMPF')]
CFG='MEMORY { Z: start=$FA,size=6,type=rw; M: start=$1000,size=$7000,type=rw,file=%O; }\nSEGMENTS { ZEROPAGE: load=Z,type=zp; CODE: load=M,type=rw; RODATA: load=M,type=ro; }\n'
def psid(key,name):
    src='.segment "CODE"\n jmp ini\n jmp au_tick\nini: jsr au_init\n lda #0\n jmp au_song\n'+satz._emit(key)
    with tempfile.TemporaryDirectory() as t:
        open(t+'/a.s','w').write(src);open(t+'/a.cfg','w').write(CFG)
        for c in(['ca65','-o',t+'/a.o',t+'/a.s'],['ld65','-C',t+'/a.cfg','-o',t+'/a.bin',t+'/a.o']):
            r=subprocess.run(c,capture_output=True,text=True)
            if r.returncode: sys.exit(r.stdout+r.stderr)
        b=open(t+'/a.bin','rb').read()
    f=lambda s:s.encode('latin1').ljust(32,b'\0')
    return b'PSID'+struct.pack('>HHHHHHHI',2,124,0,0x1000,0x1003,1,1,0)+f(name)+f('KAUZBAU STUDIOS')+f('2026 KAUZBAU')+struct.pack('>HBBH',0x14,0,0,0)+struct.pack('<H',0x1000)+b
SATZ2={'uhrwerk','riff','blutmond'};T={}
for f,g in(('songs.py',lambda k:k not in SATZ2),('songs2.py',lambda k:k in SATZ2)):
    satz.lade(f)
    for l in LIED:
        if g(l[0]): T[l[0]]=psid(*l)
T=[T[k] for k,_ in LIED];N0=len(T[0]);os.makedirs('sid',exist_ok=True)
for (k,n),b in zip(LIED,T): open(f'sid/{k}.sid','wb').write(b)
# ---- Packer: Laenge/Abstand, Woerterbuch = erstes Stueck. Token: 0x00-0x7f = n+1 Bytes woertlich; 0x80|l, lo, hi = l+4 Bytes ab Abstand (rueckwaerts); 0xff = Ende
def pack(d,dic):
    a=dic+d;o=bytearray();i=len(dic);lit=bytearray();idx={}
    for k in range(len(dic)): idx.setdefault(a[k:k+4],[]).append(k)
    def fl():
        while lit: n=min(128,len(lit));o.append(n-1);o.extend(lit[:n]);del lit[:n]
    while i<len(a):
        bl=bp=0
        for p in idx.get(a[i:i+4],[])[-400:]:
            n=4
            while n<130 and i+n<len(a) and a[p+n]==a[i+n]: n+=1
            if n>=bl: bl,bp=n,p
        n=bl if bl>=4 else 1
        if n>1: fl();x=i-bp;o+=bytes([0x80|(n-4),x&255,x>>8])
        else: lit.append(a[i])
        for k in range(i,i+n): idx.setdefault(a[k:k+4],[]).append(k)
        i+=n
    fl();o.append(255);return bytes(o)
BL=0x1000;assert all(len(t)<=BL for t in T),[len(t) for t in T]
T=[t.ljust(BL,b'\0') if i==0 else t for i,t in enumerate(T)]
P=b''.join(pack(t,T[0] if i else b'') for i,t in enumerate(T))
open('tunes.bin','wb').write(P)
print([len(t) for t in T],len(P))
# ---- Tabellen
import math,vmops
vmops.gen()
def by(n,L,w=1):
    return f'{n}:\n'+'\n'.join((' .byte ' if w==1 else ' .word ')+','.join(map(str,L[i:i+16])) for i in range(0,len(L),16))+'\n'
pt=[round(256*2**(i/12)) for i in range(-12,13)]
t=by('ptl',[p&255 for p in pt])+by('pth',[p>>8 for p in pt])
t+=by('flow',[255]+[round(210*2**(-i/8.5)) +3 for i in range(1,33)])+by('fhig',[0]+[round(6*2**(i/6.4)) for i in range(1,33)])
t+=by('vtab',[(v*x+7)//15 for v in range(16) for x in range(16)])
t+='; Namen der eigenen Stuecke\n'+''.join(' .byte "%s"\n'%n.ljust(12) for _,n in LIED).join(['lname0:\n',''])+by('llen0',[len(x) if i else N0 for i,x in enumerate(T)],2)
open('tab.inc','w').write(t)
# ---- Schallplatte: Viertel 24 x 48 Punkte (doppelt breit): Winkel 0-63 und Halbmesser; Muster in Ringen zu 64 Winkeln
an=[];ra=[]
for y in range(48):
    for x in range(24):
        dx=(x+.5)*2;dy=y+.5;an.append(min(63,int(math.atan2(dy,dx)/(math.pi/2)*64)));ra.append(min(63,round(math.hypot(dx,dy))))
open('platte.bin','wb').write(bytes(an+ra))
tex=[]
for ring in range(12):
    for a in range(64):
        w=(a+.5)/64*2*math.pi;c=3
        if ring<10:
            r=ring*2+1;X=r*math.cos(w);Y=r*math.sin(w)
            for ex in(-8,8):
                q=math.hypot(X-ex,Y+3)
                if q<6.4: c=0
                if q<2.6: c=2
            if abs(X)<2.6 and 2<Y<8 and abs(X)<(9-Y)*.5: c=0
            if r<2: c=0
            if ring==9: c=2
        elif ring==10: c=2 if a&3<2 else 0
        else: c=3 if a%32<3 else 1
        tex.append(c)
open('tex.bin','wb').write(bytes(tex))
# ---- Tonarme: 8 Stellungen, je 2 Sprites (senkrecht verdoppelt); Versatz x
arm=[];ofs=[]
def spr(P):
    b=bytearray(64)
    for x,y in P:
        if 0<=x<24 and 0<=y<21: b[y*3+x//8]|=128>>(x&7)
    return b
for k in range(8):
    r=43-20*k/7;tx=48+.80*r;ty=112+.60*r;px,py=101,70;H=[]
    pts=[(px+(tx-px)*i/200,py+(ty-py)*i/200) for i in range(201)]
    for half in(0,1):
        y0=py-4+42*half;S=[p for p in pts if y0<=p[1]<y0+42];xs=[p[0] for p in S];x0=int((min(xs)+max(xs))/2)-12;P=set()
        for X,Y in S:
            for q in(0,1): P.add((int(X)-x0+q,int((Y-y0)//2)))
        if half==0:
            for X in range(-4,5):
                for Y in range(-2,3):
                    if X*X+4*Y*Y<18: P.add((px-x0+X,2+Y))
        ex=pts[-1]
        if y0<=ex[1]<y0+42:
            for X in range(-3,3):
                for Y in range(-3,1): P.add((int(ex[0])-x0+X,int((ex[1]-y0)//2)+Y))
        ofs.append(x0);arm.append(spr(P))
open('arm.bin','wb').write(b''.join(arm));open('tab.inc','a').write(by('armx',ofs))
# ---- Gag: die Kauzaugen als Schallplatten, 8 Drehungen (mehrfarbig: 1 schwarz, 2 gelb, 3 weiss)
G=bytearray()
for f in range(8):
    b=bytearray(64)
    for y in range(21):
        for x in range(12):
            X=(x-5.5)*2;Y=y-10;r=math.hypot(X,Y);a=(math.atan2(Y,X)-f*math.pi/4)%(2*math.pi);c=0
            if r<10.8: c=2
            if r<8.9: c=3 if a<.75 or math.pi<a<math.pi+.45 else 1
            if r<4.6: c=2
            if r<4.6 and a<.8 and r>2.6: c=3
            if r<1.5: c=1
            b[y*3+x//4]|=c<<(6-2*(x&3))
    G+=b
open('augen.bin','wb').write(G)
