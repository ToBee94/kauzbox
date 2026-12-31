; ALIBI: eine Stadt mit 64 Leuten lebt einen Tag, der Tag liegt als Band im REU, einer ist ein Moerder.
; Band: REU $000000, je Tick (10 s) 512 Byte = 8 Felder zu 64 Leuten. 8640 Ticks = 4,4 MB.
.include "kauz.inc"
.macro CPW m1,m2             ; Vergleich m1-m2 (16 Bit, Speicher) -> C
 lda m1
 cmp m2
 lda m1+1
 sbc m2+1
.endmacro
.macro CPI16 m1,v             ; Vergleich mit Zahl -> C
 lda m1
 cmp #<(v)
 lda m1+1
 sbc #>(v)
.endmacro
.macro MOVW d,s
 lda s
 sta d
 lda s+1
 sta d+1
.endmacro
.macro ADDI d,s,v            ; d = s + Zahl
 lda s
 clc
 adc #<(v)
 sta d
 lda s+1
 adc #>(v)
 sta d+1
.endmacro
SCR=$cc00
NT=8640
.zeropage
t:   .res 2                  ; Tick
hr:  .res 1                  ; Stunde
sd:  .res 2                  ; Zufall
g:   .res 2                  ; Ziel x
tmp: .res 4
n:   .res 1
i:   .res 1
j:   .res 1
pp:  .res 1
p1:  .res 2
p2:  .res 2
p3:  .res 2
cnt: .res 1
row: .res 1
evt: .res 2
evu: .res 2
pos: .res 2                  ; Bandstelle = Tick*4+Zwischenbild
cam: .res 2
scol: .res 2                 ; linke Kartenspalte
fine: .res 1
fol: .res 1                  ; verfolgte Person, 255 = freie Kamera
mt:  .res 2
q0:  .res 1
q1:  .res 1
q2:  .res 1
.segment "BSS"
planscr: .res $400           ; Schirm der Uebersicht (Bank 2)
sunspr: .res 256
S0: .res 512                 ; laufender Zustand = Bandsatz
S_XL=S0
S_XH=S0+64
S_Y=S0+128
S_PL=S0+192                  ; Ort 0-47 Raum, 48-55 Strasse, 56 Treppe
S_AC=S0+256                  ; Taetigkeit
S_IT=S0+320                  ; traegt
S_TA=S0+384                  ; redet mit
S_MO=S0+448                  ; Geld
C0: .res 1024                ; Bandsatz an der Abspielstelle und der naechste
C1=C0+512
tpl: .res 64                 ; Zielort
txl: .res 64
txh: .res 64
ty:  .res 64
tb:  .res 64
mov: .res 64
utl: .res 64                 ; bleibt bis Tick
uth: .res 64
dur: .res 64
gact: .res 64
bact: .res 64
ait: .res 64                 ; Ding bei Ankunft, 255 = nichts aendern
tn:  .res 64                 ; Gespraech dauert noch
slot: .res 64
ord: .res 64
home: .res 64
job: .res 64
part: .res 64
frnd: .res 64
grd: .res 64                 ; Groll gegen
rea: .res 64                 ; warum
ang: .res 64
hun: .res 64
perm: .res 64
perm2: .res 64
occ: .res 64
bt16: .res 32
evtl: .res 32
evth: .res 32
evp: .res 32
evpl: .res 32
evi: .res 32
evul: .res 32
evuh: .res 32
nev: .res 1
; ---- Fall
casen: .res 2
force: .res 2                ; fuer Pruefungen: Fallnummer erzwingen (sonst 0)
weap: .res 1
MM: .res 1                   ; Moerder
VV: .res 1                   ; Opfer
D1: .res 1
D2: .res 1
D3: .res 1
FI: .res 1
N1: .res 1
K1: .res 1
K2: .res 1
RR: .res 1                   ; Tatort
BB: .res 1
T0: .res 2                   ; Band dunkel ab
T1: .res 2                   ; bis
TC: .res 2                   ; gefragte Zeit
killt: .res 2
foundt: .res 2
wtm: .res 2                  ; Moerder hat die Waffe seit
wtk: .res 2
qlt: .res 2                  ; letzter Streit mit dem Opfer
qlp: .res 1
sus: .res 8
sst: .res 8                  ; behaupteter Ort
evd: .res 8                  ; Notizen: 1 Luege 2 wahr 4 Waffe 8 am Tatort 16 Alibi 32 Motiv
vote: .res 16
ntalk: .res 2
nquar: .res 2
simdone: .res 1
; ---- Bild
vxl: .res 64
vxh: .res 64
vy:  .res 64
lit: .res 48
colr: .res 120               ; Farbe je Spalte und Stockwerk
nz:  .res 40
nzany: .res 1
ln: .res 1                   ; Sprite-Liste (wird vorbereitet)
ly: .res 48
lx: .res 48
lm: .res 48
lp: .res 48
lc: .res 48
lw: .res 48
fn: .res 1                   ; Sprite-Liste (wird gezeigt)
fy: .res 48
fx: .res 48
fm: .res 48
fpt: .res 48
fc: .res 48
nbub: .res 1
bubx: .res 16
bubr: .res 16
bubc: .res 16
vmode: .res 1                ; 0 Text 1 Stadt 2 Plan
isky: .res 1
ifine: .res 1
imx: .res 1
tbuf: .res 12
play: .res 1
hold: .res 1
fhold: .res 1
panned: .res 1
hide: .res 1                 ; 1 = Band beschaedigt zeigen
followp: .res 1
rv: .res 1
rv2: .res 1
stp: .res 1
csel: .res 1
popup: .res 1
psel: .res 1
bsel: .res 1
accu: .res 1
msgt: .res 1
msgp: .res 2
vdirty: .res 1
netseen: .res 8
ph2: .res 1
lfol: .res 1
yy: .res 1
.segment "INTRO"
app_name: .byte "ALIBI",$ff
app_help: .byte "EINE STADT, EIN TAG, EIN MORD.",$fe,"SPULE ZUR]CK UND FINDE DEN T[TER.",$ff
app_id: .byte 2
sprdat: .incbin "spr.bin"
thedat: .incbin "themes.bin"
; Entpacker: p1 Quelle, p2 Ziel (auch unter dem I/O-Bereich)
unpack: php
 sei
 lda #$34
 sta 1
 ldy #0
up1: jsr upb
 beq up9
 bmi up3
 tax
: jsr upb
 sta (p2),y
 inc p2
 bne :+
 inc p2+1
: dex
 bne :--
 beq up1
up3: and #127
 clc
 adc #3
 tax
 jsr upb
 sta p3
 jsr upb
 sta p3+1
 lda p2
 sec
 sbc p3
 sta p3
 lda p2+1
 sbc p3+1
 sta p3+1
: lda (p3),y
 sta (p2),y
 inc p3
 bne :+
 inc p3+1
: inc p2
 bne :+
 inc p2+1
: dex
 bne :---
 beq up1
up9: lda #$35
 sta 1
 plp
 rts
upb: lda (p1),y
 inc p1
 bne :+
 inc p1+1
: cmp #0
 rts
.include "gag.s"
.segment "LOWBSS"
themes: .res 512
.segment "CODE"
.include "sim.s"
.include "view.s"
.include "book.s"
.include "sound.s"
.segment "CODE"
app_start: LDW p1,sprdat
 LDW p2,$d000
 jsr unpack
 LDW p1,cset
 LDW p2,$c000
 jsr unpack
 LDW p1,thedat                ; liegt noch im Vorspannbereich, deshalb zuerst auspacken
 LDW p2,themes
 jsr unpack
 lda k_seed
 sta casen
 lda k_seed+1
 and #$3f
 sta casen+1
 lda #0
 sta force
 sta force+1
 ldx #15
: sta vote,x
 dex
 bpl :-
 sei
 lda #<virq
 sta k_irqv
 lda #>virq
 sta k_irqv+1
 cli
newcase: ldx #$ff
 txs
 lda force
 ora force+1
 beq :+
 MOVW casen,force
: lda #0
 sta simdone
 sta csel
 sta popup
 ldx #7
: sta evd,x
 dex
 bpl :-
 jsr clrvote
 lda #0
 jsr sendstage
 jsr planinit
 jsr siminit
 jsr runday
 jsr mkcase
 jsr sendcase
 lda #1
 jsr sendstage
 lda #1
 sta simdone
 jsr casepage
 jmp tape
.segment "RODATA"
cset: .incbin "cset.bin"
map: .incbin "map.bin"
plan: .incbin "plan.bin"
.include "data.inc"
