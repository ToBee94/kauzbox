#!/usr/bin/env python3
"""python3 tools/shot.py out.png prg FRAMES f1,f2,... [weitere Emulator-Optionen]  ->  Kontaktbogen (4 Spalten)"""
import sys,subprocess,tempfile,glob,re,os
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out,prg,n,fr=sys.argv[1:5];d=tempfile.mkdtemp()
r=subprocess.run([R+'/emu/u64',prg,n,'-s',fr,'-o',d+'/s','-c64u',*sys.argv[5:]],capture_output=True,text=True);print((r.stdout+r.stderr)[-3000:],'exit',r.returncode)
I=[Image.open(f) for f in sorted(glob.glob(d+'/*.ppm'),key=lambda p:int(re.findall(r'_(\d+)\.',p)[-1]))]
if I:
    c=min(4,len(I));w,h=I[0].size;o=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
    for i,x in enumerate(I):o.paste(x,(i%c*w,i//c*h))
    o.save(out)
