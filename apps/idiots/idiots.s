; SIXTEEN IDIOTS: 16 Gesichter in Software. Zwei Mehrfarben-Bitmaps ($6000/$4000 und $A000/$8000), Hintergruende im REU
.include "kauz.inc"
.include "gag.s"
app_name: .byte "SIXTEEN IDIOTS",$ff
app_help: .byte "SECHZEHN GESICHTER, EINE EISSCHOLLE.",$fe,"SELFIE AM HANDY, STICK GEHT AUCH",$ff
app_id: .byte 10
NP=16
FACE=$9000                   ; je Seite ein Gesicht, 5 Spalten zu 40 Byte
MSK=$8600                    ; 4 Masken (verschoben), 6 Spalten zu 40
SBUF=$8a00
TNX=$4600                    ; Einheitsvektoren
TNY=$4600+400
TROW=$4a00                   ; Schollenrand je Stufe: 50 links, 50 rechts
TINN=$4e00
TCOV=$4f00
TCHA=$5000
BGC=$5400                    ; Farben des Hintergrunds
SHT=$5800                    ; Schiebetafeln: rechts 1-3, Rest 1-3
TMP=$c000
WORK=10                      ; Arbeitsbild im REU
.define PICBANK 2
.segment "ZEROPAGE"
p: .res 2
q: .res 2
qs: .res 2
s0: .res 2
d0: .res 2
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
t6: .res 1
zi: .res 1
zj: .res 1
m1: .res 1
m2: .res 1
adx: .res 1
ady: .res 1
sgx: .res 1
sgy: .res 1
nx: .res 1
ny: .res 1
dvx: .res 1
dvy: .res 1
imp: .res 2
hb: .res 1                   ; verdeckter Puffer 0/1
bmh: .res 1
sch: .res 1
dn: .res 1
bx: .res 1
by: .res 1
fi: .res 1
lin: .res 1
tst: .res 1                  ; Textmaske
tcol: .res 1
trow: .res 1
tcl: .res 1
sz: .res 4
.segment "LOWBSS"
st: .res NP                  ; 0 leer 1 spielt 2 versinkt 3 fliegt 4 sitzt 5 raus
kind: .res NP                ; 0 leer 1 Handy 2 Joystick 3 Rechner
pxl: .res NP                 ; Lage in 1/64 Bildpunkt
pxh: .res NP
pyl: .res NP
pyh: .res NP
vxl: .res NP
vxh: .res NP
vyl: .res NP
vyh: .res NP
xm: .res NP                  ; Lage in Doppelpunkten / Punkten
ym: .res NP
jb: .res NP                  ; Richtung
jf: .res NP                  ; Feuer neu
dsh: .res NP                 ; Pause bis zum naechsten Rempler
sco: .res NP
gain: .res NP
plc: .res NP                 ; Platz der Runde
rows_: .res NP               ; sichtbare Zeilen
want: .res NP
self: .res NP
oldp: .res NP
rdy: .res NP                 ; Reaktionszeit
ord: .res NP
dc: .res 48                  ; Schmutzliste: Spalte, Zeile, Breite, Hoehe (2 x 24)
dr: .res 48
dw: .res 48
dh: .res 48
dcn: .res 2
full: .res 2
hudd: .res 2
frm: .res 1
usedj: .res 1
nact: .res 1                 ; Teilnehmer
aliv: .res 1
game: .res 1
round: .res 1
nround: .res 1
stage: .res 1
tim: .res 2
phase: .res 1
mpic: .res 1                 ; gezeigtes Bild
outn: .res 1                 ; naechster zu vergebender Platz
bh: .res 3                   ; Bombe: Traeger
btl: .res 3
bth: .res 3
bim: .res 3                  ; Schonzeit
bnn: .res 1
ncha: .res 1
chx: .res 16
chy: .res 16
cho: .res 16                 ; 255 frei
cph: .res 1
areq: .res 1
acc: .res 1
fric: .res 1
flash: .res 1
fxt: .res 4
fxx: .res 4
fxy: .res 4
fxk: .res 4
txt: .res 24
ev1: .res 1
ev2: .res 1
mus: .res 1
foto: .res NP                ; Handy macht gerade ein Selfie
cdn: .res 1                  ; Sekunden bis zum Start, 0 = niemand hat gedrueckt
cdf: .res 1
bots: .res 1                 ; so viele Leute mindestens, der C64 fuellt auf: 8 an, 2 aus
tdn: .res 1                  ; so oft die Titelzeile noch malen (zwei Puffer)
.assert * <= $0800, error
.segment "CODE"
app_start: LDW k_c,over        ; Bilder und Tafeln ins REU, dann an ihre Plaetze
 REUA $010000
 LDW k_n,OVERL
 jsr k_stash
 jsr unpack                  ; liest noch aus dem geladenen Stueck
.macro GET dst,ofs,len
 LDW k_c,dst
 REUA $010000+ofs
 LDW k_n,len
 jsr k_fetch
.endmacro
 GET MSK,OV_mask,OL_mask
 GET TNX,OV_nx,800
 GET TROW,OV_rows,OL_rows
 GET TINN,OV_inner,OL_inner
 GET TCOV,OV_cov,OL_cov
 GET TCHA,OV_chair,OL_chair
 GET $4400,OV_spr,512
 GET $8400,OV_spr,512
 ldx #0                      ; Schiebetafeln
: stx t0
 lda #0
 sta t1
 txa
.repeat 3,i
 lsr
 ror t1
 lsr
 ror t1
 sta SHT+i*256,x
 ldy t1
 pha
 tya
 sta SHT+$300+i*256,x
 pla
.endrepeat
 inx
 bne :-
 lda #0
 tax
: sta $0200,x
 sta $0300,x
 sta $0400,x
 inx
 bne :-
 ldx #15
: txa
 sta ord,x
 pha
 lda #0
 sta foto,x
 txa
 jsr defface
 pla
 tax
 lda k_np,x
 sta want,x
 dex
 bpl :-
 lda #$3f
 sta $dd02
 lda #$18
 sta $d016
 lda #$08
 sta $d018
 lda #$ff
 sta $d01c
 lda #0
 sta $d025
 sta $d017
 sta $d01d
 sta $d01b
 sta $d010
 lda #1
 sta $d026
 lda #6
 sta nround
 lda #8
 sta bots
 lda #255
 sta bh
 sta bh+1
 sta bh+2
 jsr sndinit
 sei
 LDW k_irqv,irq
 cli
newmatch: jsr menu
 lda #0
 sta round
 ldx #15
: sta sco,x
 dex
 bpl :-
ml1: jsr playround
 jsr table
 inc round
 lda round
 cmp nround
 bne ml1
 jsr winner
 jmp newmatch
irq: jsr sndtick
 jmp k_irqdef
; ------------------------------------------------------------ ein Bild: tauschen, Eingaben, Netz
step: jsr k_frame
 lda hb                      ; fertigen Puffer zeigen
 beq :+
 lda #$c5                    ; Bank 2
 .byte $2c
: lda #$c6                    ; Bank 1
 sta $dd00
 lda #$3b
 sta $d011
 lda hb
 eor #1
 sta hb
 tax
 lda hbb,x
 sta bmh
 lda hbs,x
 sta sch
 inc frm
 jsr k_players
 lda k_joy                   ; wer im Menue nur Runden waehlt oder startet, spielt noch nicht mit
 ldx hon
 bne :+
 and #12
: tax
 beq :+
 lda #1
 sta usedj
: jsr events
 jmp assets
hbb: .byte $60,$a0
hbs: .byte $40,$80
events: jsr k_evget
 bcc ev9
 ldx k_ev
 cpx #16
 bcs events
 lda k_ev+1
 cmp #250                    ; neues Gesicht vom Handy
 bne :+
 lda #1
 sta want,x
 jmp events
: cmp #3                      ; Selfie: 1 beginnt, 0 fertig
 bne :+
 lda k_ev+3
 and #1
 sta foto,x
 jmp events
: cmp #4                      ; C64-Spieler an oder aus
 bne :+
 jsr botsw
 jmp events
: cmp #2                      ; Gesicht geloescht
 bne events
 lda #0
 sta want,x
 txa
 jsr defface
 jmp events
botsw: lda bots
 eor #8^2
 sta bots
 rts
ev9: ldx #15                  ; wer geht, dessen Bild geht mit
ev8: lda k_np,x
 cmp oldp,x
 beq :+
 sta oldp,x
 sta want,x
 cmp #0
 bne :+
 sta foto,x
 txa
 pha
 jsr defface
 pla
 tax
 lda kind,x
 cmp #1
 bne :+
 lda #3
 sta kind,x
: dex
 bpl ev8
 rts
; Vorgabegesicht A laden
defface: sta t0
 tax
 lda #0
 sta self,x
 sta s0+1
 lda t0                      ; *200 = *8*25
 asl
 asl
 asl
 sta s0
 asl
 rol s0+1
 clc
 adc s0
 sta s0
 bcc :+
 inc s0+1
: lda s0                      ; *24 fertig, +*1 -> *25 ... also (24a+a)*8
 clc
 adc t0
 sta s0
 bcc :+
 inc s0+1
: ldx #3
: asl s0
 rol s0+1
 dex
 bne :-
 lda s0
 clc
 adc #<OV_faces
 sta k_r
 lda s0+1
 adc #>OV_faces
 sta k_r+1
 lda #1
 sta k_r+2
fget: lda #0
 sta k_c
 lda t0
 ora #>FACE
 sta k_c+1
 LDW k_n,200
 jmp k_fetch
; Selfies holen, eins nach dem anderen
assets: lda areq
 beq as3
 lda k_ast
 cmp #1
 beq as9
 cmp #2
 bne as2
 lda k_alen
 cmp #200
 bne as2
 lda k_alen+1
 ora k_alen+2
 bne as2
 lda areq
 and #15
 sta t0
 tax
 lda k_np,x
 beq as2
 REUA $0f0000
 jsr fget
 lda t0
 ora #>FACE
 sta q+1
 lda #0
 sta q
 ldy #199                    ; nur das Oval darf Farbe haben
: lda (q),y
 and TINN,y
 sta (q),y
 dey
 cpy #255
 bne :-
 ldx t0
 lda #1
 sta self,x
as2: lda #0
 sta areq
as9: rts
as3: ldx #15
: lda want,x
 bne as4
 dex
 bpl :-
 rts
as4: lda k_net
 cmp #2
 bne as9
 lda #0
 sta want,x
 txa
 ora #$40
 sta areq
 ldy #'0'
 txa
 cmp #10
 bcc :+
 sbc #10
 iny
: clc
 adc #'0'
 sta fnam+12
 sty fnam+11
 LDW k_s,fnam
 REUA $0f0000
 jsr k_asset
 bcc :+
 lda #0
 sta areq
: rts
fnam: .byte "UPLOAD:FACE00",$ff
; Zufall: k_rnd plus Zaehler, damit sich Koordinatenpaare nicht wiederholen
rand: jsr k_rnd
 sta rn1
 lda rn2
 asl
 asl
 clc
 adc rn2
 clc
 adc #$35
 sta rn2
 eor rn1
 rts
rn1: .byte 0
rn2: .byte 0
; A = Zufall 0..A-1
rmod: sta m2
 jsr rand
 sta m1
 jmp mulh
; m1*m2 -> A = hoch, m1 = tief
mulh: lda #0
 ldx #8
 lsr m1
mu1: bcc :+
 clc
 adc m2
: ror
 ror m1
 dex
 bne mu1
 rts
.include "engine.s"
.include "games.s"
.include "ui.s"
.include "sound.s"
.include "data.inc"
codeend: .assert * <= $4000, error, "Programm ueber $4000"
.segment "PAGED"
over: .incbin "over.bin"
OVERL=*-over
