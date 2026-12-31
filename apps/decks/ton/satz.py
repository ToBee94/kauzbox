"""Notensatz aus NACHTFALTER ULTIMATE (audio/work/build.py), gekuerzt: ein Lied, drei Stimmen, keine Effekte"""
import os,sys,re
D=os.path.dirname(os.path.abspath(__file__)); R=[]
def out(s): R.append(s)
def byt(l,bs):
    if l: out(l+':')
    bs=[b&255 for b in bs]
    for i in range(0,len(bs),16): out('\t.byte '+','.join('$%02x'%b for b in bs[i:i+16]))
P,G,S,T,N=0x40,0x40,0x20,0x10,0x80
A=0x80  # absolute note
C=0x40  # chord tone
# ---- wavetables: name -> rows (ctrl,arp,frames), ('L',row) = loop
W=dict(
 kick=[(0x81,A|76,1),(0x41,A|50,1),(0x11,A|42,1),(0x11,A|36,1),(0x11,A|31,2),(0x11,A|27,2),(0x10,A|24,9),('L',6)],
 snare=[(0x81,A|82,1),(0x41,A|53,1),(0x81,A|78,1),(0x41,A|47,1),(0x81,A|80,2),(0x80,A|84,9),('L',5)],
 hat=[(0x81,A|94,2),(0x80,A|95,9),('L',1)],
 ohat=[(0x81,A|95,1),(0x81,A|92,9),('L',1)],
 tomh=[(0x81,A|70,1),(0x11,A|58,2),(0x11,A|55,2),(0x11,A|52,3),(0x11,A|49,4),(0x10,A|46,9),('L',5)],
 toml=[(0x81,A|66,1),(0x11,A|50,2),(0x11,A|46,2),(0x11,A|43,3),(0x11,A|40,4),(0x10,A|37,9),('L',5)],
 crash=[(0x81,A|90,2),(0x81,A|95,3),(0x81,A|87,9),('L',1)],
 clap=[(0x81,A|80,1),(0x80,A|80,1),(0x81,A|81,1),(0x80,A|80,1),(0x81,A|79,3),(0x80,A|79,9),('L',5)],
 puls=[(0x41,0,99),('L',0)],
 saw=[(0x21,0,99),('L',0)],
 tri=[(0x11,0,99),('L',0)],
 bass=[(0x81,A|74,1),(0x41,12,1),(0x41,0,99),('L',2)],
 sbass=[(0x41,12,1),(0x21,0,2),(0x41,0,99),('L',2)],
 lead=[(0x21,12,1),(0x21,0,2),(0x41,0,99),('L',2)],
 hero=[(0x81,A|86,1),(0x21,12,1),(0x41,0,3),(0x21,0,1),('L',2)],
 bell=[(0x11,24,1),(0x11,12,2),(0x11,0,99),('L',2)],
 glass=[(0x41,24,1),(0x11,19,1),(0x11,12,2),(0x11,0,3),(0x11,12,1),('L',3)],
 flute=[(0x81,A|90,1),(0x11,0,99),('L',1)],
 ring=[(0x15,12,1),(0x15,0,99),('L',1)],
 slime=[(0x15,7,1),(0x43,12,1),(0x43,9,1),(0x43,7,1),(0x43,4,1),(0x43,2,2),(0x43,0,3),(0x43,2,2),(0x43,5,2),('L',5)],
 growl=[(0x43,30,1),(0x43,26,1),(0x43,23,1),(0x43,21,1),(0x43,19,2),(0x43,17,2),(0x43,16,3),(0x43,14,3),(0x43,16,3),('L',7)],
 chip=[(0x41,C|0,1),(0x41,C|1,1),(0x41,C|2,1),(0x41,C|3,1),('L',0)],
 slow=[(0x21,C|0,2),(0x41,C|1,2),(0x41,C|2,2),(0x41,C|4,2),(0x41,C|3,2),(0x41,C|2,2),('L',0)],
 owl=[(0x11,0xff&0x7d,2),(0x11,0,8),(0x11,0x7f,3),(0x11,0x7e,99),('L',3)],
 oct=[(0x21,0,2),(0x41,12,2),('L',0)],
)
# ---- instruments: name -> (wave,AD,SR,pw/16,pwspeed,pwdepth/16,vib,vibdelay,gate frames,layer,detune)
I={}; order=[]
def ins(n,w,ad,sr,pw=0x80,ps=0,pd=0,vd=0,vw=0,gl=0,lay=0,det=0): I[n]=(w,ad,sr,pw,ps,pd,vd,vw,gl,lay,det); order.append(n)
ins('K','kick',0x00,0xF7,gl=8)                        # drums (0..15)
ins('S','snare',0x00,0xC8,gl=6,lay=1)
ins('H','hat',0x00,0x64,gl=2,lay=2)
ins('O','ohat',0x00,0x78,gl=5,lay=2)
ins('T','tomh',0x00,0xE8,gl=10,lay=1)
ins('U','toml',0x00,0xF9,gl=11,lay=1)
ins('X','crash',0x00,0xAB,gl=8,lay=1)
ins('P','clap',0x00,0xA7,gl=7,lay=1)
ins('h','hat',0x00,0x43,gl=2,lay=3)                   # ghost hat
ins('t','tomh',0x00,0x96,gl=6,lay=3)
ins('k','kick',0x00,0xF7,gl=8,lay=0)
ins('bass','bass',0x09,0xA5,0x60,3,0x30,det=2)
ins('sbass','sbass',0x08,0x85,0x40,5,0x50,det=2)
ins('stac','bass',0x06,0x54,0x50,4,0x40,gl=5,det=2)
ins('sub','tri',0x0A,0xC8,det=1)
ins('lead','lead',0x09,0xA8,0x50,2,0x50,vd=3,vw=14,det=2)
ins('hero','hero',0x0A,0xB8,0x60,3,0x40,vd=3,vw=14,det=3)
ins('soft','puls',0x3A,0x9A,0x30,2,0x60,vd=3,vw=18,det=2)
ins('flute','flute',0x2A,0xCA,vd=4,vw=14,det=3)
ins('bell','bell',0x0A,0x5A,vd=2,vw=8,det=3)
ins('glass','glass',0x07,0x29,0x80,0,0,det=4)
ins('pluck','puls',0x06,0x26,0x30,6,0x40,det=3)
ins('arp','puls',0x00,0x77,0x28,4,0x50,gl=4,det=3)
ins('chip','chip',0x08,0x67,0x40,5,0x40,det=3)
ins('pad','slow',0x7A,0x8B,0x40,3,0x50,det=4)
ins('str','saw',0x6A,0x8B,vd=2,vw=20,det=5)
ins('ring','ring',0x09,0x99,vd=3,vw=14,det=0)
ins('slime','slime',0x08,0x97,0x70,7,0x40,det=0)
ins('growl','growl',0x09,0xA6,0x60,6,0x40,det=0)
ins('stab','chip',0x05,0x36,0x60,6,0x30,gl=7,det=4)
ins('owl','owl',0x49,0xBA,vd=3,vw=16,det=2)
ins('oct','oct',0x07,0x55,0x50,5,0x40,gl=9,det=3)
ID={n:i for i,n in enumerate(order)}
CH=['m','M','m7','M7','s2','s4','d','M9','m9','7','5','a']
CT=[(0,3,7,12),(0,4,7,12),(0,3,7,10),(0,4,7,11),(0,2,7,12),(0,5,7,12),(0,3,6,9),(0,4,7,14),(0,3,7,14),(0,4,7,10),(0,7,12,19),(0,4,8,12)]
NN={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
pats=[]; patidx={}
def note(s):
    m=re.match(r'^([A-G])([#b]?)(\d)$',s)
    if m: return NN[m[1]]+{'':0,'#':1,'b':-1}[m[2]]+12*int(m[3])
    m=re.match(r'^([0-3])([a-g])$',s)      # chord tone, octave a=1..g=7
    if m: return 0x64+4*(ord(m[2])-97)+int(m[1])
    raise ValueError(s)
plen={}
def pat(txt):
    b=[];d=None;tot=0
    for t in txt.split():
        if t=='|': continue
        if t[0]=='@': b.append(0xA0+ID[t[1:]]); continue
        nd=d
        if ':' in t: t,x=t.split(':'); nd=int(x)
        leg=t[0]=='~'
        if leg: t=t[1:]
        cont=leg or t in('.','_')
        if nd!=d:
            if cont: b.append(0x62)
            b.append(0x80+nd-1); d=nd
            if leg: pass
        elif leg: b.append(0x62)
        if t=='.': b.append(0x60)
        elif t=='_': b.append(0x61)
        elif t[0]=='!': b.append(0xE0+ID[t[1:]])
        else: b.append(note(t))
        tot+=d
    b.append(0xFF); k=tuple(b)
    if k not in patidx: patidx[k]=len(pats); pats.append(k); plen[patidx[k]]=tot; assert len(b)<250
    return patidx[k]
LV={'full':0,'echo':1,'faint':2,'pan':3,'mid':4}
songs=[]
class Song:
    def __init__(s,**k): s.__dict__.update(k)
def orderlist(txt,pp):
    b=[];tot=0;rep=1;loop=None;pos={}
    for t in txt.split():
        if t=='LOOP': loop=len(b); lt=tot
        elif t[0]=='x' and t[1:].isdigit(): rep=int(t[1:]); assert 1<rep<=16; b.append(0xE0+rep-1)
        elif t[0] in'+-' : b.append(0xA0+int(t))
        elif t[0]=='=': b.append(0xF0+LV[t[1:]])
        elif t[0]=='d' and t[1:].isdigit(): b+= [0xFB,int(t[1:])]; tot+=int(t[1:])
        else:
            b.append(pp[t]); tot+=plen[pp[t]]*rep; rep=1
    if loop is None: b.append(0xFF); return b,tot,None
    b+=[0xFE,loop]; return b,tot,tot-lt
def filt(base,lfo=0,depth=0,env=0,spd=0,res=0,route=0,mode=0x10,m=0): return [base,lfo,depth,env,spd,res<<4|route,mode|15,m]
def song(name,sp,chords,pp,ch,fl,fr,thr=(0,1,0,0,1,0),force=3,rpc=16):
    pp={k:pat(v) for k,v in pp.items()}
    c=[];lp=0;n=0
    for t in chords.split():
        if t=='LOOP': lp=len(c); continue
        r,q=t.split('.'); c.append(CH.index(q)<<4|int(r))
    cl=(len(c)-lp)*rpc; c+=[0xFF,lp]
    fl=fl[:6]+[fl[6]&0xf0|13]+fl[7:]
    os_=[orderlist(x,pp) for x in ch]
    for o in os_:
        pass
    songs.append((name,sp,rpc,force,c,[o[0] for o in os_],thr,fl,fr))
def lade(datei):                 # hoechstens 128 Muster je Satz, darum einzeln
    pats.clear();patidx.clear();plen.clear();songs.clear();exec(open(D+'/'+datei).read(),globals());assert len(pats)<=128
def _emit(sel):
    # nur das Lied sel, nur seine Noten der ersten drei Kanaele
    name,sp,rpc,force,c,os_,thr,fl,fr=next(q for q in songs if q[0]==sel);ren={};OS=[]
    for o in os_[:3]:
        q=[];i=0
        while i<len(o):
            b=o[i]
            if b<0x80: ren.setdefault(b,len(ren)); q.append(ren[b])
            else:
                q.append(b)
                if b>=0xF8 and i+1<len(o): i+=1;q.append(o[i])
            i+=1
        OS.append(q)
    P=[pats[k] for k in ren]
    code=open(D+'/engine.s').read().rstrip()+'\n'; R.clear()
    out('.segment "RODATA"')
    f=[min(65535,round(16.3515978*2**(n/12)*2**24/985248)) for n in range(96)]
    byt('au_ftl',[x&255 for x in f]); byt('au_fth',[x>>8 for x in f])
    byt('au_oct',[12*(i+1) for i in range(7)])
    byt('au_chords',[x for c in CT for x in c])
    used=[]; st={}; w=[];a=[];d=[]
    for n in order:
        k=I[n][0]
        if k in st: continue
        st[k]=len(w)
        for r in W[k]:
            if r[0]=='L': w.append(0);a.append(st[k]+r[1]);d.append(0)
            else: w.append(r[0]);a.append(r[1]);d.append(r[2]-1)
    assert len(w)<=256
    byt('au_wave',w);byt('au_warp',a);byt('au_wdl',d)
    byt('au_i_wt',[st[I[n][0]] for n in order])
    for j,l in enumerate(['ad','sr','pw','ps','pd','vd','vw','gl','lay','det']): byt('au_i_'+l,[I[n][j+1] for n in order])
    byt('au_endpat',[0xFF])
    out('au_patl:');[out('\t.byte <au_pt%d'%i) for i in range(len(P))]
    out('au_path:');[out('\t.byte >au_pt%d'%i) for i in range(len(P))]
    for i,p in enumerate(P): byt('au_pt%d'%i,p)
    out('au_songs:\t.word au_sg0')
    byt('au_sg0',[sp[0],sp[1],rpc,3]);out('\t.word au_ch0')
    for j in range(6): out('\t.word au_or%d'%min(j,2))
    byt('',thr);byt('',fl);byt('au_ch0',c)
    for j in range(3): byt('au_or%d'%j,OS[j])
    return code+'\n'.join(R)+'\n'
