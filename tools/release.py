#!/usr/bin/env python3
"""python3 tools/release.py [adresse]  ->  c64/<programm>.prg + .cfg, mit eingetragener Serveradresse (wie server.js beim Herunterladen)."""
import sys,os,glob
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));H=(sys.argv[1] if len(sys.argv)>1 else 'c64.fuewa.systems').encode('ascii')
if not 0<len(H)<48: sys.exit('Adresse zu lang')
os.makedirs(R+'/c64',exist_ok=True);m=bytes(ord(c)-32 for c in 'KAUZHOST:');cfg=open(R+'/tools/kauz.cfg.txt','rb').read()
for f in sorted(glob.glob(R+'/dist/*.prg')):
    a=os.path.basename(f)[:-4]
    if a=='test': continue
    b=bytearray(open(f,'rb').read())
    if b.count(m)!=1: sys.exit(a+': Stelle fuer die Adresse nicht gefunden')
    i=b.find(m)+9;b[i:i+48]=H.ljust(48,b'\0');open(f'{R}/c64/{a}.prg','wb').write(b);open(f'{R}/c64/{a}.cfg','wb').write(cfg);print(a)
