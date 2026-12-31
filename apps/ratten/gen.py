#!/usr/bin/env python3
"""Staedte, Sprites, Tabellen fuer RATTENFAENGER -> data.inc, town.bin, sprites.bin.  gen.py -p ordner: Vorschaubilder"""
import random,sys,math
W,H=40,23
PAL=[(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)]
# Zellarten: 0 Gasse, 16 Bruecke, 32 Wasser, 64 Barrikade, 128 Haus
ST,BR,WA,BA,HO=0,16,32,64,128
class Town:
    def __init__(s,seed):
        s.r=random.Random(seed);s.t=[[HO]*W for _ in range(H)];s.sp=[[0]*W for _ in range(H)];s.deco={}
        s.px=[[0]*320 for _ in range(200)];s.fg=[[15]*W for _ in range(25)];s.bg=[[0]*W for _ in range(25)];s.lamps=[];s.houses=[];s.trees=[];s.church=None;s.big=[]
    def rect(s,x,y,w,h,v=ST,sp=1):
        for j in range(y,y+h):
            for i in range(x,x+w):
                if 0<=i<W and 0<=j<H: s.t[j][i]=v;s.sp[j][i]=sp if v==ST else 0
    def water(s,f):
        for j in range(H):
            for i in range(W):
                if f(i,j): s.t[j][i]=WA;s.sp[j][i]=0
    # ---------------------------------------------------------- Zeichnen
    def cell(s,x,y,rows,fg,bg):
        for j in range(8):
            for i in range(8): s.px[y*8+j][x*8+i]=rows[j]>>(7-i)&1
        s.fg[y][x]=fg;s.bg[y][x]=bg
    def col(s,x,y,fg,bg): s.fg[y][x]=fg;s.bg[y][x]=bg
    def house(s,x,y,w,h):
        r=s.r;roofs=[((10,2),(2,9)),((10,2),(2,0)),((8,9),(9,0)),((12,11),(11,0)),((14,6),(6,0)),((8,2),(2,9)),((12,11),(11,0)),((14,6),(6,0))]
        lit,dark=r.choice(roofs);rh=h-1 if h>1 else 1;top=max(1,rh//2) if rh>1 else 1
        for j in range(rh):
            c=lit if j<top else dark
            for i in range(w):
                s.col(x+i,y+j,c[1],c[0])
        X0,Y0,X1,Y1=x*8,y*8,(x+w)*8,(y+rh)*8
        for yy in range(Y0,Y1):
            for xx in range(X0,X1):
                v=0
                if yy%4==3: v=1                                   # Ziegelreihen
                elif (xx+(yy//4%2)*3)%6==0 and yy%4>0: v=1
                if yy>=Y0+top*8 and yy<Y0+top*8+2 and rh>1: v=1    # First
                if xx==X1-1 or xx==X0: v=1
                if yy==Y0: v=0
                if yy==Y1-1: v=1
                s.px[yy][xx]=v
        if rh>=2 and w>=3:                                          # Schornstein
            cx=x+r.randrange(w);s.cell(cx,y,[0x00,0x7e,0x7e,0x00,0x7e,0x42,0x42,0x7e],dark[1] if dark[1] else 0,lit[0])
        if h>1:
            door=r.randrange(w)
            for i in range(w):
                X,Y=x+i,y+h-1;k=r.random()
                if i==door: s.cell(X,Y,[0xff,0xe7,0xc3,0xc3,0xcb,0xc3,0xc3,0xc3],9 if k<.6 else 0,12 if k<.6 else 8)
                elif k<.52: s.cell(X,Y,[0xff,0x81,0x91,0x91,0xff,0x91,0x91,0xff],9,7)
                elif k<.7: s.cell(X,Y,[0xff,0x81,0x91,0x91,0xff,0x91,0x91,0xff],0,6)
                else: s.cell(X,Y,r.choice([[0xff,0x81,0xc1,0xa1,0x91,0x89,0x85,0xff],[0xff,0x81,0x83,0x85,0x89,0x91,0xa1,0xff],[0xff,0x89,0x89,0x89,0xff,0x89,0x89,0xff]]),9,12)
    def tree(s,x,y):
        for j in range(2):
            for i in range(2):
                if s.t[y+j][x+i]!=HO: return
        for yy in range(16):
            for xx in range(16):
                d=math.hypot(xx-7.5,yy-7);a=math.atan2(yy-7,xx-7.5);R=7.2+math.sin(a*7)*.8
                s.px[y*8+yy][x*8+xx]=int(d<R and not(d<R-1.5 and (xx*3+yy*5)%7<2+(xx+yy>17)*2))
        for j in range(2):
            for i in range(2): s.col(x+i,y+j,13 if i+j==0 else 5,0)
    def draw(s):
        used=[[s.t[j][i]!=HO for i in range(W)] for j in range(H)]
        def block(x,y,w,h):
            for j in range(h):
                for i in range(w): used[y+j][x+i]=True
        for x,y,w,h in s.big:                                       # Kirche: helles Dach, Turm, Kauz
            block(x,y,w,h);s.house(x,y,w,h)
            for j in range(h-1):
                for i in range(w): s.col(x+i,y+j,*((11,15) if j==0 else (0,11) if j>=2 else (11,12)))
            for i in range(w): s.cell(x+i,y+h-1,[0xff,0x99,0x3c,0x3c,0x3c,0x3c,0x3c,0xff] if i%2 else [0xff,0,0xe7,0,0x7e,0,0xe7,0xff],9 if i%2 else 11,7 if i%2 else 12)
            m=x+w//2;s.cell(m,y,[0x18,0x18,0x7e,0x18,0x18,0x18,0x3c,0xff],0,15);s.cell(m,y+1,[0x00,0x66,0xdb,0xff,0xdb,0x66,0x18,0x00],7,0)
        for x,y in s.trees: s.tree(x,y);block(x,y,2,2)
        for j in range(H):
            for i in range(W):
                if used[j][i]: continue
                w=1
                while i+w<W and not used[j][i+w] and w<5: w+=1
                rest=0
                while i+w+rest<W and not used[j][i+w+rest]: rest+=1
                if rest==1 and w>=4: w-=1
                h=1
                while j+h<H and h<4 and all(not used[j+h][i+k] for k in range(w)): h+=1
                if j+h<H and h==4 and all(not used[j+h][i+k] for k in range(w)) and not(j+h+1<H and all(not used[j+h+1][i+k] for k in range(w))): h=3
                if h>=2 or w>1: pass
                block(i,j,w,h);s.house(i,j,w,h)
        for j in range(H):
            for i in range(W):
                t=s.t[j][i];X,Y=i*8,j*8
                if t==ST: s.cell(i,j,[0]*8,15,0)
                elif t==WA:
                    rows=[0]*8
                    if j and s.t[j-1][i] not in(WA,): rows[0]=0xff;rows[1]=0xff;rows[2]=0xaa
                    s.cell(i,j,rows,14,6)
                    for k in range(8):
                        if (Y+k)%5==2 and k>2:
                            for q in range(8):
                                if ((X+q)*3+(Y+k)*7)%37<11 and s.r.random()<.8: s.px[Y+k][X+q]=1
                elif t==BR: s.cell(i,j,[0]*8,15,9)
                elif t==BA: s.cell(i,j,[0xff,0xff,0xdb,0xff,0xff,0xff,0xbd,0xff],8,9)
        for j in range(H):                                           # Gelaender
            for i in range(W):
                if s.t[j][i]==BR:
                    if j and s.t[j-1][i]==WA: 
                        for q in range(8): s.px[j*8][i*8+q]=int(q%4!=3)
                    if j<H-1 and s.t[j+1][i]==WA:
                        for q in range(8): s.px[j*8+7][i*8+q]=int(q%4!=3)
        for x,y in s.lamps:
            s.t[y][x]=HO;s.sp[y][x]=0;s.cell(x,y,[0x18,0x3c,0x7e,0x5a,0x7e,0x3c,0x18,0x18],7,9)
            for a in range(-2,3):
                for b in range(-2,3):
                    if abs(a)+abs(b)<=2 and 0<=x+a<W and 0<=y+b<H and s.t[y+b][x+a]==ST: s.bg[y+b][x+a]=9 if abs(a)+abs(b)==1 else 11
    def bytes(s):
        b=bytearray()
        for j in range(H):
            for i in range(W):
                for k in range(8): b.append(sum(s.px[j*8+k][i*8+q]<<(7-q) for q in range(8)))
        c=bytes(s.fg[j][i]<<4|s.bg[j][i] for j in range(H) for i in range(W))
        t=bytes(s.t[j][i]|(1 if s.sp[j][i] and s.t[j][i]==ST else 0) for j in range(H) for i in range(W))
        return bytes(b)+c+t
L=[]
# 1 WESERGASSE: Fluss unten, Bruecke und Steg
t=Town(3);t.rect(1,1,38,2);t.rect(1,1,2,16);t.rect(37,1,2,16);t.rect(1,7,38,2);t.rect(8,1,2,16);t.rect(17,7,6,8);t.rect(29,1,2,16);t.rect(1,13,38,4);t.rect(15,3,2,4);t.rect(23,3,2,4)
t.water(lambda i,j:j>=16+(1 if 8<i<30 else 0)+int(1.2*math.sin(i*.35)));t.rect(19,16,2,7,BR);t.rect(6,15,2,5,BR);t.rect(32,15,2,4,BR)
t.big=[(11,2,4,5)];t.lamps=[(20,10),(9,5),(30,5),(12,14),(27,14),(2,10),(37,10)];t.trees=[(17,3),(19,3),(21,3),(4,11),(35,11)];L.append((t,(20,12),2048,700,95,[],[],"WESERGASSE"))
# 2 ZWEI BRUECKEN: Fluss in der Mitte, Katze
t=Town(11);t.rect(1,1,15,2);t.rect(1,1,2,21);t.rect(1,20,16,2);t.rect(1,9,17,3);t.rect(7,1,2,21);t.rect(13,1,3,21);t.rect(24,1,15,2);t.rect(24,1,3,21);t.rect(37,1,2,21);t.rect(24,20,15,2);t.rect(24,9,15,3);t.rect(31,1,2,21);t.rect(1,15,14,2);t.rect(25,5,13,2);t.rect(33,14,5,3)
t.water(lambda i,j:abs(i-19.5-1.6*math.sin(j*.32))<3.1);
for y in(9,20): 
    for i in range(14,26):
        for y2 in(y,y+1):
            if t.t[y2][i]!=ST: t.t[y2][i]=BR;t.sp[y2][i]=0
t.big=[(27,12,4,5)];t.lamps=[(4,9),(14,5),(25,14),(35,9),(8,18),(32,3)];t.trees=[(3,3),(3,5),(28,3),(35,12),(3,17),(28,17)];L.append((t,(10,10),3072,1300,120,[(2,4),(38,18)],[],"ZWEI BR]CKEN"))
# 3 DIE BRETTERBUDE: Hoefe hinter Barrikaden, Waechter
t=Town(23);t.rect(1,1,38,2);t.rect(1,1,2,20);t.rect(37,1,2,20);t.rect(1,19,38,2);t.rect(18,1,3,20);t.rect(1,10,38,2)
for x,y in((5,4),(12,4),(23,4),(30,4),(5,13),(12,13),(23,13),(30,13)): t.rect(x,y,5,4)
for x,y in((7,8),(14,8),(25,8),(32,8),(7,12),(14,12),(25,12),(32,12)):
    t.rect(x,y,2,2 if y==8 else 1); t.rect(x,y if y==8 else 12,2,1,BA)
t.water(lambda i,j:j>=21-int(1.6*math.sin(i*.16)) );t.water(lambda i,j:j==22)
t.rect(18,19,2,4,BR);t.rect(33,19,2,3,BR)

for j in range(H):
    for i in range(W): t.sp[j][i]=int(5<=i<=34 and (4<=j<=7 or 13<=j<=16) and not 17<i<21)
t.lamps=[(10,10),(29,10),(19,5),(19,15),(2,6),(37,15)];t.trees=[(3,4),(3,14),(21,6),(21,14)];L.append((t,(19,11),4096,2200,160,[(36,2)],[(2,2)],"DIE BRETTERBUDE"))
# 4 HAMELN MUSS ES SEIN
t=Town(42);t.rect(1,1,38,2);t.rect(1,1,2,21);t.rect(37,1,2,21);t.rect(1,20,38,2);t.rect(12,1,2,21);t.rect(26,1,2,21);t.rect(1,8,38,2);t.rect(1,14,12,2);t.rect(27,14,12,2);t.rect(5,4,4,2);t.rect(6,6,2,2);t.rect(31,4,4,2);t.rect(32,6,2,2);t.rect(5,17,4,1);t.rect(6,18,2,2);t.rect(31,17,4,1);t.rect(32,18,2,2);t.rect(16,3,8,5)
t.water(lambda i,j:((i-19.5)/6.4)**2+((j-14.5)/4.6)**2<1 or (abs(i-19.5)<1.6 and j>14));t.rect(14,10,12,1);t.rect(14,19,12,1);t.water(lambda i,j:abs(i-19.5)<1.6 and j>14)
t.rect(14,14,4,1,BR);t.rect(22,14,4,1,BR);t.rect(18,20,4,2,BR);t.rect(12,13,3,3);t.rect(25,13,3,3)
for a in((6,6,2,1),(32,6,2,1),(6,18,2,1),(32,18,2,1),(16,8,1,2),(23,8,1,2)): t.rect(*a,BA)

for j in range(H):
    for i in range(13,27): t.sp[j][i]=0
t.lamps=[(20,4),(13,11),(26,11),(2,11),(37,11),(9,1),(30,1),(9,21),(30,21)];t.trees=[(14,3),(24,3),(3,3),(35,3)];t.big=[];L.append((t,(20,2),4096,2800,180,[(2,20),(38,2)],[(12,2),(38,20)],"HAMELN MUSS ES SEIN"))
def lz(d):
    o=bytearray();i=0;lit=bytearray();tab={}
    def fl():
        nonlocal lit
        while lit: n=min(128,len(lit));o.append(n-1);o.extend(lit[:n]);lit=lit[n:]
    while i<len(d):
        best=0;bp=0
        for p in reversed(tab.get(d[i:i+3],[])):
            n=3
            while i+n<len(d) and n<130 and d[p+n]==d[i+n]: n+=1
            if n>best: best,bp=n,p
            if n==130: break
        n=best if best>=4 else 0
        if n: fl();o.append(128|n-3);q=i-bp;o.extend((q&255,q>>8))
        else: lit.append(d[i]);n=1
        for k in range(n): tab.setdefault(d[i+k:i+k+3],[]).append(i+k)
        i+=n
    fl();return bytes(o)
def check(t,start,name):
    from collections import deque
    q=deque([start]);seen={start};wet=0
    while q:
        x,y=q.popleft()
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            c=(x+a,y+b)
            if 0<=c[0]<W and 0<=c[1]<H and c not in seen and t.t[c[1]][c[0]]!=HO:
                seen.add(c); 
                if t.t[c[1]][c[0]]==WA: wet+=1
                else: q.append(c)
    n=sum(1 for j in range(H) for i in range(W) if t.t[j][i]==ST);r=sum(1 for j in range(H) for i in range(W) if t.t[j][i]==ST and (i,j) in seen);assert t.t[start[1]][start[0]] in(ST,BR),name;assert r==n,(name,n,r)
    assert all(t.t[j][i] in(HO,WA,BR) for j in range(H) for i in range(W) if i in(0,39) or j in(0,22)),name
    return n
SPR=open('sprites.txt').read().split('\n') if __import__('os').path.exists('sprites.txt') else []
def sprites():
    out=[];cur=[]
    for l in SPR+['']:
        if l.startswith('#'): continue
        if l.strip()=='' :
            if cur: out.append(cur);cur=[]
        else: cur.append(l)
    b=bytearray()
    for s in out:
        s=[l.ljust(12,'.')[:12] for l in s]+['.'*12]*(21-len(s))
        for m in(0,1):                                               # rechts, links
            for l in s[:21]:
                v=0
                for c in(l[::-1] if m else l): v=v<<2|{'.':0,'k':1,'c':3,'s':2}[c]
                b+=v.to_bytes(3,'big')
            b.append(0)
    return bytes(b)
def gagsprites():
    R1='''
........................
........................
........................
........................
........................
........................
........................
........................
.................##.....
......#######...####....
....##########.#####....
#..####################.
.#.###################.#
..#####################.
...###################..
....################....
.....##..##...##.##.....
....##....##.##...##....
........................
........................
........................'''
    R2='''
........................
........................
........................
........................
........................
........................
........................
........................
.................##.....
......#######...####....
.#..##########.#####....
#..####################.
.#.###################.#
..#####################.
...###################..
....################....
......####.....###......
.......##.......##......
........................
........................
........................'''
    o=bytearray()
    for m in(0,1):
        for t in(R1,R2):
            for l in t.strip('\n').split('\n'): o+=int((l[::-1] if m else l).replace('.','0').replace('#','1'),2).to_bytes(3,'big')
            o.append(0)
    e=open('../../gfx/eyes.bin','rb').read()[:64]
    for dx,dy in((-2,3),(0,4),(2,3)):
        for y in range(21):
            v=int.from_bytes(e[y*3:y*3+3],'big');p=[v>>(22-2*x)&3 for x in range(12)]
            if 4<y<16: p=[c if c!=1 else 2 for c in p];
            for x in range(12):
                if p[x]==0: continue
                rim=math.hypot((x-5.5)*2,y-10)
                if rim<8.5: p[x]=2
                q=math.hypot((x-5.5-dx)*2,y-10-dy)
                if q<4.6: p[x]=1
                if y==8+dy and x==5+dx: p[x]=3
            w=0
            for c in p: w=w<<2|c
            o+=w.to_bytes(3,'big')
        o.append(0)
    return bytes(o)
if __name__=='__main__':
    open('gag.bin','wb').write(gagsprites())
    blob=b'';inc=''
    lev=[]
    for t,st,n,goal,sec,cats,guards,name in L:
        t.draw();free=check(t,st,name);c=lz(t.bytes());lev.append((len(blob),len(c)));blob+=c
        if '-v' in sys.argv: print(name,free,'Zellen',len(c),'Byte')
    open('town.bin','wb').write(blob)
    r=random.Random(5)
    def tab(n,v): return f'{n}:\n'+''.join(' .byte '+','.join(str(x&255) for x in v[i:i+32])+'\n' for i in range(0,len(v),32))
    A=[(0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1)]
    # Bewegungen m = Richtung | Variante*8. Varianten 0-15 gefuehrt, 16-31 streunend
    V=[(0,2),(0,1),(0,1),(0,1),(0,1),(0,1),(0,1),(1,1),(-1,1),(1,1),(-1,1),(0,2),(0,1),(0,1),(2,1),(-2,1)]+[(0,1)]*4+[(0,0)]*9+[(1,1),(-1,1),(0,1)]
    dx=[];dy=[];nd=[]
    for m in range(256):
        a,s=V[m>>3];q=(m+a)&7;dx.append(A[q][0]*s*8);dy.append(A[q][1]*s);nd.append(q)
    rnd=lambda f:[f() for _ in range(256)]
    inc+=tab('DX',dx)+tab('DY',dy)+tab('ND',nd)
    inc+=tab('RVG',[(i%16)<<3 for i in r.sample(range(256),256)])+tab('RVW',[(0 if 3<=i%16<13 else (16+i%16)<<3) for i in r.sample(range(256),256)])
    inc+=tab('POP',[bin(i).count('1') for i in range(256)])
    inc+=tab('SINE',[round(math.sin(i*math.pi/32)*64) for i in range(64)])
    # Zeilentabellen (Bildpunkte): Bitmap $A000, Zelltafeln Schritt 64, Zeile 0 = Rand
    yr=lambda y: (y>>3)+1 if y<192 else 0
    inc+=tab('BLO',[(min(y,199)>>3)*320&255 for y in range(256)])+tab('BHI',[0xa0+((min(y,199)>>3)*320>>8) for y in range(256)])
    inc+=tab('CLO',[(yr(y)&3)*64 for y in range(256)])+tab('CHI',[yr(y)>>2 for y in range(256)])
    inc+=tab('C8L',[i*8&255 for i in range(40)])+tab('C8H',[i*8>>8 for i in range(40)])
    aw=[]
    for j in range(-3,4):
        for i in range(-3,4): aw.append(0xff if i*i+j*j>10 else 0x90|(round((math.atan2(j,i)+math.pi/2)/(math.pi/4))&7 if (i or j) else 2))
    inc+=tab('AWAY',aw)+tab('BITM',[128>>(i>>3) for i in range(64)])+tab('NBIT',[255^(128>>(i>>3)) for i in range(64)])
    P=[]
    for i in range(96): P.append(round(16.3516*2**(i/12)*16777216/985248))
    inc+=tab('FLO',[p&255 for p in P])+tab('FHI',[p>>8 for p in P])
    inc+='LVN='+str(len(L))+'\n'
    inc+='LVA:'+''.join(f' .word town+{a}\n' for a,_ in lev)
    inc+='LVX: .byte '+','.join(str(s[1][0]*8+4&255) for s in L)+'\nLVXH: .byte '+','.join(str(s[1][0]*8+4>>8) for s in L)+'\nLVY: .byte '+','.join(str(s[1][1]*8+4) for s in L)+'\n'
    inc+='LVP: .byte '+','.join(str(s[2]//256) for s in L)+'\nLVGL: .byte '+','.join(str(s[3]&255) for s in L)+'\nLVGH: .byte '+','.join(str(s[3]>>8) for s in L)+'\nLVT: .byte '+','.join(str(round(s[4]*50/304)) for s in L)+'\n'
    # Gegner: 4 je Stadt: Art (0 keiner 1 Katze 2 Waechter), Zelle x,y
    e=[]
    for s in L:
        q=[(1,*p) for p in s[5]]+[(2,*p) for p in s[6]];q+=[(0,0,0)]*(4-len(q));e+=q
        for k,x,y in q: assert k==0 or s[0].t[y][x]==ST,(s[7],x,y)
    for k,n in enumerate(('LEK','LEX','LEY')): inc+=n+': .byte '+','.join(str(x[k]) for x in e)+'\n'
    for i,s in enumerate(L): inc+=f'LN{i}: .byte "{s[7]}",$ff\n'
    inc+='LNL: .byte '+','.join(f'<LN{i}' for i in range(len(L)))+'\nLNH: .byte '+','.join(f'>LN{i}' for i in range(len(L)))+'\n'
    open('data.inc','w').write(inc);open('sprites.bin','wb').write(sprites())
    if '-p' in sys.argv:
        from PIL import Image
        o=sys.argv[sys.argv.index('-p')+1];b=sprites();im=Image.new('RGB',(26*(len(b)//64),21),(40,40,40))
        for k in range(len(b)//64):
            for y in range(21):
                v=int.from_bytes(b[k*64+y*3:k*64+y*3+3],'big')
                for x in range(12):
                    c=v>>(22-2*x)&3
                    if c:
                        for q in(0,1): im.putpixel((k*26+x*2+q,y),PAL[(0,0,10,7)[c]])
        im.resize((im.width*3,63),0).save(o+'/spr.png');im=Image.new('RGB',(648,408))
        for k,s in enumerate(L):
            t=s[0]
            for y in range(H*8):
                for x in range(320): im.putpixel((x+k%2*328,y+k//2*208),PAL[(t.fg if t.px[y][x] else t.bg)[y>>3][x>>3]])
        im.resize((1296,816),0).save(o+'/towns.png')
