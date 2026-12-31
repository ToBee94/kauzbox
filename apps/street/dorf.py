"""KAUZHAUSEN: erfundene Kleinstadt fuer die Fahrt ohne Server"""
import math,random
from karte import Karte
def dorf():
    R=random.Random(1985);k=Karte();S=[
     ([(-330,0),(-120,0),(60,8),(330,8)],3.6,'HAUPTSTRASSE'),([(-120,-260),(-120,250)],2.8,'EULENWEG'),([(60,8),(70,130),(40,250)],2.8,'UHUGASSE'),
     ([(-120,120),(-20,130),(70,130)],2.6,'MOTTENSTIEG'),([(60,8),(55,-120),(80,-250)],2.8,'NACHTFALTERALLEE'),([(-120,-120),(-30,-125),(55,-120),(200,-110)],2.6,'AM KAUZBAU'),
     ([(200,8),(200,-110)],2.6,'DISKETTENWEG'),([(200,8),(210,140),(70,130)],2.6,'JOYSTICKRING'),([(-120,120),(-250,125),(-260,0)],2.6,'KASSETTENGASSE'),([(-120,-120),(-260,-110),(-260,0)],2.6,'FEDERWEG')]
    occ=[];segs=[]
    for p,w,n in S:
        k.strasse(p,w,n,1);segs+=[(a,b,w) for a,b in zip(p,p[1:])]
    def dseg(x,y):
        m=1e9
        for (a,b),(c,d),w in segs:
            L=(c-a)**2+(d-b)**2;t=max(0,min(1,((x-a)*(c-a)+(y-b)*(d-b))/L));m=min(m,math.hypot(x-a-t*(c-a),y-b-t*(d-b))-w)
        return m
    def frei(x,y,r): return all(math.hypot(x-a,y-b)>r+q for a,b,q in occ)
    ids=[]
    k.box(-85,28,0,16,9,7,5,1,3,3);k.box(-98,28,0,6,6,22,7,1,3,0);occ+=[(-85,28,11),(-98,28,5)]          # Kirche
    k.box(105,-35,0,46,13,7,0,0,2,9);occ+=[(105,-35,26)]                                                     # Schule
    k.box(20,-32,.05,20,16,13,0,0,6,5);occ+=[(20,-32,13)]                                                    # Wohnblock
    for (a,b),(c,d),w in segs:
        L=math.hypot(c-a,d-b);ux,uy=(c-a)/L,(d-b)/L;ang=math.atan2(uy,ux)
        for side in(1,-1):
            t=9+R.random()*6
            while t<L-6:
                l=R.choice([9,10,11,13]);wd=R.choice([7.5,8,9]);off=w+4.5+wd/2+R.random()*3;x=a+ux*t-uy*side*off;y=b+uy*t+ux*side*off
                giebel=R.random()<.35;aa=ang+(math.pi/2 if giebel else 0)
                if dseg(x,y)>wd/2+1.8 and frei(x,y,6.2) and abs(x)<235 and -150<y<150:
                    h=R.choice([3.2,3.2,5.6,5.8]);ids.append((k.box(x,y,aa,l,wd,h,R.choice([2.6,3,3.6]),1,R.choice([2,2,3,4,5,6]),R.randrange(256)),x,y));occ.append((x,y,6))
                t+=l+7+R.random()*8
        for i in range(int(L/30)):
            t=15+i*30;s=1 if i&1 else -1;x=a+ux*t-uy*s*(w+1.9);y=b+uy*t+ux*s*(w+1.9)
            if dseg(x,y)>1: k.punkt(x,y,1,0,R.randrange(8,250))
            x=a+ux*(t+12)-uy*-s*(w+2.6);y=b+uy*(t+12)+ux*-s*(w+2.6)
            if dseg(x,y)>1.8 and R.random()<.6 and all(math.hypot(x-p,y-q)>7.5 for p,q,_ in occ): k.punkt(x,y,R.choice([0,3]),0,0)
    for i in range(40):
        x,y=R.uniform(-300,300),R.uniform(-240,240)
        if dseg(x,y)>9 and frei(x,y,4): k.punkt(x,y,R.choice([0,3]))
    for x,y,n in[(-114,6,'EULENWEG'),(-126,-6,'HAUPTSTRASSE'),(66,14,'UHUGASSE'),(66,2,'HAUPTSTRASSE'),(53,2,'NACHTFALTERALLEE'),(-114,126,'MOTTENSTIEG'),(-114,-114,'AM KAUZBAU'),(-126,-126,'FEDERWEG'),(194,14,'HAUPTSTRASSE'),(206,2,'DISKETTENWEG'),(206,14,'JOYSTICKRING'),(-126,126,'KASSETTENGASSE'),(-254,6,'HAUPTSTRASSE'),(64,124,'UHUGASSE'),(61,-114,'AM KAUZBAU')]: k.punkt(x,y,2,k.name(n))
    near=[i for i,x,y in ids if math.hypot(x+60,y)<250];ziele=R.sample(near,10)
    return k.pack('KAUZHAUSEN',(-205,-1.6),90,ziele),k,ids
if __name__=='__main__':
    b,k,ids=dorf();print(len(b),'Byte',k.nb,'Haeuser',len(k.f),'Felder');open('build/dorf.bin','wb').write(b)
