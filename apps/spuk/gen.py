#!/usr/bin/env python3
"""38911: eigene 8x8-Schrift (selbst gezeichnet, Staemme 7 Punkte breit), Tabellen, Handy-Texte -> data.inc, font8.bin"""
import math
G={
' ':'0000000000000000','!':'1818181818001800','"':'6C6C480000000000','#':'','%':'C6CC183066C60000',"'":'1818300000000000','(':'0C18303030180C00',')':'30180C0C0C183000','*':'006C38FE386C0000','+':'0018187E18180000',',':'0000000000181830','-':'000000FE00000000','.':'0000000000181800','/':'060C183060C08000',
'0':'7CC6CEDEF6E67C00','1':'183878181818FE00','2':'7CC6061C70C0FE00','3':'FE0C183C06C67C00','4':'0C1C3C6CFE0C0C00','5':'FEC0FC0606C67C00','6':'3C60C0FCC6C67C00','7':'FE060C1830303000','8':'7CC6C67CC6C67C00','9':'7CC6C67E060C7800',':':'0018180018180000',';':'0018180018183000','<':'','=':'0000FE00FE000000','>':'','?':'7CC60C1818001800','@':'',
'A':'386CC6C6FEC6C600','B':'FCC6C6FCC6C6FC00','C':'7CC6C0C0C0C67C00','D':'F8CCC6C6C6CCF800','E':'FEC0C0F8C0C0FE00','F':'FEC0C0F8C0C0C000','G':'7CC6C0CEC6C67E00','H':'C6C6C6FEC6C6C600','I':'7E1818181818 7E00'.replace(' ',''),'J':'1E06060606C67C00','K':'C6CCD8F0D8CCC600','L':'C0C0C0C0C0C0FE00','M':'C6EEFED6C6C6C600','N':'C6E6F6DECEC6C600','O':'7CC6C6C6C6C67C00','P':'FCC6C6FCC0C0C000','Q':'7CC6C6C6D6CC7600','R':'FCC6C6FCD8CCC600','S':'7CC6C07C06C67C00','T':'FE1818181818 1800'.replace(' ',''),'U':'C6C6C6C6C6C67C00','V':'C6C6C6C66C381000','W':'C6C6C6D6FEEEC600','X':'C6C66C386CC6C600','Y':'C6C66C3818181800','Z':'FE060C183060FE00',
'[':'C6007CC6FEC6C600','\\':'C6007CC6C6C67C00',']':'C600C6C6C6C67C00','&':'','^':'0606CC78300000 00'.replace(' ',''),'_':'FFFFFFFFFFFFFFFF'}
F=open('../../gfx/font.bin','rb').read()
o=bytearray()
for i in range(128):
    c=chr(32+i) if i<64 else None
    h=G.get(c,'') if c else ''
    o+=bytes.fromhex(h) if h else F[i*8:i*8+8]
# eigene Zeichen fuer die Wohnung
X={96:'FF00FF00FF00FF00'}
o[60*8:61*8]=bytes.fromhex('0C183060 30180C00'.replace(' ',''));o[62*8:63*8]=bytes.fromhex('6030180C18306000');o[28*8:29*8]=o[60*8:61*8];o[30*8:31*8]=o[62*8:63*8]
o[3*8:4*8]=bytes.fromhex('6C6CFE6CFE6C6C00')
o[60*8:61*8]=F[60*8:61*8];o[62*8:63*8]=F[62*8:63*8]
o[60*8:61*8]=bytes.fromhex('C6007CC6C6C67C00');o[62*8:63*8]=bytes.fromhex('00183C7E18181800')
# kleiner: nur 128 Zeichen, die Umkehrung rechnet das Programm
open('font8.bin','wb').write(o)
def bt(l): 
    l=list(l);return ''.join(' .byte '+','.join(str(x) for x in l[i:i+32])+'\n' for i in range(0,len(l),32))
s='; erzeugt von gen.py\n.segment "PAGED"\n'
# 1/cos fuer einen Viertelkreis (256 Schritte), 8.8, begrenzt
ic=[min(0x7fff,round(256/max(1e-6,math.sin((i+.5)/256*math.pi/2)))) for i in range(256)]     # Index = Winkel ab der Achse, an der der Wert 0 ist
s+='icl:'+bt(v&255 for v in ic)+'ich:'+bt(v>>8 for v in ic)
# Logarithmen: Hoehe (halbe Bytes), Entfernung (1/16 Feld), Potenz. 32 Schritte je Oktave
lg=[0]+[min(255,round(32*math.log2(i))) for i in range(1,256)]
KP=88                                       # Punkte je Einheit (ein Feld = 32 halbe Bytes) bei Entfernung 1
ld=[]
for i in range(256):
    d=max(i,2)/16;v=KP/32/d                 # Punkte je halbem Byte
    ld.append(max(0,min(255,round(32*math.log2(v))+160)))
s+='lgt:'+bt(lg)+'ldt:'+bt(ld)
s+='ext:'+bt(min(255,int(2**((i-160)/32)+.5)) for i in range(256))+bt(min(255,int(2**((i+256-160)/32)+.5)) for i in range(256))
s+='sintab:'+bt(round(127*math.sin(i/256*2*math.pi))&255 for i in range(256))       # 256 Winkel
import random
random.seed(38911);st=[0]*256
for k in range(70): st[random.randrange(256)]=random.randrange(2,40)
s+='stars:'+bt(st)
s+='.segment "RODATA"\n'
# Spalten: Winkelversatz (1024 je Kreis) und cos
phi=[math.atan(((c+.5)/40-1)*.66) for c in range(80)]
off=[round(p/(2*math.pi)*1024) for p in phi]
s+='phl:'+bt(v&255 for v in off)+'phh:'+bt((v>>8)&255 for v in off)+'phc:'+bt(min(255,round(256*math.cos(p))) for p in phi)
fr=[int(65.406*2**(n/12)*16777216/985248+.5) for n in range(48)]
s+='nfl:'+bt(f&255 for f in fr)+'nfh:'+bt(f>>8 for f in fr)
open('data.inc','w').write(s)
