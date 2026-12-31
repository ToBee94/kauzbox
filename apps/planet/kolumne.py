"""Gemeinsame Tabellen von KAUZPLANET und HOME STREET '85: Farbcode = Material*8+Helligkeit (0-7) -> Multicolor-Punkte + Attribut.
Slots je 8x8-Feld: 0 schwarz, D = Bildschirm oben (%01), M = Bildschirm unten (%10), Y = gelb (%11, Farb-RAM fest)."""
Y4=[[0,2],[3,1]]
def tables(mats):
    """mats: Liste (dunkel, mittel, Reihenfolge der Slots, 8 Werte in Viertelstufen)"""
    mats=mats+[mats[-1]]*(16-len(mats));DT=[bytearray(256) for _ in range(4)];AT=bytearray(128)
    for m,(d,c,order,v) in enumerate(mats):
        for s in range(8):
            code=m*8+s;AT[code]=d<<4|c
            for y in range(2):
                for x in range(2):
                    lv=min(len(order)-1,v[s]//4+(1 if v[s]%4>Y4[y][x] else 0));p='0DMY'.index(order[lv])
                    for q in (x,x+2): DT[q][code+128*y]=p<<(6-2*q)
    return b''.join(bytes(t) for t in DT),bytes(AT)
STD=('0DMY',[0,2,4,5,6,8,10,12])
