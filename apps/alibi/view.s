; ============================================================ Bild: Stadt im Schnitt (Zeichen + Sprites), Kopf- und Fusszeilen, Stadtplan
; IRQ-Kette in der Stadtansicht: 250 Bild fertig, 66 Stadtzeichen an, 90 Himmel aus, Sprites nachladen, 234 Textzeichen an
virq: lda vmode
 cmp #1
 beq :+
 jmp k_irqdef
: lda $d012
 cmp #240
 bcs v250
 cmp #60
 bcs :+
 jmp v0
: cmp #80
 bcc v66
 cmp #100
 bcc v90
 cmp #230
 bcs v234
 jmp vmux
v66: lda #67
: cmp $d012
 bne :-
 lda #$30                    ; Zeichen $C000
 sta $d018
 lda ifine
 sta $d016
 lda isky
 sta $d021
 lda #90
 sta $d012
 jmp k_irqx
v90: lda #91
: cmp $d012
 bne :-
 lda #0
 sta $d021
 jmp vnext
v234: lda #235
: cmp $d012
 bne :-
 lda #$38
 sta $d018
 lda #$08
 sta $d016
 lda #250
 sta $d012
 jmp k_irqx
v250: lda #66
 sta $d012
 lda #8
 sta imx
 jmp k_irqdef
v0: lda #66
 sta $d012
 jmp k_irqx
; naechstes Sprite: Zeile, in der sein Vorgaenger fertig ist
vnext: ldx imx
 cpx fn
 bcs :+
 lda fy-8,x
 clc
 adc #21
 sta tmpi
 lda $d012
 clc
 adc #2
 cmp tmpi
 bcs vmux1
 lda tmpi
 sta $d012
 jmp k_irqx
: lda #234
 sta $d012
 jmp k_irqx
tmpi: .byte 0
vmux: ldx imx
 cpx fn
 bcs vnext
vmux1: txa
 and #7
 tay
 lda fpt,x
 sta SCR+$3f8,y
 lda fc,x
 sta $d027,y
 lda $d010
 and nbit8,y
 ora fm,x
 sta $d010
 tya
 asl
 tay
 lda fx,x
 sta $d000,y
 lda fy,x
 sta $d001,y
 inc imx
 jmp vnext
nbit8: .byte 254,253,251,247,239,223,191,127
; ------------------------------------------------------------ A = 0 Textseite, 1 Stadt, 2 Stadtplan
setmode: sta tmp
 jsr k_wait
 lda #0
 sta $d015
 lda #$0b
 sta $d011
 sei
 lda tmp
 sta vmode
 lda #0
 sta fn
 sta ln
 cli
 lda #250
 sta $d012
 lda #0
 sta $d020
 sta $d021
 sta $d017
 sta $d01d
 sta $d01b
 sta $d010
 lda #9
 sta $d022
 lda #8
 sta $d023
 lda #10
 sta $d025
 lda #11
 sta $d026
 lda #$ff
 sta $d01c
 lda #$38
 sta $d018
 lda #$08
 sta $d016
 lda #$c4
 sta $dd00
 lda #$cc
 sta k_scrp
 lda #0
 sta k_col
 jsr k_cls
 ldx vmode
 cpx #2
 beq :+
 jsr k_wait
 lda #$1b
 sta $d011
 rts
: lda #$08                   ; Plan: Bank 2, Bitmap $A000, Schirm $8000
 sta $d018
 lda #$c5
 sta $dd00
 jsr k_wait
 lda #$3b
 sta $d011
 rts
; ------------------------------------------------------------ Bandstelle -> Tick laden, Zwischenbilder rechnen
load: lda pos+1
 lsr
 sta mt+1
 lda pos
 ror
 lsr mt+1
 ror
 sta mt
 jsr ldtick
 lda pos
 and #3
 sta q2
 ldx #63
: lda C1,x                   ; dx in -8..8
 sec
 sbc C0,x
 clc
 adc #8
 asl
 asl
 ora q2
 tay
 lda itab,y
 bmi lneg
 clc
 adc C0,x
 sta vxl,x
 lda C0+64,x
 adc #0
 jmp lxh
lneg: clc
 adc C0,x
 sta vxl,x
 lda C0+64,x
 adc #255
lxh: sta vxh,x
 lda C1+128,x
 sec
 sbc C0+128,x
 clc
 adc #8
 asl
 asl
 ora q2
 tay
 lda itab,y
 clc
 adc C0+128,x
 sta vy,x
 dex
 bpl :-
 MOVW t,mt
 jsr sethr
; Band beschaedigt?
 lda #0
 sta hide
 lda nohide
 bne :+
 CPW t,T0
 bcc :+
 CPW t,T1
 bcs :+
 inc hide
: rts
nohide: .byte 0
; Person X im beschaedigten Haus? C=1 unsichtbar
hidden: lda hide
 beq hn
 lda vy,x
 cmp #211
 beq hn
 jsr vidx
 lda xbld,y
 cmp BB
 bne hn
 sec
 rts
hn: clc
 rts
vidx: lda vxh,x
 asl
 asl
 asl
 sta tmp+3
 lda vxl,x
 lsr
 lsr
 lsr
 lsr
 lsr
 ora tmp+3
 tay
 rts
; ------------------------------------------------------------ Bild vorbereiten: Licht, Spaltenfarben, Sprites, Blasen
prepare: lda cam             ; Spalte und Feinverschiebung
 and #7
 sta tmp
 lda #8
 sec
 sbc tmp
 and #7
 ora #$10
 sta fine
 lda cam
 clc
 adc #7
 sta tmp
 lda cam+1
 adc #0
 lsr
 ror tmp
 lsr
 ror tmp
 lsr
 ror tmp
 sta scol+1
 lda tmp
 sta scol
; Licht: Raum hell, wenn jemand wach darin ist oder die Sonne scheint
 ldx #47
 lda hr
 cmp #7
 bcc pr1
 cmp #17
 bcs pr1
: lda plcol,x
 ora #8
 sta lit,x
 dex
 bpl :-
 jmp pr3
pr1: lda #8
: sta lit,x
 dex
 bpl :-
 ldx #63
pr2: ldy C0+192,x
 cpy #48
 bcs :+
 lda C0+256,x
 cmp #3
 beq :+
 lda plcol,y
 ora #8
 sta lit,y
: dex
 bpl pr2
pr3: lda #0
 sta nzany
; Spalten: 3 Stockwerke
 lda scol                    ; Haus und Spalte im Haus
 sta tmp
 lda scol+1
 sta tmp+1
 ldx #0
: lda tmp
 sec
 sbc #40
 tay
 lda tmp+1
 sbc #0
 bcc :+
 sta tmp+1
 sty tmp
 inx
 bne :-
: stx q0                     ; Haus
 txa
 asl
 sta q1
 asl
 adc q1
 sta q1                      ; erster Raum
 ldy tmp                     ; Spalte im Haus
 ldx #0
pr4: lda #0
 sta nz,x
 lda hide
 beq :+
 lda q0
 cmp BB
 bne :+
 lda #1
 sta nz,x
 sta nzany
: lda ctyp,y
 beq prl
 cmp #1
 beq prr
 lda #14                     ; Wand und Treppe
 sta colr,x
 sta colr+40,x
 sta colr+80,x
 bne prn
prl: sty tmp
 ldy q1
prx: lda lit,y
 sta colr,x
 lda lit+2,y
 sta colr+40,x
 lda lit+4,y
 sta colr+80,x
 ldy tmp
 jmp prn
prr: sty tmp
 ldy q1
 iny
 bne prx
prn: iny
 cpy #40
 bne :+
 ldy #0
 inc q0
 lda q1
 clc
 adc #6
 sta q1
: inx
 cpx #40
 bne pr4
; Sprites sammeln, nach y sortiert einfuegen; Startperson wandert, damit bei Gedraenge jeder drankommt
 lda #0
 sta ln
 sta nbub
 lda k_frm
 asl
 asl
 asl
 adc k_frm
 and #63
 sta i
 lda #64
 sta cnt
ps1: ldx i
 lda vxl,x                   ; Schirm-x
 sec
 sbc cam
 sta p1
 lda vxh,x
 sbc cam+1
 sta p1+1
 beq ps2
 cmp #1
 beq :+
 cmp #255
 bne psn
 lda p1
 cmp #236
 bcs ps2
psn: jmp psnext
: lda p1
 cmp #56
 bcs psn
ps2: jsr hidden
 bcs psn
 jsr seen                    ; Notizen des Ermittlers
 lda C0+256,x
 cmp #5
 bcc :+
 cmp #7
 bcc psb
 cmp #11
 beq psb
: cmp #3
 bne ps3
 lda k_frm
 and #32
 beq ps3
psb: ldy nbub                ; Blase
 cpy #16
 bcs ps3
 sta bubc,y
 lda p1+1
 lsr
 lda p1
 ror
 lsr
 lsr
 clc
 adc #1
 cmp #40
 bcs ps3
 sta bubx,y
 lda vy,x
 sec
 sbc #50
 lsr
 lsr
 lsr
 sbc #0
 sta bubr,y
 inc nbub
ps3: lda vy,x
 sta yy
 ldy ln
 cpy #40
 bcs psn
ps4: dey                     ; Einfuegen von hinten
 bmi ps5
 lda ly,y
 cmp yy
 bcc ps5
 beq ps5
 sta ly+1,y
 lda lw,y
 sta lw+1,y
 jmp ps4
ps5: iny
 lda yy
 sta ly,y
 txa
 sta lw,y
 inc ln
psnext: inc i
 lda i
 and #63
 sta i
 dec cnt
 jne ps1
; Liste kuerzen: hoechstens 8 je Zeile; Register rechnen
 ldx #0                      ; gelesen
 ldy #0                      ; behalten
pq1: cpx ln
 jeq pq9
 cpy #8
 bcc :+
 lda ly-8,y
 clc
 adc #21
 cmp ly,x
 beq :+
 bcc :+
 inx
 bne pq1
: lda ly,x
 sta ly,y
 lda lw,x
 stx q0
 sty q1
 tax
 lda vxl,x
 sec
 sbc cam
 sta tmp
 lda vxh,x
 sbc cam+1
 sta tmp+1
 lda tmp
 clc
 adc #24
 sta lx,y
 lda tmp+1
 adc #0
 and #1
 beq :+
 tya
 and #7
 tay
 lda bit8,y
 ldy q1
: sta lm,y
 jsr sprsel
 ldy q1
 sta lp,y
 txa
 and #15
 tax
 lda dress,x
 sta lc,y
 ldx q0
 inx
 iny
 bne pq1
pq9: sty ln
 rts
dress: .byte 7,13,3,1,14,5,8,15,4,7,2,13,12,1,3,14
ctyp: .byte 2,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2
; Sprite-Bild fuer Person X -> A
sprsel: lda C0+256,x
 cmp #3
 beq sslp
 cmp #10
 beq ssdd
 cmp #1
 beq sswk
 lda kind,x
 sta tmp
 lda C0+256,x
 cmp #5
 beq sstk
 cmp #6
 beq sstk
 cmp #2
 bne ssst
 lda pos                     ; arbeitet
 lsr
 lsr
 lsr
 and #1
 beq ssst
 lda #7
 bne ssgo
sstk: txa
 asl
 asl
 asl
 eor pos
 and #16
 beq ssst
 lda #6
 bne ssgo
ssst: txa
 and #4
 beq :+
 lda #3
: 
ssgo: ora tmp
 ora #$40
 rts
sslp: lda #$60
 rts
ssdd: lda #$61
 rts
sswk: lda kind,x
 sta tmp
 lda C1,x                    ; Blickrichtung wie auf dem Band
 sec
 sbc C0,x
 bmi :+
 lda #0
 beq :++
: lda #3
: sta tmp+1
 lda vxl,x
 lsr
 lsr
 lsr
 and #3
 tay
 lda walk,y
 clc
 adc tmp+1
 jmp ssgo
walk: .byte 0,1,2,1
kind: .repeat 64,k
 .if k & 1
 .byte 8
 .elseif k .mod 6 = 4
 .byte 16
 .elseif k .mod 8 = 6
 .byte 24
 .else
 .byte 0
 .endif
 .endrepeat
; ------------------------------------------------------------ Vorbereitetes zeigen (gleich nach dem Bildwechsel)
commit: lda ln
 sta fn
 tay
 beq cm2
 dey
: lda ly,y
 sta fy,y
 lda lx,y
 sta fx,y
 lda lm,y
 sta fm,y
 lda lp,y
 sta fpt,y
 lda lc,y
 sta fc,y
 dey
 bpl :-
cm2: lda #0
 sta tmp                     ; $D010
 ldx #7
cm3: cpx fn
 bcs cm4
 txa
 asl
 tay
 lda fx,x
 sta $d000,y
 lda fy,x
 sta $d001,y
 lda fpt,x
 sta SCR+$3f8,x
 lda fc,x
 sta $d027,x
 lda fm,x
 ora tmp
 sta tmp
 jmp cm5
cm4: txa
 asl
 tay
 lda #0
 sta $d001,y
cm5: dex
 bpl cm3
 lda tmp
 sta $d010
 lda #255
 sta $d015
 lda fine
 sta ifine
 ldx hr
 lda sky,x
 sta isky
; Karte: 21 Zeilen
 ldx #0
cmr: stx row
 lda maprl,x
 clc
 adc scol
 sta p1
 lda maprh,x
 adc scol+1
 clc
 adc #>map
 sta p1+1
 lda #<map
 adc p1
 sta p1
 bcc :+
 inc p1+1
: lda scrl,x
 sta p2
 sta p3
 lda scrh,x
 sta p2+1
 clc
 adc #$d8-$cc
 sta p3+1
 ldy #39
: lda (p1),y
 sta (p2),y
 dey
 bpl :-
 cpx #3
 bcc cmroof
 cpx #18
 bcs cmstr
 lda rlane,x                 ; Raeume: Farbe je Spalte
 clc
 adc #<colr
 sta p1
 lda #>colr
 adc #0
 sta p1+1
 ldy #39
: lda (p1),y
 sta (p3),y
 dey
 bpl :-
 lda nzany
 beq cmn
 ldy #39                     ; Bandschaden
: lda nz,y
 beq :+
 lda nzs+1                   ; schneller 16-Bit-Zufall
 lsr
 lda nzs
 ror
 eor nzs+1
 sta nzs+1
 ror
 eor nzs
 sta nzs
 eor nzs+1
 sta nzs+1
 and #3
 clc
 adc #NOISE
 sta (p2),y
 lda nzs
 and #7
 tax
 lda nzc,x
 sta (p3),y
: dey
 bpl :--
 bmi cmn
cmroof: lda #10
 bne :+
cmstr: ldy hr
 lda strc,y
: ldy #39
: sta (p3),y
 dey
 bpl :-
cmn: ldx row
 inx
 cpx #21
 jne cmr
; Blasen
 ldy nbub
 beq cmb9
cmb: dey
 sty i
 ldx bubr,y
 lda bubc,y
 ldy #1
 cmp #5
 bne :+
 lda #248
 bne cmb1
: cmp #3
 bne :+
 lda #250
 bne cmb1
: lda #249
 ldy #7
cmb1: sty k_col
 ldy i
 pha
 lda bubx,y
 tay
 pla
 jsr k_putc
 ldy i
 bne cmb
cmb9: ldx fol                ; Name ueber der verfolgten Person
 bmi cml9
 jsr hidden
 bcs cml9
 lda lblx
 bmi cml9
 lda lblr
 sta row
 ldy #0
: sty j
 cpy lbln
 beq cml9
 tya
 clc
 adc lblx
 cmp #40
 bcs :+
 tay
 ldx #7
 stx k_col
 lda j
 ora #240
 ldx row
 jsr k_putc
: ldy j
 iny
 bne :--
cml9: rts
nzs: .byte 17,91
nzc: .byte 1,1,3,6,0,9,1,6
strc: .byte 14,14,14,14,14,14,12,11,11,11,11,11,11,11,11,11,11,11,12,14,14,14,14,14
scrl: .repeat 21,k
 .byte <((k+2)*40)
 .endrepeat
scrh: .repeat 21,k
 .byte >(SCR+(k+2)*40)
 .endrepeat
rlane: .byte 0,0,0,0,0,0,0,0,40,40,40,40,40,80,80,80,80,80,0,0,0
lblx: .byte 0
lblr: .byte 0
lbln: .byte 0
; Namen der verfolgten Person als Zeichen 240-247
mklabel: ldx fol
 bmi mk9
 lda nname_l,x
 sta p1
 lda nname_h,x
 sta p1+1
 ldy #0
mk1: sty j
 lda (p1),y
 bmi mk8
 sta p2
 lda #0
 sta p2+1
 asl p2
 rol p2+1
 asl p2
 rol p2+1
 asl p2
 rol p2+1
 lda p2+1
 clc
 adc #>k_font
 sta p2+1
 tya
 asl
 asl
 asl
 tax
 ldy #0
: lda (p2),y
 sta $c000+240*8,x
 inx
 iny
 cpy #8
 bne :-
 ldy j
 iny
 cpy #8
 bne mk1
mk8: sty lbln
mk9: rts
lblpos: ldx fol
 bmi mk9
 lda lbln                    ; mittig ueber dem Kopf
 lsr
 sta tmp+2
 lda vxl,x
 sec
 sbc cam
 sta tmp
 lda vxh,x
 sbc cam+1
 cmp #1
 beq :+
 bcs lbno
: lsr
 lda tmp
 ror
 lsr
 lsr
 clc
 adc #2
 sec
 sbc tmp+2
 bpl :+
 lda #0
: sta lblx
 lda vy,x
 sec
 sbc #50
 lsr
 lsr
 lsr
 sbc #0
 sta lblr
 rts
lbno: lda #255
 sta lblx
 rts
; ------------------------------------------------------------ Uhrzeit aus Tick (mt) -> tbuf "21:14:20"
clock: lda mt
 sta tmp
 lda mt+1
 sta tmp+1
 ldx #0
: lda tmp
 sec
 sbc #<360
 tay
 lda tmp+1
 sbc #>360
 bcc :+
 sta tmp+1
 sty tmp
 inx
 bne :-
: txa
 sta clkh
 ldy #0
 jsr two
 ldx #0                      ; Rest 0..359 -> Minuten zu 6 Ticks
: lda tmp
 sec
 sbc #6
 tay
 lda tmp+1
 sbc #0
 bcc :+
 sta tmp+1
 sty tmp
 inx
 bne :-
: stx clkm
 txa
 ldy #3
 jsr two
 lda tmp
 clc
 adc #'0'
 sta tbuf+6
 lda #'0'
 sta tbuf+7
 lda #':'
 sta tbuf+2
 sta tbuf+5
 lda #255
 sta tbuf+8
 rts
clkm: .byte 0
clkh: .byte 0
two: ldx #'0'
: cmp #10
 bcc :+
 sbc #10
 inx
 bne :-
: pha
 txa
 sta tbuf,y
 pla
 clc
 adc #'0'
 sta tbuf+1,y
 rts
; ------------------------------------------------------------ Texthilfen: Zeile q0 aufbauen in lin, dann ausgeben
.segment "BSS"
lin: .res 41
lpos: .res 1
.segment "CODE"
lnew: ldx #39
 lda #0
: sta lin,x
 dex
 bpl :-
 sta lpos
 lda #255
 sta lin+40
 rts
.macro ADDS adr
 lda #<(adr)
 ldy #>(adr)
 jsr ladd
.endmacro
ladd: sta p1                 ; Text anhaengen (A/Y = Adresse)
 sty p1+1
 ldy #0
 ldx lpos
: lda (p1),y
 bmi :+
 cpx #40
 bcs :+
 sta lin,x
 inx
 iny
 bne :-
: stx lpos
 rts
lspc: inc lpos
 rts
.macro ADDL tab              ; Text Nr. X aus einer Liste
 lda .ident(.concat(.string(tab),"_l")),x
 ldy .ident(.concat(.string(tab),"_h")),x
 jsr ladd
.endmacro
lout: sta k_col              ; A Farbe, X Zeile
 LDW k_s,lin
 ldy #0
 jmp k_print
; ------------------------------------------------------------ Kopf- und Fusszeilen
hud: jsr lnew
 ldx mstate
 ADDL mst
 lda #7
 sta lpos
 MOVW mt,t
 jsr clock
 ADDS tbuf
 inc lpos
 inc lpos
 lda hide
 beq :+
 lda rv
 cmp #56
 beq hdk
 cmp #48
 bcs :+
 tay
 lda plb,y
 cmp BB
 bne :+
hdk: ADDS tdefekt
 jmp hdk2
: ldx rv
 cpx #56
 bcc :+
 ldx #56
: ADDL nplace
hdk2: ldx mstate
 lda mstc,x
 ldx #0
 jsr lout
; Zeitleiste: 40 Zeichen = 8640 Ticks, 216 je Zeichen
 ldx #39
: lda #80
 sta SCR+40,x
 lda #11
 sta $d828,x
 dex
 bpl :-
 LDW p1,SCR+40
 LDW p3,$d828
 MOVW mt,T0
 jsr tcol
 lda #116
 sta (p1),y
 lda #2
 sta (p3),y
 iny
 lda foundt+1
 beq :+
 MOVW mt,foundt
 jsr tcol
 lda #33+2                   ; "+" waere Kreuz: Zeichen 11
 lda #11
 sta (p1),y
 lda #10
 sta (p3),y
: MOVW mt,TC
 jsr tcol
 dey
 lda #'?'
 sta (p1),y
 lda #3
 sta (p3),y
 MOVW mt,t
 jsr tcol
 lda #87
 sta (p1),y
 lda #7
 sta (p3),y
; unten: wen sehen wir?
 jsr lnew
 ldx fol
 bpl hf1
 ADDS tfrei
 lda #15
 ldx #23
 jsr lout
 jmp hf5
hf1: ADDL nname
 lda #':'
 ldx lpos
 dex
 inx
 lda #12
 sta lin,x
 inc lpos
 inc lpos
 ldy fol
 ldx job,y
 ADDL njob
 inc lpos
 inc lpos
 ldx fol
 jsr hidden
 bcc :+
 ADDS tweg
 jmp hf2
: ldy fol
 lda C0+256,y
 tax
 ADDL nact
 inc lpos
 ldy fol
 ldx C0+384,y
 bmi hf2
 ADDL nname
hf2: lda #1
 ldx #23
 jsr lout
hf5: lda msgt                ; Notiz geht vor
 beq :+
 dec msgt
 jsr lnew
 lda msgp
 ldy msgp+1
 jsr ladd
 lda msgt
 and #8
 beq hf6
 lda #13
 bne hf7
hf6: lda #7
hf7: ldx #24
 jmp lout
: jsr lnew
 ldx fol
 bmi hf8
 jsr hidden
 bcs hf8
 ADDS ttraegt
 ldy fol
 ldx C0+320,y
 ADDL nitem
hf8: lda #21
 cmp lpos
 bcs :+
 lda lpos
: sta lpos
 lda #22
 sta lpos
 ADDS thilf
 lda #12
 ldx #24
 jsr lout
 ldx #21                     ; das Ding heller
 lda #3
: sta $d800+24*40,x
 dex
 bpl :-
 rts
tcol: ldy #0                 ; Spalte = mt/216
: lda mt
 sec
 sbc #216
 tax
 lda mt+1
 sbc #0
 bcc :+
 sta mt+1
 stx mt
 iny
 cpy #39
 bne :-
: rts
mstate: .byte 0              ; 0 Halt 1 Wiedergabe 2 zurueck 3 vor 4 << 5 >> 6 REKONSTRUKTION
mstc: .byte 12,13,10,14,2,3,2
mst_l: .byte <ms0,<ms1,<ms2,<ms3,<ms4,<ms5,<ms6
mst_h: .byte >ms0,>ms1,>ms2,>ms3,>ms4,>ms5,>ms6
ms0: .byte "HALT",$ff
ms1: .byte 95," PLAY",$ff
ms2: .byte 88," ZUR.",$ff
ms3: .byte 89," VOR",$ff
ms4: .byte 88,88,88,88,$ff
ms5: .byte 89,89,89,89,$ff
ms6: .byte "WAR SO",$ff
tdefekt: .byte "BAND BESCH[DIGT",$ff
tweg: .byte "WO IST ...?",$ff
tfrei: .byte "KAMERA FREI    FEUER+HOCH: VERFOLGEN",$ff
ttraegt: .byte "TR[GT: ",$ff
thilf: .byte "FEUER: NOTIZBUCH",$ff
; ------------------------------------------------------------ Was die Kamera sieht, schreibt der Ermittler auf (Person X)
seen: lda nohide
 beq :+
 rts
: ldy #7
: txa
 cmp sus,y
 beq sn1
 dey
 bpl :-
sn9: rts
sn1: CPW t,T0
 bcs snalib
 lda C0+320,x                ; traegt vor der Tat die passende Waffe
 cmp weap
 bne :+
 lda #4
 jsr note
: lda C0+256,x               ; streitet mit dem Opfer
 cmp #6
 bne :+
 lda C0+384,x
 cmp VV
 bne :+
 lda #32
 jsr note
: lda t                      ; zur gefragten Zeit: stimmt die Aussage?
 cmp TC
 bne sn3
 lda t+1
 cmp TC+1
 bne sn3
 lda sst,y
 cmp C0+192,x
 bne :+
 lda #2
 jmp note
: lda #1
 jmp note
sn3: CPW TC,t                ; kurz vor der Tat im oder am Haus
 bcs sn9
 sty tmp+2
 jsr vidx
 lda xbld,y
 ldy tmp+2
 cmp BB
 bne sn9
 lda #8
 jmp note
snalib: CPW t,T1
 bcs sn9
 sty tmp+2
 jsr vidx
 lda xbld,y
 ldy tmp+2
 cmp BB
 jeq sn9
 lda t                       ; eine Minute nach Beginn des Dunkels woanders
 sec
 sbc T0
 cmp #6
 jcc sn9
 cmp #20
 jcs sn9
 lda #16
note: sta tmp+2
 and evd,y
 jne sn9
 lda tmp+2
 ora evd,y
 sta evd,y
 ldx #0                      ; Bit -> Meldung
 lda tmp+2
: lsr
 bcs :+
 inx
 bne :-
: lda nmsl,x
 sta msgp
 lda nmsh,x
 sta msgp+1
 lda #130
 sta msgt
 sty tmp+2
 jsr sfxnote
 ldy tmp+2
 ldx i
 rts
nmsl: .byte <nm0,<nm1,<nm2,<nm3,<nm4,<nm5
nmsh: .byte >nm0,>nm1,>nm2,>nm3,>nm4,>nm5
nm0: .byte "NOTIERT: DIE AUSSAGE IST GELOGEN!",$ff
nm1: .byte "NOTIERT: DIE AUSSAGE STIMMT.",$ff
nm2: .byte "NOTIERT: HATTE DIE TATWAFFE!",$ff
nm3: .byte "NOTIERT: WAR KURZ VORHER AM TATORT!",$ff
nm4: .byte "NOTIERT: HAT EIN ALIBI.",$ff
nm5: .byte "NOTIERT: STRITT MIT DEM OPFER!",$ff
; ------------------------------------------------------------ das Band
tape: lda #1
 jsr setmode
 lda #1                      ; Feuer ist vielleicht noch gedrueckt: nicht als Tipp werten
 sta fhold
 sta panned
 lda #0
 sta play
 sta hold
 sta nohide
 sta msgt
 jsr mklabel
 jsr load
 jsr camjump
tloop: jsr load
 jsr camera
 jsr focus
 jsr lblpos
 jsr prepare
 jsr sound
 jsr hud
 jsr net
 jsr k_frame
 jsr commit
 jsr keys
 jmp tloop
; Raum im Blick und Nachbarraum
focus: ldx fol
 bmi :+
 ldy C0+192,x
 jmp fo2
: lda cam                    ; freie Kamera: Mitte, Erdgeschoss
 clc
 adc #148
 sta tmp
 lda cam+1
 adc #0
 asl
 asl
 asl
 sta tmp+1
 lda tmp
 lsr
 lsr
 lsr
 lsr
 lsr
 ora tmp+1
 tax
 lda xbld,x
 asl
 sta tmp
 asl
 adc tmp
 adc flane
 tay
 lda xsid,x
 cmp #1
 bne fo2
 iny
fo2: sty rv
 tya
 cmp #48
 bcs :+
 eor #1
 sta rv2
 rts
: cmp #56
 bcs :+
 and #7                      ; Strasse: nebenan das Erdgeschoss
 asl
 sta tmp
 asl
 adc tmp
 adc #4
 sta rv2
 rts
: lda #48
 sta rv2
 rts
flane: .byte 4
; Kamera folgt weich
camtgt: ldx fol
 bmi :++
 lda vxl,x
 sec
 sbc #148
 sta g
 lda vxh,x
 sbc #0
 sta g+1
 bpl :+
 lda #0
 sta g
 sta g+1
: CPI16 g,2240
 bcc :+
 LDW g,2240
: rts
camjump: ldx fol
 bmi :+
 jsr camtgt
 MOVW cam,g
: rts
camera: lda fol
 bmi :-
 jsr camtgt
 lda g
 sec
 sbc cam
 sta tmp
 lda g+1
 sbc cam+1
 bcc cmneg
 bne cmfar
 lda tmp
 cmp #200
 bcs cmfar
 lsr
 lsr
 lsr
 adc #0
 cmp #24
 bcc :+
 lda #24
: clc
 adc cam
 sta cam
 bcc :+
 inc cam+1
: rts
cmneg: cmp #255
 bne cmfarl
 lda tmp
 cmp #56
 bcc cmfarl
 sec
 ror
 sec
 ror
 sec
 ror
 clc
 adc #1
 clc
 adc cam
 sta cam
 bcs :+
 dec cam+1
: rts
cmfar: lda cam               ; weit weg: beim Spulen schneller nachziehen
 clc
 adc #48
 sta cam
 bcc camcl
 inc cam+1
 bne camcl
cmfarl: lda cam
 sec
 sbc #48
 sta cam
 bcs camcl
 dec cam+1
 bpl camcl
 lda #0
 sta cam
 sta cam+1
camcl: CPI16 cam,2240
 bcc :+
 LDW cam,2240
: rts
; ------------------------------------------------------------ Bedienung am Band
spdl: .byte 1,2,4,16,48,96
; Bandstelle um q0 vor / zurueck
fwd: lda pos
 clc
 adc q0
 sta pos
 bcc :+
 inc pos+1
: CPI16 pos,(NT-2)*4
 bcc :+
 LDW pos,(NT-2)*4
 lda #0
 sta play
: rts
rew: lda pos
 sec
 sbc q0
 sta pos
 bcs :+
 dec pos+1
 bpl :+
 bit pos+1
 lda pos+1
 cmp #$f0
 bcc :+
 lda #0
 sta pos
 sta pos+1
: rts
keys: lda #0
 sta mstate
 lda k_key
 cmp #9                      ; F5
 jeq notebook
 cmp #10                     ; F7
 bne :+
 jsr planpage
 jmp tapeback
: cmp #7
 bne :+
 jmp prevp
: cmp #8
 bne :+
 jmp nextp
: lda k_new
 and #32
 beq :+
 lda play
 eor #1
 sta play
: lda k_joy
 and #16
 bne kfire
 lda fhold
 beq ks1
 lda #0
 sta fhold
 lda panned
 bne ks1
 jmp notebook
kfire: lda fhold
 bne :+
 sta panned
 lda #1
 sta fhold
 sta fhc
 rts
: lda k_new
 and #1
 beq :+
 sta panned
 jmp nextp
: lda k_new
 and #2
 beq :+
 sta panned
 jmp prevp
: lda k_joy
 and #12
 beq kf9
 ldx #255                    ; freie Kamera
 stx fol
 stx panned
 cmp #4
 beq :+
 lda cam
 clc
 adc #6
 sta cam
 jcc camcl
 inc cam+1
 jmp camcl
: lda cam
 sec
 sbc #6
 sta cam
 bcs :+
 dec cam+1
 bpl :+
 lda #0
 sta cam
 sta cam+1
: 
kf9: rts
fhc: .byte 0
ks1: lda k_new
 and #1
 beq :+
 sta play
: lda k_new
 and #2
 beq :+
 lda #0
 sta play
: lda k_joy
 and #12
 bne ks2
 sta hold
 lda play
 beq :+
 lda #1
 sta mstate
 sta q0
 jmp fwd
: rts
ks2: pha
 lda hold
 cmp #250
 bcs :+
 inc hold
: lda hold                   ; je laenger, desto schneller
 ldx #0
 cmp #16
 bcc :+
 inx
 cmp #40
 bcc :+
 inx
 inx
 cmp #90
 bcc :+
 inx
 cmp #150
 bcc :+
 inx
: lda spdl,x
 sta q0
 pla
 and #8
 beq :+
 lda #3
 cpx #3
 bcc ks3
 lda #5
ks3: sta mstate
 lda #0
 sta play
 jmp fwd
: lda #2
 cpx #3
 bcc ks4
 lda #4
ks4: sta mstate
 lda #0
 sta play
 jmp rew
; naechste / vorige sichtbare Person
nextp: ldy #64
 ldx fol
: inx
 txa
 and #63
 tax
 jsr onscr
 bcs npset
 dey
 bne :-
 rts
prevp: ldy #64
 ldx fol
: dex
 txa
 and #63
 tax
 jsr onscr
 bcs npset
 dey
 bne :-
 rts
npset: stx fol
 jmp mklabel
onscr: lda C0+192,x          ; C=1: X ist im Bild und zu sehen
 lda vxl,x
 sec
 sbc cam
 sta tmp
 lda vxh,x
 sbc cam+1
 beq :+
 cmp #1
 bne osn
 lda tmp
 cmp #32
 bcs osn
: sty tmp+1
 jsr hidden
 ldy tmp+1
 lda #0
 rol
 eor #1
 lsr
 rts
osn: clc
 rts
tapeback: lda #1
 jsr setmode
 jsr mklabel
 lda #0
 sta hold
 lda #1
 sta fhold
 sta panned
 rts
; ============================================================ Stadtplan (Bitmap): Figuren auf die Haeuser, Licht je Raum
PB=$a000+8*320               ; Haeuser: Zeilen 8..20
planinit: lda #0
 sta p1
 lda #$a0
 sta p1+1
 ldx #32
 ldy #0
 tya
: sta (p1),y
 iny
 bne :-
 inc p1+1
 dex
 bne :-
 ldx #0
: lda #$f0
 sta planscr,x
 sta planscr+256,x
 sta planscr+512,x
 sta planscr+744,x
 inx
 bne :-
 rts
.segment "BSS"
sunx: .res 2
.segment "CODE"
; Gestirn: 6 bis 19 Uhr Sonne, sonst Mond; x aus der Zeit, Hoehe als Bogen
sun: ldx #62
: lda sundat,x
 sta sunspr,x
 lda hr
 cmp #6
 bcc :+
 cmp #19
 bcs :+
 lda #0                      ; Sonne ohne Schatten
 beq :++
: lda moondat,x
: eor sunspr,x
 sta sunspr,x
 dex
 bpl :---
 lda #$10
 sta planscr+$3f8
 lda #0
 sta $d01c
 sta $d017
 sta $d01d
 lda hr
 ldy #7
 cmp #19
 bcs su1
 cmp #6
 bcs su2
 adc #24
su1: sec
 sbc #19
 jmp su3
su2: ldy #7
 sbc #6
su3: tax
 lda sunxt,x
 sta $d000
 lda #0
 cpx #10
 rol
 sta $d010
 lda sunyt,x
 sta $d001
 sty $d027
 lda hr
 cmp #6
 bcc :+
 cmp #19
 bcc :++
: lda #15
 sta $d027
: lda #1
 sta $d01b
 sta $d015
 rts
sunxt: .repeat 14,k
 .byte <(26+k*24)
 .endrepeat
sunyt: .byte 98,90,83,78,75,73,72,72,73,75,78,83,90,98
sundat: .byte 0,0,0, 0,$7e,0, 1,$ff,$80, 3,$ff,$c0, 7,$ff,$e0, 15,$ff,$f0, 15,$ff,$f0, 31,$ff,$f8, 31,$ff,$f8, 31,$ff,$f8, 31,$ff,$f8, 31,$ff,$f8, 31,$ff,$f8, 15,$ff,$f0, 15,$ff,$f0, 7,$ff,$e0, 3,$ff,$c0, 1,$ff,$80, 0,$7e,0, 0,0,0, 0,0,0
moondat: .byte 0,0,0, 0,0,0, 0,$3f,$80, 0,$7f,$c0, 0,$ff,$e0, 1,$ff,$f0, 1,$ff,$f0, 3,$ff,$f8, 3,$ff,$f8, 3,$ff,$f8, 3,$ff,$f8, 3,$ff,$f8, 3,$ff,$f8, 1,$ff,$f0, 1,$ff,$f0, 0,$ff,$e0, 0,$7f,$c0, 0,$3f,$80, 0,0,0, 0,0,0, 0,0,0
; Hintergrund + Leute + Farben. Zustand: qsel 0 = S0 (Aufnahme), 1 = C0 (Band)
plandraw: LDW p1,plan
 LDW p2,$a000+6*320
 ldx #18
 ldy #0
: lda (p1),y
 sta (p2),y
 iny
 bne :-
 inc p1+1
 inc p2+1
 dex
 bne :-
: lda (p1),y
 sta (p2),y
 iny
 cpy #192
 bne :-
 lda #0
 ldx #47
: sta occu,x
 dex
 bpl :-
 ldx #63
pd1: stx i
 lda simdone
 beq :+
 lda vxl,x
 sta tmp
 lda vxh,x
 sta tmp+1
 lda vy,x
 ldy C0+192,x
 jmp :++
: lda S_XL,x
 sta tmp
 lda S_XH,x
 sta tmp+1
 lda S_Y,x
 ldy S_PL,x
: sta yy
 cpy #48
 bcs pd2
 lda occu,y                  ; Licht, wenn jemand wach ist
 pha
 lda simdone
 beq :+
 lda C0+256,x
 jmp :++
: lda S_AC,x
: cmp #3
 beq :+
 pla
 ora #128
 pha
: pla
 clc
 adc #1
 sta occu,y
pd2: jsr hidpl
 jcs pd9
 lsr tmp+1                   ; x/8
 ror tmp
 lsr tmp+1
 ror tmp
 lsr tmp+1
 ror tmp
 lda tmp+1
 lsr                         ; Bit 8
 lda tmp
 and #$f8
 sta p1
 lda #0
 rol
 sta p1+1
 ldy yy
 lda ovy,y
 tax
 and #7
 sta q0
 txa
 lsr
 lsr
 lsr
 tax                         ; Zeichenzeile
 lda p1
 clc
 adc bmlo,x
 sta p1
 lda p1+1
 adc bmhi,x
 sta p1+1
 lda tmp
 and #7
 tay
 lda f3l,y                   ; 3 Punkte breit
 sta q1
 lda f3r,y
 sta q2
 lda f1l,y
 sta p3
 lda f1r,y
 sta p3+1
 ldx #0
 ldy q0
pd3: lda figs,x
 beq pd4
 cmp #2
 beq :+
 lda (p1),y                  ; voll
 ora q1
 sta (p1),y
 tya
 pha
 ora #8
 tay
 lda (p1),y
 ora q2
 sta (p1),y
 pla
 tay
 jmp pd4
: lda (p1),y                 ; Mitte
 ora p3
 sta (p1),y
 tya
 pha
 ora #8
 tay
 lda (p1),y
 ora p3+1
 sta (p1),y
 pla
 tay
pd4: iny
 cpy #8
 bne :+
 lda p1
 clc
 adc #<320
 sta p1
 lda p1+1
 adc #>320
 sta p1+1
 ldy #0
: inx
 cpx #10
 bne pd3
pd9: ldx i
 dex
 jpl pd1
; Farben: Himmel Zeilen 0-9, Raeume, Strasse
 ldx hr
 lda sky,x
 sta q0
 lda skyf,x
 asl
 asl
 asl
 asl
 ora q0
 ldx #119
: sta planscr+6*40,x
 sta planscr+7*40,x
 dex
 bpl :-
 ldx #0
: sta planscr+2*40,x
 inx
 cpx #160
 bne :-
; Haus fuer Haus, Stockwerk fuer Stockwerk
 lda #0
 sta i                       ; Raum
pc1: ldx i
 ldy #$60                    ; dunkel: blau auf schwarz
 lda occu,x
 bmi :+
 lda hr
 cmp #7
 bcc pc2
 cmp #17
 bcs pc2
: lda plcol,x
 tay
pc2: lda hide
 beq :+
 lda plb,x
 cmp BB
 bne :+
 lda k_frm
 lsr
 and #1
 clc
 adc #$bc
 tay
: sty q0
 lda plb,x
 sta tmp
 asl
 asl
 adc tmp
 sta tmp                     ; Spalte = Haus*5
 txa
 ldy plb,x
: cpy #0
 beq :+
 sec
 sbc #6
 dey
 jmp :-
: sta tmp+1                  ; 0..5
 and #1
 beq :+
 lda #3
: clc
 adc tmp
 sta tmp
 lda tmp+1
 lsr
 tax
 lda flr,x
 tax
 lda #3
 sta cnt
: ldy tmp
 jsr k_atp
 lda q0
 ldy #0
 sta (p2),y
 iny
 sta (p2),y
 inx
 dec cnt
 bne :-
 inc i
 lda i
 cmp #48
 bne pc1
; Treppen und Strasse
 ldx #10
pc3: ldy #2
pc4: jsr k_atp
 lda #$6e
 sty tmp
 ldy #0
 sta (p2),y
 ldy tmp
 tya
 clc
 adc #5
 tay
 cpy #40
 bcc pc4
 inx
 cpx #19
 bne pc3
 ldx #39
 ldy hr
 lda strp,y
: sta planscr+19*40,x
 sta planscr+20*40,x
 dex
 bpl :-
 jmp sun
.segment "BSS"
occu: .res 48
.segment "CODE"
hidpl: lda hide              ; Person X im dunklen Haus nicht zeigen
 beq :+
 lda simdone
 beq :+
 stx tmp+2
 lda tmp
 pha
 jsr hidden
 pla
 sta tmp
 rts
: clc
 rts
k_atp: tya
 clc
 adc plr_l,x
 sta p2
 lda #0
 adc plr_h,x
 sta p2+1
 rts
plr_l: .repeat 25,k
 .byte <(planscr+k*40)
 .endrepeat
plr_h: .repeat 25,k
 .byte >(planscr+k*40)
 .endrepeat
bmlo: .repeat 25,k
 .byte <($a000+k*320)
 .endrepeat
bmhi: .repeat 25,k
 .byte >($a000+k*320)
 .endrepeat
flr: .byte 10,13,16
figs: .byte 2,1,2,1,1,1,1,2,1,1
f3l: .byte $e0,$70,$38,$1c,$0e,$07,$03,$01
f3r: .byte 0,0,0,0,0,0,$80,$c0
f1l: .byte $40,$20,$10,$08,$04,$02,$01,0
f1r: .byte 0,0,0,0,0,0,0,$80
skyf: .byte 11,11,11,11,11,14,1,2,2,2,2,2,2,2,2,2,2,2,2,1,14,11,11,11
strp: .byte $e6,$e6,$e6,$e6,$e6,$e6,$bc,$bc,$bc,$bf,$bf,$bf,$bf,$bf,$bf,$bf,$bf,$bc,$bc,$e6,$e6,$e6,$e6,$e6
