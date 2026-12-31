; RATTENFAENGER: bis zu 4096 einzeln gerechnete Ratten in Hameln. Bitmap $A000, Schirm $8000 (Bank 2)
; Jede Ratte macht in jedem Bild ihren Schritt: 50 Hz, siehe ratpage (rund 150-200 Takte je Ratte)
.include "kauz.inc"
.include "gag.s"
app_name: .byte "RATTENF[NGER",$ff
app_help: .byte "LOCKE DIE RATTEN IN DIE WESER",$fe,"FEUER HALTEN + RICHTUNG = MELODIE",$ff
app_id: .byte 1

RC=$5000        ; Spalte 0-39          (16 Seiten)
RY=$6000        ; Bildzeile, $ff = tot
RB=$7000        ; Bit*8 | Richtung
SCR=$8000
SPR=$8400
MC=$8a00        ; Grundfarben          (Zelltafeln: Zeile+1 mal 64)
MT=$9000        ; Zellart: 0 Gasse 1 Gasse mit Ratten 16 Bruecke 32 Wasser 64 Barrikade 128 Haus
MF=$9800        ; Feld: 7 gefuehrt 6 still 5 nagen 4 Panik, 0-2 Richtung
BMP=$a000
MD=$c000        ; Entfernung zum naechsten Pfeifer, 254 unerreicht, 255 Wand
QL=$c700
MO=$c800        ; Pfeifer 0-16
QH=$cf00
MG=$4800        ; Richtung zur Barrikade, 255 keine; auf Barrikaden: Rest
NP=17           ; Pfeifer: 0 Joystick, 1-16 Handys
NE=4

.segment "ZEROPAGE"
p: .res 2
pt: .res 2
q: .res 2
qo: .res 2
oy: .res 1
oc: .res 1
ob: .res 1
ny: .res 1
nc: .res 1
nb: .res 1
mm: .res 1
fl: .res 1
tr: .res 1
rp: .res 1
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
s0: .res 2
d0: .res 2
; Feld
fph: .res 1          ; Phase
qr: .res 1
qw: .res 1
dd: .res 1
own: .res 1
ph: .res 1
rmx: .res 1
bcntr: .res 1
ko: .res 1
; Bild
mi: .res 1           ; naechster Eintrag der Spriteliste
mend: .res 1
mz: .res 6
shad: .res 1
sndz: .res 2
sndt: .res 3

.segment "LOWBSS"
pon: .res NP
pxl: .res NP
pxh: .res NP
pyy: .res NP
pfa: .res NP         ; Blick 0 rechts 1 links
pan: .res NP
pph: .res NP         ; Melodie 0 keine 1 folgt 2 weg 3 nagt 4 still
pld: .res NP         ; laut
pst: .res NP         ; Schreck
pco: .res NP
psl: .res NP         ; ertrunken
psh: .res NP
pbu: .res NP         ; Joystick
ekd: .res NE
exl: .res NE
exh: .res NE
eyy: .res NE
edi: .res NE
ecd: .res NE         ; Pause nach Kontakt
eal: .res NE         ; aufmerksam
; Spritelisten: 2 x 32
sy: .res 64
sx: .res 64
sxh: .res 64
sp_: .res 64
sc: .res 64
sord: .res 32
ty: .res 32
txl: .res 32
txh: .res 32
tp: .res 32
tc: .res 32
tn: .res 1
slist: .res 1        ; gezeigte Liste 0/32
snum: .res 1
snew: .res 1         ; fertige Liste wartet
snewn: .res 1
splx: .res 4
splh: .res 4
sply: .res 4
splt: .res 4
spln: .res 1
level: .res 1
drl: .res 1          ; ertrunken
drh: .res 1
gol: .res 1
goh: .res 1
npag: .res 1
hpag: .res 1
tpos: .res 2         ; Zeitbalken 0-304
tcnt: .res 1
tper: .res 1
dawn: .res 1
wvt: .res 1
fram: .res 1
densi: .res 1
evt: .res 1          ; Ton-Ereignis
crash: .res 1
stat: .res 1         ; 0 laeuft 1 gewonnen 2 verloren
wcnt: .res 1         ; Wasserzellen
wsub: .res 1
gdirty: .res 1
hudt: .res 1
usedj: .res 1
dlast: .res 2
txt: .res 24
lvox: .res 3
.assert * <= $0800, error

.segment "CODE"
app_start: lda $d418
 ldx #0                      ; Staedte sichern: ihr Platz wird Rattenspeicher
 LDW k_c,town
 REUA $010000
 LDW k_n,TOWNL
 jsr k_stash
 ldx #0
: lda sprdat,x
 sta SPR,x
 lda sprdat+$100,x
 sta SPR+$100,x
 lda sprdat+$200,x
 sta SPR+$200,x
 lda sprdat+$300,x
 sta SPR+$300,x
 lda sprdat+$400,x
 sta SPR+$400,x
 lda sprdat+$480,x
 sta SPR+$480,x
 inx
 bne :-
 lda #$ff
 sta $d01c
 lda #0
 sta $d025
 sta $d017
 sta $d01d
 sta $d01b
 lda #10
 sta $d026
 lda #0
 sta snum
 sta snew
 sta slist
 sta level
 sta usedj
 ldx #NP-1
: lda #0
 sta psl,x
 sta psh,x
 sta pon,x
 sta pld,x
 sta pph,x
 dex
 bpl :-
 lda #$a0
 sta k_bmp
 jsr sndinit
 sei
 LDW k_irqv,irq
 cli
 lda #$3f                    ; Bank 2, Schirm $8000, Bitmap $A000
 sta $dd02
 lda #$c5
 sta $dd00
 lda #$08
 sta $d018
newlevel: jsr loadlev
 jsr card
 jsr loadlev                 ; Karte weg
 jsr spawn
 jsr play
 lda stat
 cmp #1
 beq :+
 jsr lostcard
 jmp newlevel
: jsr woncard
 inc level
 lda level
 cmp #LVN
 bne newlevel
 jmp k_exit
; ============================================================ Spielschleife
play: lda #0
 sta stat
 sta fph
 sta fram
pl1: jsr k_frame
 jsr k_players
 inc fram
 jsr events
 jsr pipers
 jsr enemies
 jsr ratstep
 jsr field
 jsr water
 jsr density
 jsr splashes
 jsr sprites
 jsr timebar
 jsr hud
 lda stat
 beq pl1
 lda #0
 ldx #NP-1
: sta pph,x
 dex
 bpl :-
 rts
; ============================================================ Ratten
ratstep: lda #0               ; alle Seiten, jedes Bild
 sta t4
rs1: lda t4
 jsr ratpage
 inc t4
 lda t4
 cmp npag
 bne rs1
 rts
ratpage: ora #>RY
 sta r1+2
 sta r2+2
 sta r3+2
 eor #>RY^>RC
 sta r4+2
 sta r5+2
 eor #>RC^>RB
 sta r6+2
 sta r7+2
 sta r8+2
 jsr rand
 sta rp
 ldx #0
rl: 
r1: ldy RY,x
 cpy #184
 bcs rnx
 sty oy
r4: lda RC,x
 sta oc
 ora CLO,y
 sta p
 lda CHI,y
 ora #>MF
 sta p+1
r6: lda RB,x
 sta ob
 inc rp
 ldy #0
 lda (p),y
 sta fl
 bmi guided
 cmp #$40
 bcc wander
 lda rp                      ; still: nur ab und zu ein Zucken
 and #15
 beq wander
rnx: inx
 bne rl
 rts
wander: ldy rp
 lda RVW,y
 beq rnx
 sta t0
 lda ob
 and #7
 ora t0
 tay
 lda #1                      ; nur ein Versuch
 sta tr
 bne move
blk: lda tr                  ; versperrt
 bne blk2
 inc tr
 ldy mm
 lda rp
 lsr
 lda ND,y
 bcs :+
 adc #2
 .byte $2c
: adc #5
 and #7
 ora #8                      ; Variante 1: ein Punkt
 tay
 bne move
blk2: lda fl
 bmi rnx2
 lda ob                      ; streunend: neue Richtung
 and #$38
 sta t0
 ldy rp
 lda RVG,y
 lsr
 lsr
 lsr
 stx t1
 adc t1
 and #7
 ora t0
r8: sta RB,x
rnx2: inx
 jne rl
 rts
guided: ldy #0
 sty tr
 ldy rp
 and #7
 ora RVG,y
 tay
move: sty mm
 lda ob
 and #$38
 clc
 adc DX,y
 sta nb
 cmp #$40
 bcc same
 bmi goleft
 and #$38
 sta nb
 lda oc
 adc #0
 sta nc
 lda oy
 clc
 adc DY,y
 sta ny
 jmp cross
goleft: and #$38
 sta nb
 lda oc
 sbc #1
 sta nc
 lda oy
 clc
 adc DY,y
 sta ny
 jmp cross
same: lda oc
 sta nc
 lda oy
 clc
 adc DY,y
 sta ny
 eor oy
 and #$f8
 bne cross
 ldy oy                      ; gleiche Zelle
 lda BLO,y
 ldy oc
 clc
 adc C8L,y
 sta q
 lda C8H,y
 ldy oy
 adc BHI,y
 sta q+1
 ldy nb
 lda BITM,y
 sta t0
 lda ny
 and #7
 tay
 lda (q),y
 and t0
 jne blk
 lda (q),y
 ora t0
 sta (q),y
 lda oy
 and #7
 sta t0
 ldy ob
 lda NBIT,y
 ldy t0
 and (q),y
 sta (q),y
 jmp store
cross: ldy ny                ; neue Zelle: was ist dort?
 lda nc
 ora CLO,y
 sta pt
 lda CHI,y
 ora #>MT
 sta pt+1
 ldy #0
 lda (pt),y
 and #$e0
 bne special
 ldy ny
 lda BLO,y
 ldy nc
 clc
 adc C8L,y
 sta q
 lda C8H,y
 ldy ny
 adc BHI,y
 sta q+1
 ldy nb
 lda BITM,y
 sta t0
 lda ny
 and #7
 tay
 lda (q),y
 and t0
 beq :+
 jmp blk
: lda (q),y
 ora t0
 sta (q),y
 jsr erase
store: lda ny
r2: sta RY,x
 lda nc
r5: sta RC,x
 ldy mm
 lda ND,y
 ora nb
r7: sta RB,x
 inx
 jne rl
 rts
special: bmi toblk
 cmp #$20
 beq wet
 lda fl                      ; Barrikade
 and #$20
 beq toblk
 jsr gnaw
 inx
 jne rl
 rts
toblk: jmp blk
wet: lda fl                  ; nur wer gefuehrt wird, springt
 bpl toblk
 jsr erase
 lda #$ff
r3: sta RY,x
 jsr drown
 inx
 jne rl
 rts
erase: ldy oy
 lda BLO,y
 ldy oc
 clc
 adc C8L,y
 sta qo
 lda C8H,y
 ldy oy
 adc BHI,y
 sta qo+1
 lda oy
 and #7
 sta t0
 ldy ob
 lda NBIT,y
 ldy t0
 and (qo),y
 sta (qo),y
 rts
drown: inc drl
 bne :+
 inc drh
: lda pt+1                   ; wer hat sie gelockt?
 eor #>MT^>MO
 sta pt+1
 stx t0
 ldy #0
 lda (pt),y
 cmp #NP
 bcs :+
 tax
 inc psl,x
 bne :+
 inc psh,x
: ldx spln                   ; Platsch
 lda splt,x
 bne :+
 lda ny
 sta sply,x
 lda nc
 asl
 asl
 asl
 sta splx,x
 lda #0
 rol
 sta splh,x
 lda #12
 sta splt,x
 lda #1
 sta evt
 inx
 txa
 and #3
 sta spln
: ldx t0
 rts
; Holz abnagen: ab der Beruehrung in Laufrichtung das naechste gesetzte Bit loeschen
gnaw: lda rp
 and #7
 beq :+
 rts
: stx t0
 ldy ny
 lda BLO,y
 ldy nc
 clc
 adc C8L,y
 sta q
 lda C8H,y
 ldy ny
 adc BHI,y
 sta q+1
 lda ny
 and #7
 sta t1
 lda #8
 sta t2
gn1: ldy nb
 lda BITM,y
 ldy t1
 and (q),y
 bne gn2
 ldy mm
 lda nb
 clc
 adc DX,y
 and #$38
 sta nb
 lda t1
 clc
 adc DY,y
 and #7
 sta t1
 dec t2
 bne gn1
 jsr rand                   ; Loch: irgendwo weiter
 and #$38
 sta nb
 jsr rand
 and #7
 sta t1
 ldy nb
 lda BITM,y
 ldy t1
 and (q),y
 beq gn3
gn2: eor (q),y
 sta (q),y
gn3: lda pt+1
 eor #>MT^>MG
 sta pt+1
 ldy #0
 lda (pt),y
 sec
 sbc #1
 sta (pt),y
 bne gn9
 lda pt+1                    ; durch: Gasse daraus machen
 eor #>MT^>MG
 sta pt+1
 lda #0
 sta (pt),y
 ldy #7
: sta (q),y
 dey
 bpl :-
 lda pt+1
 eor #>MT^>MC
 sta pt+1
 ldy #0
 lda #$f9
 sta (pt),y
 ldy ny
 jsr scradr
 ldy nc
 lda #$f9
 sta (d0),y
 lda #1
 sta gdirty
 lda #3
 sta evt
gn9: ldx t0
 rts
scradr: tya                  ; Y Bildzeile -> d0 Schirmzeile
 lsr
 lsr
 lsr
 tay
 lda ROWL,y
 sta d0
 lda ROWH,y
 sta d0+1
 rts
ROWL: .repeat 25,i
 .byte <(SCR+i*40)
.endrepeat
ROWH: .repeat 25,i
 .byte >(SCR+i*40)
.endrepeat
.include "field.s"
.include "actors.s"
.include "level.s"
.include "sound.s"
.include "data.inc"
sprdat: .incbin "sprites.bin"
mainend:
.segment "PAGED"
town: .incbin "town.bin"
TOWNL=*-town
