#!/usr/bin/env python3
"""python3 tools/build.py [programm ...]  ->  dist/<programm>.prg und dist/<programm>.lbl
Quelle: apps/<programm>/<programm>.s, davor optional apps/<programm>/gen.py (erzeugt Daten). Weite Spruenge: jeq jne jcc jcs jmi jpl (.macpack longbranch ist aktiv)."""
import subprocess,sys,os,re,concurrent.futures as cf
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));B=R+'/build'
def run(c,cwd=R): r=subprocess.run(c,cwd=cwd,capture_output=True,text=True);return r.returncode,r.stdout+r.stderr
def asm(src,obj):
    d=os.path.dirname(src);rel=os.path.relpath(src,R);os.makedirs(os.path.dirname(obj),exist_ok=True)
    rc,o=run(['ca65','-g','-I',R+'/kernel','-I',d,'--bin-include-dir',R+'/kernel','--bin-include-dir',d,'-l',obj[:-1]+'lst','-o',obj,src])
    if rc: sys.exit(f'{rel}:\n{o[:4000]}')
    elif o.strip(): print(o[:1500])
def app(a):
    d=f'{R}/apps/{a}'
    if os.path.exists(d+'/gen.py'):
        rc,o=run([sys.executable,'gen.py'],d)
        if rc: return f'{a}: gen.py\n{o[-3000:]}'
    try: asm(f'{d}/{a}.s',f'{B}/{a}/{a}.o')
    except SystemExit as e: return str(e)
    p=f'{R}/dist/{a}.prg'
    rc,o=run(['ld65','-C',R+'/kernel/kauz.cfg','-o',p,'-Ln',f'{R}/dist/{a}.lbl','-m',f'{B}/{a}/{a}.map',*[f'{B}/k/{k}.o' for k in('boot','kernel','intro')],f'{B}/{a}/{a}.o'])
    if rc: return f'{a}: ld65\n{o[:4000]}'
    m=open(f'{B}/{a}/{a}.map').read();g=lambda s:next((int(x,16) for x in re.findall(rf'^{s} +[0-9A-F]+ +([0-9A-F]+)',m,re.M)),0)
    main=max([g(s) for s in('STUB','CODE','RODATA','DATA','PAGED')]);print(f"{a}: {os.path.getsize(p)} Byte, MAIN bis ${main:04X} von $7FFF, INTRO bis ${g('INTRO'):04X} von $AFFF, Kern bis ${g('KBSS'):04X}")
if __name__=='__main__':
    os.makedirs(R+'/dist',exist_ok=True)
    new=max(os.path.getmtime(f'{R}/{d}/{f}') for d in('kernel','gfx') for f in os.listdir(f'{R}/{d}'))
    for k in('boot','kernel','intro'):
        o=f'{B}/k/{k}.o'
        if not os.path.exists(o) or os.path.getmtime(o)<new: asm(f'{R}/kernel/{k}.s',f'{B}/k/{k}.{os.getpid()}.o');os.replace(f'{B}/k/{k}.{os.getpid()}.o',o)
    L=sys.argv[1:] or sorted(a for a in os.listdir(R+'/apps') if a!='test' and os.path.exists(f'{R}/apps/{a}/{a}.s'))
    with cf.ThreadPoolExecutor(4) as ex: E=[e for e in ex.map(app,L) if e]
    if E: sys.exit('\n'.join(E))
