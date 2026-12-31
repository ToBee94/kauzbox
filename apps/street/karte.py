"""Kartenformat von HOME STREET '85 (gleich in server/apps/street.js). Einheit 2,5 cm, x nach Osten, y nach Norden, Gitter 32x32 Felder zu 1024 (25,6 m), Mitte = 0,0
Kopf 64: 'KS' 1 Namen Feldzahl(2) Startx(2) y(2) Winkel(2) Ort(24) Flaggen Haeuser(2) Ziele Ziel-Nummern(20) 0..
Namen je 18 Zeichen; je Feld: x y Laenge(2) Haeuser Strassen Punkte 0, dann 24 Byte je Haus, 16 je Strassenstueck, 8 je Punkt"""
import math,struct
U=40
def enc(s,n):
    s=s.upper().replace('ß','SS');m={'Ä':59,'Ö':60,'Ü':61,'É':6};b=[m.get(c,ord(c)-32) for c in s if c in m or 32<=ord(c)<96][:n];return bytes(b+[0]*(n-len(b)))
s8=lambda v:max(-127,min(127,round(v)))&255
class Karte:
    def __init__(s): s.f={};s.names=[];s.nb=0;s.ids=[]
    def cell(s,x,y):
        k=(int(x*U)>>10)+16,(int(y*U)>>10)+16
        if not(0<=k[0]<32 and 0<=k[1]<32): return None
        return s.f.setdefault(k,([],[],[]))
    def name(s,n):
        if n not in s.names: s.names.append(n)
        return s.names.index(n)
    def haus(s,pts,h,rh=0,typ=0,mat=2,seed=0):
        cx=sum(p[0] for p in pts)/len(pts);cy=sum(p[1] for p in pts)/len(pts);c=s.cell(cx,cy)
        if c is None: return
        a=sum(pts[i-1][0]*pts[i][1]-pts[i][0]*pts[i-1][1] for i in range(len(pts)))
        if a<0: pts=pts[::-1]
        r=b''.join(bytes([s8((x-cx)*U/16),s8((y-cy)*U/16)]) for x,y in pts)
        c[0].append(struct.pack('<hhBBBBBBH',round(cx*U),round(cy*U),len(pts),min(125,round(h*5)),round(rh*5),typ,mat,seed&255,s.nb)+r+bytes(12-len(r)));s.nb+=1
        s.ids.append((cx,cy,s.nb-1));return s.nb-1
    def box(s,cx,cy,ang,L,W,h,rh=0,typ=1,mat=2,seed=0):
        c,d=math.cos(ang),math.sin(ang);return s.haus([(cx+u*L/2*c-v*W/2*d,cy+u*L/2*d+v*W/2*c) for u,v in((-1,-1),(1,-1),(1,1),(-1,1))],h,rh,typ,mat,seed)
    def strasse(s,pts,hw,name,geh=1):
        n=s.name(name)
        for (x0,y0),(x1,y1) in zip(pts,pts[1:]):
            L=math.hypot(x1-x0,y1-y0);k=max(1,math.ceil(L/36));ux,uy=(x1-x0)/L,(y1-y0)/L
            for i in range(k):
                a=(x0+(x1-x0)*i/k,y0+(y1-y0)*i/k);b=(x0+(x1-x0)*(i+1)/k,y0+(y1-y0)*(i+1)/k);c=s.cell((a[0]+b[0])/2,(a[1]+b[1])/2)
                if c: c[1].append(struct.pack('<hhhh',*(round(v*U) for v in a+b))+bytes([s8(ux*127),s8(uy*127),round(hw*10),geh,n,0,0,0]))
    def punkt(s,x,y,typ,par=0,ph=0):
        c=s.cell(x,y)
        if c: c[2].append(struct.pack('<hhBBBB',round(x*U),round(y*U),typ,par,ph,0))
    def pack(s,ort,start,ang,ziele,osm=0):
        z=(ziele+[0xffff]*10)[:10];h=b'KS\1'+bytes([len(s.names)])+struct.pack('<HhhH',len(s.f),round(start[0]*U),round(start[1]*U),round(ang/360*65536)&65535)+enc(ort,24)+bytes([osm])+struct.pack('<HB',s.nb,min(10,len(ziele)))+struct.pack('<10H',*z);h+=bytes(64-len(h))
        o=h+b''.join(enc(n,18) for n in s.names)
        for (x,y),(b,g,p) in sorted(s.f.items()):
            b,g,p=b[:12],g[:12],p[:12];d=b''.join(b+g+p);o+=struct.pack('<BBHBBBB',x,y,len(d),len(b),len(g),len(p),0)+d
        return o
