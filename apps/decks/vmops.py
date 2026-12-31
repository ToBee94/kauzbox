"""Erzeugt vmops.inc: ein Stueck Code je Befehl des virtuellen 6502 und die beiden Sprungtafeln"""
def gen():
    O={};o=[]
    def F(): return ['FETCH']
    def ea(m):                                       # -> eal, X = Seite des Gastes
        return {'abs':['FETCH','sta eal','FETCH','tax'],
          'abx':['FETCH','clc','adc gx','sta eal','FETCH','adc #0','tax'],'aby':['FETCH','clc','adc gy','sta eal','FETCH','adc #0','tax'],
          'iny':['FETCH','tax','lda gzp,x','clc','adc gy','sta eal','inx','lda gzp,x','adc #0','tax'],'inx':['jsr e_inx']}[m]
    def rd(m):                                       # -> A = Wert
        if m=='imm': return F()
        if m=='zp': return ['FETCH','tax','lda gzp,x']
        if m=='zpx': return ['FETCH','clc','adc gx','tax','lda gzp,x']
        if m=='zpy': return ['FETCH','clc','adc gy','tax','lda gzp,x']
        return ea(m)+['LOADP']
    def wr(m,v):
        if m=='zp': return ['FETCH','tax','lda '+v,'sta gzp,x','jmp next']
        if m in('zpx','zpy'): return ['FETCH','clc','adc g'+m[2],'tax','lda '+v,'sta gzp,x','jmp next']
        return ea(m)+['STORE '+v]
    def d(c,l): assert c not in O,hex(c);O[c]=l
    G=dict(zip(['inx','zp','imm','abs','iny','zpx','aby','abx'],[1,5,9,13,17,21,25,29]))
    NZ=lambda r:['sta '+r,'sta gn','sta gz','jmp next']
    for m,b in G.items():
        d(0xA0+b,rd(m)+NZ('ga'))
        for k,n in((0x00,'ora'),(0x20,'and'),(0x40,'eor')): d(k+b,rd(m)+[n+' ga']+NZ('ga'))
        d(0x60+b,rd(m)+['jmp doadc']);d(0xE0+b,rd(m)+['jmp dosbc']);d(0xC0+b,rd(m)+['ldy ga','jmp docmp'])
        if m!='imm': d(0x80+b,wr(m,'ga'))
    for m,c in(('imm',0xA2),('zp',0xA6),('zpy',0xB6),('abs',0xAE),('aby',0xBE)): d(c,rd(m)+NZ('gx'))
    for m,c in(('imm',0xA0),('zp',0xA4),('zpx',0xB4),('abs',0xAC),('abx',0xBC)): d(c,rd(m)+NZ('gy'))
    for m,c in(('zp',0x86),('zpy',0x96),('abs',0x8E)): d(c,wr(m,'gx'))
    for m,c in(('zp',0x84),('zpx',0x94),('abs',0x8C)): d(c,wr(m,'gy'))
    for r,cs in(('gx',(0xE0,0xE4,0xEC)),('gy',(0xC0,0xC4,0xCC))):
        for m,c in zip(('imm','zp','abs'),cs): d(c,rd(m)+['ldy '+r,'jmp docmp'])
    d(0x24,rd('zp')+['jmp dobit']);d(0x2C,rd('abs')+['jmp dobit'])
    # Lesen-Aendern-Schreiben
    def rmw(n): return {'asl':['asl','rol gc'],'lsr':['lsr','rol gc'],'rol':['tay','lda gc','lsr','tya','rol','rol gc'],'ror':['tay','lda gc','lsr','tya','ror','rol gc'],'inc':['clc','adc #1'],'dec':['sec','sbc #1']}[n]
    for n,b in(('asl',0),('rol',0x20),('lsr',0x40),('ror',0x60),('dec',0xC0),('inc',0xE0)):
        d(b+6,['FETCH','tax','lda gzp,x']+rmw(n)+['sta gzp,x','sta gn','sta gz','jmp next'])
        for m,k in(('zpx',0x16),('abs',0x0E),('abx',0x1E)): d(b+k,['jsr r_'+m]+rmw(n)+['jmp wnz'])
        if n not in('inc','dec'): d(b+0x0A,['lda ga']+rmw(n)+NZ('ga'))
    for c,a,b in((0xAA,'ga','gx'),(0xA8,'ga','gy'),(0x8A,'gx','ga'),(0x98,'gy','ga'),(0xBA,'gsp','gx')): d(c,['lda '+a]+NZ(b))
    d(0x9A,['lda gx','sta gsp','jmp next'])
    for c,r,i in((0xE8,'gx','inc'),(0xC8,'gy','inc'),(0xCA,'gx','dec'),(0x88,'gy','dec')): d(c,[i+' '+r,'lda '+r,'sta gn','sta gz','jmp next'])
    for c,v,t in((0x90,'lda gc\n lsr','bcc'),(0xB0,'lda gc\n lsr','bcs'),(0xD0,'ldx gz','bne'),(0xF0,'ldx gz','beq'),(0x10,'ldx gn','bpl'),(0x30,'ldx gn','bmi'),(0x50,'ldx gv','beq'),(0x70,'ldx gv','bne')):
        if 'lsr' in v: d(c,['FETCH','sta tA',v,t+' brt_j','jmp next'])
        else: d(c,['FETCH','sta tA',v,t+' brt_j','jmp next'])
    for c,l in((0x18,['lda #0','sta gc']),(0x38,['lda #1','sta gc']),(0x58,['lda #0','sta gi']),(0x78,['lda #4','sta gi']),(0xB8,['lda #0','sta gv']),(0xD8,['lda #0','sta gd']),(0xF8,['lda #8','sta gd'])): d(c,l+['jmp next'])
    d(0x48,['ldx gsp','lda ga','sta gst,x','dec gsp','jmp next']);d(0x68,['inc gsp','ldx gsp','lda gst,x']+NZ('ga'))
    d(0x08,['jmp dophp']);d(0x28,['jmp doplp']);d(0x20,['jmp dojsr']);d(0x60,['jmp dorts']);d(0x40,['jmp dorti']);d(0x4C,['jmp dojmp']);d(0x6C,['jmp dojmi'])
    # inoffizielle Befehle
    M=dict(zip(['e_inx','e_zp','e_abs','e_iny','e_zpx','e_aby','e_abx'],[3,7,15,19,23,27,31]))
    for b,n in((0,'slo'),(0x20,'rla'),(0x40,'sre'),(0x60,'rra'),(0xC0,'dcp'),(0xE0,'isc')):
        for m,k in M.items(): d(b+k,['jsr '+m,'jmp i_'+n])
    for m,c in(('e_inx',0xA3),('e_zp',0xA7),('e_abs',0xAF),('e_iny',0xB3),('e_zpy',0xB7),('e_aby',0xBF)): d(c,['jsr '+m,'jmp i_lax'])
    for m,c in(('e_inx',0x83),('e_zp',0x87),('e_abs',0x8F),('e_zpy',0x97)): d(c,['jsr '+m,'jmp i_sax'])
    for c in(0x0B,0x2B): d(c,F()+['and ga','sta ga','sta gn','sta gz','asl','rol gc','jmp next'])
    d(0x4B,F()+['and ga','lsr','rol gc']+NZ('ga'));d(0xCB,F()+['jmp i_sbx']);d(0xEB,F()+['jmp dosbc'])
    for c in(0xEA,0x1A,0x3A,0x5A,0x7A,0xDA,0xFA): d(c,['jmp next'])
    for c in(0x80,0x82,0x89,0xC2,0xE2,0x04,0x44,0x64,0x14,0x34,0x54,0x74,0xD4,0xF4): d(c,F()+['jmp next'])
    for c in(0x0C,0x1C,0x3C,0x5C,0x7C,0xDC,0xFC): d(c,F()+F()+['jmp next'])
    # gleiche Stuecke nur einmal
    seen={};lab={}
    for c in range(256):
        if c not in O: lab[c]='dojam';continue
        t='\n '.join(O[c])
        if O[c][0].startswith('jmp ') and len(O[c])==1: lab[c]=O[c][0][4:];continue
        if t in seen: lab[c]=seen[t];continue
        seen[t]=lab[c]='o%02X'%c
        if 'brt_j' in t: t=t.replace('brt_j',':+')+'\n: jmp brt'
        o.append(f'o{c:02X}: {t}')
    r='; erzeugt von vmops.py\n.segment "CODE"\n'+'\n'.join(o)+'\n'
    q='; erzeugt von vmops.py: Sprungtafel, muss an einer Seite beginnen\noptab:\n'+'\n'.join(' .word '+','.join(lab[c] for c in range(i,i+8)) for i in range(0,256,8))+'\n';open('optab.inc','w').write(q)
    open('vmops.inc','w').write(r)
if __name__=='__main__': gen()
