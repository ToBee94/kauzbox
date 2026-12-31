#!/usr/bin/env python3
"""SIX THROATS: Bild, Sprites, Rechentafeln und die eingebauten Texte. Nur Standardbibliothek."""
import math,sys
sys.dont_write_bytecode=True
import bild,laute
CLK=985248
def db(n,v,w=16):
    v=[int(x)&255 for x in v];return f'{n}:\n'+''.join(' .byte '+','.join(map(str,v[i:i+w]))+'\n' for i in range(0,len(v),w))
def lohi(n,v):return db(n+'l',[int(x)&255 for x in v])+db(n+'h',[int(x)>>8&255 for x in v])
sid=lambda hz:max(0,min(65535,round(max(120,hz)*16777216/CLK)))
f1=lambda f:f-.2*max(0,800-f)          # tiefe Formanten klingen im SID zu hoch: ausgleichen
f2=lambda f:f-.1*max(0,2100-f)
if __name__=='__main__':
    a,b,c=bild.wandeln(bild.bild());open('bild.bin','wb').write(a);open('farbe.bin','wb').write(b+c);open('spr.bin','wb').write(bild.sprites())
    o='; erzeugt von gen.py, jede Tafel beginnt auf einer Seite\n'
    q=[x*x//4 for x in range(512)];r=[(x-255)**2//4 for x in range(512)]
    o+=db('sql',[x&255 for x in q])+db('sqh',[x>>8 for x in q])+db('srl',[x&255 for x in r])+db('srh',[x>>8 for x in r])
    o+=lohi('dp',[x*x for x in range(256)])+lohi('dn',[min(65535,(256-x)**2) for x in range(256)])
    o+=db('cm',[min(255,round(abs(math.cos(math.pi*i/256))*255)) for i in range(256)])
    o+=db('lg',[0]+[min(255,round(32*math.log2(v))) for v in range(1,256)])
    o+=lohi('gt',[max(16,round(i/255*2300)) for i in range(256)])
    o+=lohi('fa',[sid(f1(i*4)) for i in range(256)])+lohi('fb',[sid(f2(i*12)) for i in range(256)])+lohi('fc',[sid(i*16) for i in range(256)])
    o+=db('atab',[round(255*2**(-2*i/64*.6)) for i in range(256)])
    o+=db('ltab',[round(15*2**(-2*i/64*.7)) for i in range(256)])
    open('pag.inc','w').write(o)
    o='; erzeugt von gen.py\n'
    o+=db('win',[round(255*(.54-.46*math.cos(2*math.pi*(n+.5)/240))) for n in range(240)])
    o+=db('gam',[round(256*(1.02**k-1)) for k in range(11)])
    o+=db('de',[round(32/3.0103*18*math.log10(max((i+.5)*31.25,250)/250)) for i in range(128)])
    o+=lohi('pet',[min(65535,round(CLK/(440*2**((m-69)/12)))) for m in range(20,102)])      # Periode ab MIDI 20
    o+=lohi('pit',[round(256*(69+12*math.log2(128000/(280+8*i)/440))) for i in range(212)])  # Verschiebung 280+8i (1/32 bei 4 kHz) -> Halbton*256
    o+=db('sine',[round(80*math.sin(2*math.pi*i/64)) for i in range(64)])
    P=[('ph0',laute.AEIOU),('ph1',laute.KAUZ),('ph2',laute.LIED)]
    for n,t in P:
        fr,m=laute.folge(t);o+=db(n,[x for f in fr for x in f],8)+f'{n}n={len(fr)}\n{n}m:\n'
        for p,w in m:o+=f' .word {p}\n .byte "{w}"'+',0'*(6-len(w))+'\n'
        o+=' .word $ffff\n';assert len(m)<31
    open('tab.inc','w').write(o)
