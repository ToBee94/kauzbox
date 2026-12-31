#!/usr/bin/env python3
"""SIDIFY: Tabellen und Partitur der Demo. Schreibt tab.inc und kern.bin in diesen Ordner. Nur Standardbibliothek."""
import math,random
def nn(s):
    n={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'H':11}[s[0]];i=1
    if s[1]=='#':n+=1;i=2
    return n+12*(int(s[i:])+1)
def track(t):                      # Noten je Takt, Laenge in Sechzehnteln, '-' = Pause
    o=[]
    for bar in t.split('|'):
        s=0
        for w in bar.split():
            p,l=w.split(':');o.append((0 if p=='-' else nn(p),int(l)));s+=int(l)
        assert s==16,(bar,s)
    return o
STEP=1200                          # Samples je Sechzehntel bei 8 kHz: 100 Schlaege je Minute
MEL=track('''A4:3 C5:1 E5:4 D5:2 C5:2 D5:4|C5:6 A4:2 F4:4 -:4|G4:3 C5:1 E5:4 G5:4 E5:4|D5:8 H4:4 -:4|
A4:3 C5:1 E5:4 D5:2 C5:2 E5:4|F5:6 E5:2 D5:4 C5:4|H4:4 D5:4 G5:4 F5:4|E5:10 -:6|
A5:4 G5:2 E5:2 G5:4 E5:4|F5:4 E5:2 C5:2 A4:6 -:2|G5:4 E5:2 C5:2 D5:4 E5:4|D5:6 H4:2 G4:4 -:4|
A5:4 G5:2 E5:2 C6:4 H5:4|A5:6 G5:2 F5:4 E5:4|D5:4 E5:4 F5:4 G#5:4|A5:12 -:4''')
BAS=track('''A1:4 A1:2 A2:2 A1:4 E2:4|F2:4 F2:2 C2:2 F2:4 A1:4|C2:4 C2:2 G2:2 C2:4 E2:4|G2:4 G2:2 D2:2 G2:4 H1:4|
A1:4 A1:2 A2:2 A1:4 E2:4|F2:4 F2:2 C2:2 F2:4 A1:4|G2:4 G2:2 D2:2 G2:4 H1:4|E2:4 E2:4 E2:4 G#2:4|
A1:4 A1:2 A2:2 A1:4 E2:4|F2:4 F2:2 C2:2 F2:4 A1:4|C2:4 C2:2 G2:2 C2:4 E2:4|G2:4 G2:2 D2:2 G2:4 H1:4|
A1:4 A1:2 A2:2 A1:4 E2:4|F2:4 F2:2 C2:2 F2:4 A1:4|E2:4 E2:4 E2:4 G#2:4|A1:8 E2:4 A1:4''')
TRI={'Am':(57,60,64),'F':(57,60,65),'C':(55,60,64),'G':(55,59,62),'E':(56,59,64)}
CH=['Am','F','C','G','Am','F','G','E','Am','F','C','G','Am','F','E','Am']
DR=['K..HS..HK.KHS..H']*15+['K..HS..HK...S.SS']
NW=128
def kernel(f0fs):                  # 12 Halbtoene x (cos,sin) x 128 Werte, Hann-Fenster, +128
    o=[]
    for k in range(12):
        f=f0fs*2**(k/12)
        for fn in(math.cos,math.sin):
            o+=[128+round(120*(.5-.5*math.cos(2*math.pi*(n+1)/(NW+1)))*fn(2*math.pi*f*(n-63.5))) for n in range(NW)]
    return bytes(o)
TAPS=[.5,.3112,-.0868,.0370,-.0114]   # Halbband, Abstand 0,1,3,5,7
TAPS[1]=.25-sum(TAPS[2:])
def c16(g):return [round(c*g*65536) for c in TAPS]
SQA=[(int(math.floor((i-256)**2/512+.5))+110)&255 for i in range(512)]
SQB=[(int(math.floor((i-255)**2/512+.5)))&255 for i in range(512)]
def db(n,v,w=16):
    v=[int(x)&255 for x in v];return f'{n}:\n'+''.join(' .byte '+','.join(map(str,v[i:i+w]))+'\n' for i in range(0,len(v),w))
def lohi(n,v):return db(n+'l',[x&255 for x in v])+db(n+'h',[x>>8 for x in v])
def rle(tr):return [x for p,l in tr for x in(p,l)]+[255]
LG=[0]+[min(255,round(16*math.log2(v))) for v in range(1,256)]
EX=[max(0,min(63,round(2**(i/16)*4-4))) for i in range(64)]
def wave(a):
    v=[sum(x*math.sin(2*math.pi*(i+1)*n/256) for i,x in enumerate(a)) for n in range(256)];m=max(map(abs,v));return [128+round(100*x/m) for x in v]
W_MEL=wave((1,.45,.3,.12,.06));W_BAS=wave((1,.6,.35,.2,.1));W_CHO=wave((1,.35,.15,.05));W_SIN=wave((1,))
F=lambda m:440*2**((m-69)/12)
if __name__=='__main__':
    open('kern.bin','wb').write(kernel(55/500)+kernel(110/500))
    o='; erzeugt von gen.py\n'
    o+=db('lgt',LG)+db('ext',EX)
    for n,g in(('tapa',.8),('tapb',1.0)):
        c=c16(g);o+=db(n,[b for x in c for b in(x&255,x>>8&255,x>>16&255)])
    o+=lohi('sif',[min(65535,round(F(m)*16777216/985248)) for m in range(21,117)])       # SID-Frequenz ab MIDI 21
    o+=lohi('syi',[round(F(m)*65536/8000) for m in range(21,96)])                        # Phasenschritt der Demo
    o+=db('smel',rle(MEL))+db('sbas',rle(BAS))+db('scho',[x for c in CH for x in TRI[c]])+db('sdru',[{'.':0,'K':1,'S':2,'H':3}[c] for b in DR for c in b])
    o+=db('pc12',[m%12 for m in range(128)])
    open('tab.inc','w').write(o)
    open('wav.inc','w').write(db('w_mel',W_MEL)+db('w_bas',W_BAS)+db('w_cho',W_CHO)+db('w_sin',W_SIN)+db('sqta',[x for x in SQA])+db('sqtb',SQB))
