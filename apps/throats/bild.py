"""SIX THROATS: zwei Eulen auf einem Ast als mehrfarbiges Bitmap (Zeilen 0-12), Schnabel- und Augen-Sprites. Ohne fremde Pakete."""
import math
H=104
def leer():return [[0]*160 for _ in range(H)]
def owl(b,cx,fl,C):                      # cx in Hires-Punkten; fl = 1 schaut nach rechts
    koerper,feder,scheibe,ring,bauch=C
    for y in range(8,H-6):
        for m in range(160):
            x=m*2+1-cx;d=None
            r=(x/47)**2+((y-62)/42)**2                     # Koerper
            if r<1 and y<97:
                d=koerper
                if (abs(x)>30 or y>74) and (int(y+abs((x%12)-6)*.8)%8)<2:d=feder
                if abs(x)>38-(y-60)*.1 and y>58:d=feder if (y+int(abs(x)))%7<3 else koerper
            k=(x/42)**2+((y-38)/26)**2                     # Kopf
            if k<1:d=koerper
            for s in(-1,1):                                 # Federohren
                ex=x*s
                if 14<ex<40 and y<30 and y>10+(38-ex)*.75 and ex<44-(y-8)*.1:d=koerper if ex<33 else feder
            for s in(-1,1):                                 # Gesichtsscheiben
                q=((x-s*18)/20.5)**2+((y-41)/20)**2
                if q<1:
                    d=scheibe
                    if q>.80:d=feder
                    elif q<.72 and int(math.degrees(math.atan2(y-41,x-s*18))/15)%2==0 and q>.5:d=feder
                e=math.hypot(x-s*18,y-40)
                if e<13:d=ring
            if abs(x)<26 and 70<y<96 and r<.85 and (y%7<4) and (abs(x)+(y//7%2)*6)%12<6:d=bauch
            if d is not None:b[y][m]=d
    for s in(-1,1):                                         # Krallen
        for t in(-1,0,1):
            for y in range(94,100):
                m=(cx+s*16+t*6)//2;b[y][m]=8
def bild():
    b=leer()
    for m in range(160):                                    # Ast
        for y in range(95,103):
            w=math.sin(m*.13)*1.2;
            if 96+w<=y<=101+w*.6:b[y][m]=9 if y>97+w else 8
    for (mx,my,ang) in((74,94,-.9),(88,94,-1.9)):              # Zweige mit Blaettern
        for t in range(16):
            x=int(mx+math.cos(ang)*t*.5);y=int(my+math.sin(ang)*t)
            if 0<=y<H:b[y][x]=9
            if t in(8,13):
                for dy in range(-2,3):
                    for dx in range(-1,3):
                        if abs(dy)+abs(dx-1)<3:b[max(0,min(H-1,y+dy))][x+dx]=5
    owl(b,58,1,(9,8,10,7,15));owl(b,262,0,(11,12,14,7,15))
    for i,(x,y) in enumerate(((8,14),(150,22),(62,52),(98,60),(66,78),(94,40),(4,60),(155,66),(75,64),(110,12),(48,10))):   # Sterne
        if b[y][x]==0:b[y][x]=1 if i%2 else 15
    return b
def wandeln(b):
    bm=[];sc=[];co=[]
    NAH={7:1,1:15,15:1,10:8,8:10,14:12,12:14,9:8,11:12,5:9}
    for r in range(H//8):
        for c in range(40):
            z=[b[r*8+y][c*4+x] for y in range(8) for x in range(4)];cnt={}
            for v in z:
                if v:cnt[v]=cnt.get(v,0)+1
            f=sorted(cnt,key=lambda k:-cnt[k])[:3];rest=[k for k in cnt if k not in f]
            while len(f)<3:f.append(0)
            mp={0:0};mp.update({k:i+1 for i,k in enumerate(f) if k})
            for k in rest:mp[k]=mp.get(NAH.get(k,0),1)
            for y in range(8):bm.append(sum(mp[z[y*4+x]]<<(6-2*x) for x in range(4)))
            sc.append(f[0]<<4|f[1]);co.append(f[2])
    return bytes(bm),bytes(sc),bytes(co)
def schnabel(auf,breit):                 # 12 x 21 Mehrfarbpunkte (doppelt gross): 01 dunkel(Rachen rot) 10 Schnabel 11 Zunge/Glanz
    g=[[0]*12 for _ in range(21)];h=auf;w=breit
    for y in range(21):
        for x in range(12):
            d=abs(x-5.5)
            if y<6 and d<=1+w*(1-abs(y-5)/6.5)*.95:g[y][x]=2          # Oberschnabel
            if y==6 and d<=w*.9:g[y][x]=2
            if 7<=y<7+h and d<=w*(1-((y-7)/(h+3))**2):g[y][x]=1        # Rachen
            if h>3 and 7+h*.55<=y<7+h and d<=w*.45:g[y][x]=3            # Zunge
            if 7+h<=y<7+h+3 and d<=w*.8*(1-(y-7-h)/3.4):g[y][x]=2       # Unterschnabel
    if g[2][5]:g[2][5]=3
    return g
def spr_mc(g):return bytes(sum(g[y][c*4+x]<<(6-2*x) for x in range(4)) for y in range(21) for c in range(3))+b'\0'
def auge(art):                           # 24 x 21 einfarbig
    o=[]
    for y in range(21):
        v=0
        for x in range(24):
            dx=x-11.5;dy=(y-10);p=0
            if art<3:
                ox={0:0,1:-2.5,2:2.5}[art];e=math.hypot(dx-ox,dy);p=e<6.6 and not(math.hypot(dx-ox+2.5,dy+2.5)<1.9)
            else:p=math.hypot(dx,dy*1.05)<11.8 and not(abs(dy-3-(-(dx/6)**2*1.0)*1)<1.2)   # zu: Lid mit Strich
            v=v<<1|(1 if p else 0)
        o+=[v>>16,v>>8&255,v&255]
    return bytes(o)+b'\0'
AUF=(0,2,4,7,10);BREIT=(2.2,3.6,5.2)     # Schnabelformen: Oeffnung x Breite
def sprites():return b''.join(spr_mc(schnabel(a,w)) for a in AUF for w in BREIT)+b''.join(auge(i) for i in range(4))
if __name__=='__main__':
    from PIL import Image
    P=[(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)]
    b=bild();im=Image.new('RGB',(320,H));[im.putpixel((m*2+k,y),P[b[y][m]]) for y in range(H) for m in range(160) for k in(0,1)]
    s=Image.new('RGB',(15*50,100))
    for i,(a,w) in enumerate((a,w) for a in AUF for w in BREIT):
        g=schnabel(a,w);[s.putpixel((i*50+x*4+k,y*2+l),{0:(40,40,60),1:P[2],2:P[8],3:P[10]}[g[y][x]]) for y in range(21) for x in range(12) for k in range(4) for l in(0,1)]
    for i in range(4):
        z=auge(i);[s.putpixel((i*50+x*2+k,50+y*2+l),P[0] if z[y*3+x//8]>>(7-x%8)&1 else P[7]) for y in range(21) for x in range(24) for k in(0,1) for l in(0,1)]
    o=Image.new('RGB',(960,H*3+110));o.paste(im.resize((960,H*3),0),(0,0));o.paste(s,(0,H*3+5));import sys;o.save(sys.argv[1])
