; ============================================================ Bild: Hires-Streifen oben, Platten und Mischpult mehrfarbig, Texte unten. Bank 2: Schirm $8000, Bitmap $A000, Sprites $8400
SCR = $8000
BMP = $A000
SPR = $8400
PLT = $100000
.segment "DATA"
scra: .res 2                  ; $D016 je Streifen
sprx: .res 10
lrec: .res 2                  ; gezeichnete Plattenstellung
vuh: .res 2
pscr: .res 1
bz: .res 2
bk: .res 1
blin: .res 2
msgk: .res 1
helpn: .res 1
helpt: .res 1
drow: .res 1
tbuf: .res 41
.segment "CODE"
.macro BP row,col,adr
 LDW k_s,adr
 ldx #row
 ldy #col
 jsr k_bmprint
.endmacro
bmrow: .repeat 25,i
 .byte <(BMP+i*320)
 .endrepeat
bmroh: .repeat 25,i
 .byte >(BMP+i*320)
 .endrepeat
; ---- Farben: Zeile X, Spalten t0..t1-1: A = Schirm, Y = Farb-RAM
fill: sta t2
 sty t3
 txa
 pha
 lda #0
 sta ip+1
 txa
 asl
 asl
 asl
 sta ip
 asl
 rol ip+1
 asl
 rol ip+1
 adc ip
 sta ip
 sta ip2
 lda ip+1
 adc #>SCR
 sta ip+1
 clc
 adc #$d8->SCR
 sta ip2+1
 ldy t0
: lda t2
 sta (ip),y
 lda t3
 sta (ip2),y
 iny
 cpy t1
 bne :-
 pla
 tax
 rts
.macro FILL r0,r1,c0,c1,s,c
 .local l
 lda #c0
 sta t0
 lda #c1
 sta t1
 ldx #r0
l: lda #s
 ldy #c
 jsr fill
 inx
 cpx #r1+1
 bne l
.endmacro
scrini: lda #0
 sta ip
 lda #>BMP
 sta ip+1
 ldx #32
 ldy #0
 tya
: sta (ip),y
 iny
 bne :-
 inc ip+1
 dex
 bne :-
 FILL 0,0,0,40,$70,0
 .repeat 2,d
 FILL 1+d*3,1+d*3,0,20,$20,0  ; Bass
 FILL 1+d*3,1+d*3,20,40,$a0,0
 FILL 2+d*3,2+d*3,0,20,$80,0  ; Melodie
 FILL 2+d*3,2+d*3,20,40,$70,0
 FILL 3+d*3,3+d*3,0,20,$60,0
 FILL 3+d*3,3+d*3,20,40,$e0,0
 .endrepeat
 FILL 7,7,0,12,$70,0
 FILL 7,7,12,28,$10,0
 FILL 7,7,28,40,$30,0
 FILL 8,19,0,12,$bc,7
 FILL 8,19,28,40,$bc,3
 FILL 8,19,13,27,$bc,15
 FILL 8,10,12,13,$bc,10
 FILL 8,10,27,28,$bc,10
 FILL 11,13,12,13,$bc,7
 FILL 11,13,27,28,$bc,7
 FILL 14,19,12,13,$bc,5
 FILL 14,19,27,28,$bc,5
 FILL 20,21,0,40,$f0,0
 FILL 22,22,0,40,$70,0
 FILL 23,24,0,40,$c0,0
 lda #>BMP
 sta k_bmp
 BP 0,0,tx_top
 lda k_net
 cmp #2
 bne :+
 BP 0,30,tx_raum
 LDW k_s,k_room
 jsr roomtx
: lda #255
 sta lrec
 sta lrec+1
 lda #0
 sta vuh
 sta vuh+1
 sta helpn
 sta helpt
 sta scra
 sta scra+1
 sta $d015
 sta $d01c                    ; Sprites: Arme A 0/1, B 2/3, Reglerknopf 4
 sta $d01d
 sta $d01b
 lda #$0f
 sta $d017
 ldx #3
: lda #15
 sta $d027,x
 dex
 bpl :-
 lda #7
 sta $d02b
 ldx #63                      ; Knopf
 lda #0
: sta SPR+32*64,x
 dex
 bpl :-
 ldx #0
: lda #$3e
 sta SPR+32*64,x
 inx
 inx
 inx
 cpx #36
 bne :-
 lda #32+(SPR-SCR)/64
 sta SCR+$3fc
 lda #0
 sta $d020
 sta $d021
 lda $dd00
 and #$fc
 ora #1
 sta $dd00
 lda #$08                     ; Schirm $8000, Bitmap $A000
 sta $d018
 lda #$08
 sta $d016
 sei
 LDW k_irqv,irq1
 lda #57
 sta $d012
 lda #$3b
 sta $d011
 cli
 rts
roomtx: ldx #3                ; Raumcode (ASCII oder Zeichen) in tbuf
: lda k_room,x
 sta tbuf,x
 dex
 bpl :-
 lda #255
 sta tbuf+4
 BP 0,35,tbuf
 rts
tx_top: .byte "TWO DECKS",$ff
tx_raum: .byte "RAUM",$ff
; ---- Rasterkette
.macro WARTE z                ; bis Rasterzeile z; ein DMA darf uns zwei Zeilen verspaeten
 .local w
w: ldy $d012
 cpy #z
 bcc w
.endmacro
.macro WEITER z,h             ; naechster Wechsel; ist die Zeile schon vorbei (langer DMA), sofort
 lda #z
 sta $d012
 LDW k_irqv,h
 lda $d012
 cmp #z
 bcs h
 jmp k_irqx
.endmacro
irq1: lda scra
 WARTE 59
 sta $d016
 WEITER 81,irq2
irq2: lda scra+1
 WARTE 83
 sta $d016
 WEITER 105,irq3
irq3: lda #$08
 WARTE 107
 sta $d016
 WEITER 113,irq4
irq4: lda #$18
 WARTE 115
 sta $d016
 lda #209
 sta $d012
 LDW k_irqv,irq5
 ldx #0                       ; Ton: die Liste dieses Bildes
 lda qrdy
 beq i49
 stx qrdy
 cpx qn
 beq i49
: ldy qr,x
 lda qv,x
 sta $d400,y
 inx
 cpx qn
 bne :-
i49: jmp k_irqdef
irq5: lda #$08
 WARTE 211
 sta $d016
 lda #57
 sta $d012
 LDW k_irqv,irq1
 jmp k_irqx
; ============================================================ Streifen
strips: ldx #0
 jsr strip
 ldx #1
strip: stx dk
 lda ps1,x                    ; Lage in Punkten: 2 je Bild
 asl
 lda ps2,x
 rol
 sta t0
 lda ps3,x
 rol
 sta t1
 sec
 lda #0
 sbc t0
 and #7
 sta pscr
 sta scra,x
 clc
 lda t0
 adc #7
 and #$f8
 sta t0
 lda t1
 adc #0
 sta t1
 lda sbank,x
 sta t2
 txa
 asl
 adc dk
 adc #1
 sta blin                     ; erste Zeile
 ldy #0
: ldx blin
 lda bmrow,x
 sta $df02
 lda bmroh,x
 sta $df03
 lda t0
 sta $df04
 lda t1
 sta $df05
 lda t2
 sta $df06
 lda #<320
 sta $df07
 lda #>320
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 lda #$91
 sta $df01
 inc blin
 inc t2
 iny
 cpy #3
 bne :-
 lda blin
 sec
 sbc #3
 sta blin
; ---- Schlaege: bei (k*P - Lage)/8 Punkten neben der Mitte
 ldx dk
 lda btl,x
 ora bth,x
 jeq sthead
 sec
 lda #0
 sbc cphl,x
 sta bz
 lda #0
 sbc cphh,x
 sta bz+1
 lda cbtl,x
 sta bk
 ldy #5
: sec
 lda bz
 sbc btl,x
 sta bz
 lda bz+1
 sbc bth,x
 sta bz+1
 dec bk
 dey
 bne :-
 lda #11
 sta nfr
st1: lda bz+1                 ; /8 + 160 - Versatz
 cmp #$80
 ror
 sta t1
 lda bz
 ror
 lsr t1
 ror
 lsr t1
 ror
 sta t0
 lda t1
 and #$1f
 cmp #$10
 bcc :+
 ora #$e0
: sta t1
 clc
 lda t0
 adc #160
 sta t0
 lda t1
 adc #0
 sta t1
 sec
 lda t0
 sbc pscr
 sta t0
 lda t1
 sbc #0
 sta t1
 bmi st2
 beq :+
 lda t0
 cmp #64
 bcs st2
: lda bk
 and #3
 beq :+
 lda #$aa
 .byte $2c
: lda #$ff
 jsr vline
st2: ldx dk
 clc
 lda bz
 adc btl,x
 sta bz
 lda bz+1
 adc bth,x
 sta bz+1
 inc bk
 dec nfr
 bne st1
sthead: lda #160              ; Nadel in der Mitte
 sec
 sbc pscr
 sta t0
 lda #0
 sta t1
 lda #$ff
 jsr vline
 inc t0
 lda #$ff
; senkrechte Linie bei t1:t0, drei Zeilen ab blin, Muster A
vline: sta mr
 lda t0
 and #7
 tax
 lda bits,x
 sta mq
 ldx blin
 lda t0
 and #$f8
 clc
 adc bmrow,x
 sta ip
 lda bmroh,x
 adc t1
 sta ip+1
 ldx #3
vl1: ldy #7
: asl mr
 bcc :+
 inc mr
 lda (ip),y
 ora mq
 sta (ip),y
: dey
 bpl :--
 clc
 lda ip
 adc #<320
 sta ip
 lda ip+1
 adc #>320
 sta ip+1
 dex
 bne vl1
 rts
bits: .byte 128,64,32,16,8,4,2,1
; ============================================================ Platten: 64 Stellungen in der REU
mkplt: LDW ip,platte          ; Winkel und Ringe in der Reihenfolge der Bitmap: AX $6000? -> $C000 / $B000
 lda #0
 sta t0                       ; Zellzeile
 LDW mm,$a000                 ; Winkel
 LDW mm+2,$b200               ; Ring oder $80|Farbe
mk1: lda #0
 sta t1                       ; Zellspalte
mk2: lda #0
 sta t2                       ; Zeile in der Zelle
mk3: lda #0
 sta t3                       ; Punkt
mk4: lda t1
 asl
 asl
 ora t3
 sec
 sbc #24                      ; x -24..23
 ldy #0
 bcs :+
 eor #255
 ldy #1
: sta md
 sty md+1
 lda t0
 asl
 asl
 asl
 ora t2
 sec
 sbc #48
 bcs :+
 eor #255
 inc md+1
 inc md+1
: sta me                      ; y 0-47
 lda #0                       ; Zeiger = y*24 + x
 sta ip+1
 lda me
 asl
 adc me
 asl
 rol ip+1
 asl
 rol ip+1
 asl
 rol ip+1
 adc md
 bcc :+
 inc ip+1
 clc
: adc #<platte
 sta ip
 lda ip+1
 adc #>platte
 sta ip+1
 ldy #0
 lda (ip),y                   ; Winkel nach Viertel
 ldx md+1
 beq mk5
 dex
 beq :+
 dex
 beq :++
 clc                          ; links oben 128+a
 adc #128
 jmp mk5
: eor #127                    ; links unten 127-a
 jmp mk5
: eor #255                    ; rechts oben
mk5: sta (mm),y
 sta tA
 lda ip+1
 clc
 adc #>1152
 sta ip+1
 lda ip
 adc #<1152
 sta ip
 bcc :+
 inc ip+1
: lda (ip),y                  ; Halbmesser
 cmp #48
 bcc :+
 lda #$80
 bne mk8
: cmp #44
 bcc :+
 lda #10
 bne mk8
: cmp #20
 bcs :+
 lsr
 jmp mk8
: cmp #30
 beq mkm
 cmp #31
 beq mkm
 and #3                       ; Rillen, dazu zwei feste Lichtkeile
 tax
 lda tA
 and #$7f
 sec
 sbc #84
 cmp #20
 lda #$81
 bcs :+
 lda #$82
 cpx #2
 beq mk8
 lda #$81
 bne mk8
: cpx #0
 beq mk8
 lda #$80
 bne mk8
mkm: lda #11
mk8: sta (mm+2),y
 inc mm
 bne :+
 inc mm+1
: inc mm+2
 bne :+
 inc mm+3
: inc t3
 lda t3
 cmp #4
 jne mk4
 inc t2
 lda t2
 cmp #8
 jne mk3
 inc t1
 lda t1
 cmp #12
 jne mk2
 inc t0
 lda t0
 cmp #12
 jne mk1
 lda #0                       ; ---- 64 Drehungen
 sta t0
 REUA PLT
mr1: LDW mm,$a000
 LDW mm+2,$b200
 LDW ip2,$c400
mr2: ldy #0
 sty t3
mr4: lda (mm+2),y
 bmi mr6
 sta tX                       ; Ring: Muster[Ring*64 + (Winkel - Drehung)/4]
 lda t0
 asl
 asl
 sta tA
 sec
 lda (mm),y
 sbc tA
 lsr
 lsr
 sta tA
 lda tX
 lsr
 lsr
 clc
 adc #>tex
 sta ip+1
 lda tX
 lsr
 ror
 ror
 and #$c0
 ora tA
 sta ip
 sty t2
 ldy #0
 lda (ip),y
 ldy t2
mr6: and #3
 sta tA
 lda t3
 asl
 asl
 ora tA
 sta t3
 iny
 cpy #4
 bne mr4
 ldy #0
 sta (ip2),y
 inc ip2
 bne :+
 inc ip2+1
: clc
 lda mm
 adc #4
 sta mm
 bcc :+
 inc mm+1
 clc
: lda mm+2
 adc #4
 sta mm+2
 bcc :+
 inc mm+3
: lda ip2
 cmp #<($c400+1152)
 bne mr2
 lda ip2+1
 cmp #>($c400+1152)
 bne mr2
 LDW k_c,$c400
 LDW k_n,1152
 jsr k_stash
 clc
 lda k_r
 adc #<1152
 sta k_r
 lda k_r+1
 adc #>1152
 sta k_r+1
 bcc :+
 inc k_r+2
: inc t0
 lda t0
 cmp #64
 jne mr1
 rts
; Platte des Decks X in ihrer Stellung zeigen: 3/4 Bild je Stellung
record: stx dk
 lda ps1,x
 asl
 lda ps2,x
 rol
 sta t0
 lda ps3,x
 rol
 sta t1
 clc                          ; 2n + n = 3n, /4
 lda t0
 adc ps2,x
 sta t0
 lda t1
 adc ps3,x
 lsr
 ror t0
 lsr
 ror t0
 lda t0
 and #63
 cmp lrec,x
 bne :+
 rts
: sta lrec,x
 sta mm
 lda #0
 sta mm+1
 LDW md,1152
 jsr mul16
 lda dk                       ; Spalte 0 oder 28
 beq :+
 lda #224
: sta tX
 lda #8
 sta t3
 lda mm
 sta t0
 lda mm+1
 sta t1
 lda mm+2
 clc
 adc #^PLT
 sta t2
: ldy t3
 clc
 lda bmrow,y
 adc tX
 sta $df02
 lda bmroh,y
 adc #0
 sta $df03
 lda t0
 sta $df04
 lda t1
 sta $df05
 lda t2
 sta $df06
 lda #96
 sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 lda #$91
 sta $df01
 clc
 lda t0
 adc #96
 sta t0
 bcc :+
 inc t1
 bne :+
 inc t2
: inc t3
 lda t3
 cmp #20
 bne :--
 rts
; ---- Arme: Stellung 0-7 nach der Lage im Lied, abgehoben bei leerem Deck
arms: ldx #0
 jsr arm1
 ldx #1
arm1: stx dk
 lda ps3,x                    ; Seite 0-58 -> 0-7
 lsr
 lsr
 lsr
 cmp #8
 bcc :+
 lda #7
: ldy ast,x
 beq :+
 cpy #4
 bne :++
: lda #0
: asl
 sta t0                       ; Nummer des ersten Sprites
 lda dk
 beq :+
 lda #16
: clc
 adc t0
 adc #(SPR-SCR)/64
 pha
 txa
 asl
 tay
 pla
 sta SCR+$3f8,y
 clc
 adc #1
 sta SCR+$3f9,y
 tya
 asl
 tay                          ; Koordinaten
 ldx t0
 lda dk
 bne :+
 lda armx,x
 clc
 adc #24
 sta $d000,y
 lda armx+1,x
 clc
 adc #24
 sta $d002,y
 jmp :++
: sec                         ; gespiegelt: 320 - x - 24 + 24
 lda #<320
 sbc armx,x
 sta $d000,y
 lda #<320
 sbc armx+1,x
 sta $d002,y
: lda #50+66
 sta $d001,y
 lda #50+66+42
 sta $d003,y
 rts
; Reglerknopf
knob: lda xfad                ; 32 Schritte auf 88 Punkte
 asl
 clc
 adc xfad
 lsr
 clc
 adc xfad
 clc
 adc #24+111
 sta $d008
 lda #50+18*8-2
 sta $d009
 lda #0
 ldx ast
 beq :+
 ora #3
: ldx ast+1
 beq :+
 ora #12
: ora #16
 sta $d015
 lda #0                       ; x > 255 bei Deck B
 ldx $d004
 bpl :+
 ldx #0
: sta $d010
 rts
; ---- Aussteuerung: Balken in Spalte 12 und 27
vu: ldx #0
 jsr vu1
 ldx #1
vu1: lda #0
 sta t0
 lda play,x
 ora scron,x
 beq vu3
 lda ast,x
 cmp #2
 beq :+
 cmp #3
 bne vu3
: lda vulev,x
 sta t0
vu3: lda vuh,x
 sec
 sbc #3
 bcs :+
 lda #0
: cmp t0
 bcs :+
 lda t0
: sta vuh,x
 sta t0                       ; 0-96 Zeilen
 lda #96
 sec
 sbc t0
 sta t0
 lda bmrow+8
 clc
 adc vuc,x
 sta ip
 lda bmroh+8
 adc #0
 sta ip+1
 lda #0
 sta t1
 ldx #12
vu4: ldy #0
vu5: lda t1
 and #1
 beq :+
 lda #0
 beq :++
: lda t1
 cmp t0
 lda #$ff
 bcs :+
 lda #$11
: sta (ip),y
 inc t1
 iny
 cpy #8
 bne vu5
 clc
 lda ip
 adc #<320
 sta ip
 lda ip+1
 adc #>320
 sta ip+1
 dex
 bne vu4
 rts
vuc: .byte 96,216
.segment "DATA"
vulev: .res 2
.segment "CODE"
; ============================================================ Mischpult: je Bild vier Zeilen
mixer: lda #4
 sta bcnt+1
: ldx drow
 jsr mixrow
 inc drow
 lda drow
 cmp #12
 bcc :+
 lda #0
 sta drow
: dec bcnt+1
 bne :--
 rts
mixrow: stx er
 cpx #10
 jeq mixfad
 ldy #13
 lda #0
: sta tbuf,y
 dey
 bpl :-
 lda #255
 sta tbuf+14
 txa                          ; Beschriftung in der Mitte, 6 Zeichen
 asl
 sta t0
 asl
 adc t0
 tay
 ldx #0
: lda mtx,y
 sta tbuf+4,x
 iny
 inx
 cpx #6
 bne :-
 ldx #0
 jsr mval
 ldx #1
 jsr mval
 lda er
 clc
 adc #8
 tax
 ldy #13
 LDW k_s,tbuf
 jsr k_bmprint
 lda er                       ; Farben: linke und rechte Haelfte
 clc
 adc #8
 tax
 lda #13
 sta t0
 lda #17
 sta t1
 lda #0
 jsr mcol
 lda #17
 sta t0
 lda #23
 sta t1
 ldy #12
 lda er
 cmp frow
 bne :+
 ldy #1
: lda #$bc
 jsr fill
 lda #23
 sta t0
 lda #27
 sta t1
 lda #1
mcol: cmp #0                  ; X = Zeile, A = Seite
 beq :+
 ldy #3
 bne :++
: ldy #7
: cmp fside
 bne :+
 lda er
 cmp frow
 bne :+
 ldy #1
: lda #$bc
 jmp fill
mtx: .byte "MOTOR PLATTETEMPO  TON  FILTERSTIMMELOOP  MERKENSYNC  BASS        LIED  "
; Wert der Zeile er fuer Deck X nach tbuf (links 0-3, rechts 10-13)
mval: ldy #0
 txa
 beq :+
 ldy #10
: lda er
 asl
 sty t3
 tay
 lda mjt+1,y
 pha
 lda mjt,y
 pha
 ldy t3
 rts
mjt: .word mv0-1,mv1-1,mv2-1,mv3-1,mv4-1,mv5-1,mv6-1,mv7-1,mv8-1,mv9-1,mv9-1,mv11-1
mv0: lda play,x
onoff: beq :+
 lda #'A'
 sta tbuf+1,y
 lda #'N'
 sta tbuf+2,y
 rts
: lda #'A'
 sta tbuf,y
 lda #'U'
 sta tbuf+1,y
 lda #'S'
 sta tbuf+2,y
 rts
mv1: lda scron,x
 beq :+
 lda #'H'
 sta tbuf,y
 lda #'A'
 sta tbuf+1,y
 lda #'N'
 sta tbuf+2,y
 lda #'D'
 sta tbuf+3,y
: rts
mv2: lda tem,x
 jmp snum
mv3: lda pit,x
 jmp snum
mv4: lda flt,x
snum: beq sn0
 bmi :+
 pha
 lda #'+'
 bne :++
: eor #255
 clc
 adc #1
 pha
 lda #'-'
: sta tbuf,y
 pla
 ldx #'0'-1
 sec
: inx
 sbc #10
 bcs :-
 adc #10+'0'
 pha
 txa
 sta tbuf+1,y
 pla
 sta tbuf+2,y
 rts
sn0: lda #'0'
 sta tbuf+1,y
 rts
mv5: lda mute,x
 sta t0
 lda #'1'
 sta t1
: lda t1
 lsr t0
 bcc :+
 lda #'-'
: sta tbuf,y
 iny
 inc t1
 lda t1
 cmp #'4'
 bne :--
 rts
mv6: lda lpon,x
 beq :+
 clc
 adc #'0'
 sta tbuf+1,y
 rts
: jmp onoff
mv7: lda cuset,x
 beq :+
 lda #'D'
 sta tbuf,y
 lda #'A'
 sta tbuf+1,y
: rts
mv8: lda synon,x
 jmp onoff
mv9: txa                      ; wessen Bass laeuft hier?
 eor swap
 clc
 adc #'A'
 sta tbuf+1,y
 rts
mv11: lda ast,x
 beq :+
 lda dtrk,x
 clc
 adc #1
 cmp #10
 bcc :++
 sbc #10
 pha
 lda #'1'
 sta tbuf+1,y
 pla
 iny
: 
: adc #'0'
 sta tbuf+1,y
 rts
mixfad: lda #13               ; Ueberblender: Schiene
 sta t0
 lda #27
 sta t1
 ldy #12
 lda frow
 cmp #10
 bne :+
 ldy #1
: ldx #18
 lda #$bc
 jsr fill
 ldy #3
 lda #$ff
: sta BMP+18*320+13*8,y
 sta BMP+18*320+26*8,y
 iny
 cpy #5
 bne :-
 ldx #0
 ldy #0
: lda #$ff
 cpy #3
 beq :+
 cpy #4
 beq :+
 lda #0
: sta BMP+18*320+13*8,x
 inx
 iny
 cpy #8
 bne :+
 ldy #0
: cpx #112
 bne :---
 rts
; ============================================================ Textzeilen, je Bild eine
texts: inc blin+1
 lda blin+1
 and #7
 asl
 tay
 lda txj+1,y
 pha
 lda txj,y
 pha
 rts
txj: .word tx0-1,tx1-1,tx2-1,tx3-1,tx4-1,tx5-1,tx6-1,tx2-1
clrb: ldx #39                 ; Puffer leeren, A = Laenge
 lda #0
: sta tbuf,x
 dex
 bpl :-
 rts
; Namen der Lieder
tx0: jsr clrb
 ldx #0
 jsr nam12
 lda #255
 sta tbuf+12
 BP 7,0,tbuf
 jsr clrb
 ldx #1
 jsr nam12
 ldx #12                      ; rechtsbuendig
: lda tbuf-1,x
 bne :+
 dex
 bne :-
: stx t0
 lda #40
 sec
 sbc t0
 pha
 lda #255
 sta tbuf,x
 pla
 tay
 cpy #28
 beq :+
 sty t1
 LDW k_s,blanks
 ldx #7
 ldy #28
 jsr k_bmprint
 ldy t1
: ldx #7
 LDW k_s,tbuf
 jmp k_bmprint
nam12: lda ast,x
 bne :+
 rts
: lda dtrk,x
 jsr lnamp
 ldy #11
: lda (ip),y
 sta tbuf,y
 dey
 bpl :-
 rts
lnamp: sta ip                 ; A = Lied -> ip auf 12 Zeichen
 lda #0
 sta ip+1
 lda ip
 asl
 adc ip
 asl
 rol ip+1
 asl
 rol ip+1
 adc #<lname
 sta ip
 lda ip+1
 adc #>lname
 sta ip+1
 rts
blanks: .res 12,0
 .byte $ff
; BPM beider Decks
tx1: jsr clrb
 lda #255
 sta tbuf+16
 ldx #2
: lda tbpm,x
 sta tbuf+6,x
 dex
 bpl :-
 ldx #0
 ldy #0
 jsr bpmtx
 ldx #1
 ldy #10
 jsr bpmtx
 BP 7,12,tbuf
 rts
tbpm: .byte "BPM"
bpmtx: sty blin+0
 lda bten,x
 ora bten+2,x
 bne :+
 lda #'-'
 sta tbuf+2,y
 sta tbuf+3,y
 rts
: lda bten,x                  ; * rb
 sta mm
 lda bten+2,x
 sta mm+1
 lda rb0,x
 sta md
 lda rb1,x
 sta md+1
 txa
 pha
 jsr mul16
 pla
 tax
 lda rb2,x
 beq :+
 clc
 lda mm+2
 adc bten,x
 sta mm+2
 lda mm+3
 adc bten+2,x
 sta mm+3
: lda mm+2
 ldx mm+3
 jsr k_dec
 ldy blin+0
 ldx #0
: lda k_num+1,x
 cpx #0
 bne :+
 cmp #'0'
 bne :+
 lda #0
: sta tbuf,y
 iny
 inx
 cpx #4
 bne :--
 lda tbuf-1,y
 sta tbuf,y
 lda #'.'
 sta tbuf-1,y
 rts
; Zeit und Vorsprung der Rechnung
tx3: ldx #0
 ldy #0
 jsr tline
 BP 20,0,tbuf
 ldx #1
 jsr tline
 BP 20,28,tbuf
 rts
tline: stx dk
 jsr clrb
 lda #255
 sta tbuf+12
 ldx dk
 lda ast,x
 beq :+
 cmp #4
 beq :+
 ldy #0
 lda ps2,x
 sta mm
 lda ps3,x
 sta mm+1
 jsr mmss
 lda #'/'
 sta tbuf+5
 ldx dk
 lda alo,x
 sta mm
 lda ahi,x
 sta mm+1
 ldy #6
 jsr mmss
 ldx dk
 lda ast,x
 cmp #3
 beq :+
 lda #'.'                     ; rechnet noch
 sta tbuf+10
 sta tbuf+11
: rts
mmss: sty t3                  ; mm Bilder -> M:SS ab tbuf+Y
 lda #0
 sta mm+2
 sta mm+3
 sta md+1
 lda #50
 sta md
 jsr div32
 lda #60
 sta md
 jsr div32
 ldy t3
 lda mm
 clc
 adc #'0'
 sta tbuf,y
 lda #':'
 sta tbuf+1,y
 lda me
 ldx #'0'-1
 sec
: inx
 sbc #10
 bcs :-
 adc #10+'0'
 sta tbuf+3,y
 txa
 sta tbuf+2,y
 rts
; Mitte von Zeile 20: AUTO-DJ / WUNSCH
tx4: LDW k_s,txauto
 lda auton
 bne :+
 LDW k_s,txhand
: ldx #20
 ldy #14
 jmp k_bmprint
txauto: .byte "  AUTO-DJ   ",$ff
txhand: .byte "DU LEGST AUF",$ff
; Zeile 21: Wunschlied
tx5: jsr clrb
 lda #255
 sta tbuf+40
 jsr topvote
 bcc tx59
 pha
 ldx #6
: lda twun,x
 sta tbuf+10,x
 dex
 bpl :-
 pla
 jsr lnamp
 ldy #11
: lda (ip),y
 sta tbuf+18,y
 dey
 bpl :-
tx59: BP 21,0,tbuf
 rts
twun: .byte "WUNSCH:"
; Meldung oder Hilfe
tx2: lda msgn
 cmp msgk
 beq tx29
 sta msgk
 jsr clrb
 lda #255
 sta tbuf+40
 lda msgn
 beq :+
 asl
 tax
 lda msgtab-2,x
 sta ip
 lda msgtab-1,x
 sta ip+1
 ldy #0
tx21: lda (ip),y
 bmi :+
 sta tbuf,y
 iny
 bne tx21
: BP 22,0,tbuf
tx29: lda msgn
 beq :+
 lda msgt
 sec
 sbc #8
 sta msgt
 bcs :+
 lda #0
 sta msgn
: rts
tx6: lda helpt
 beq :+
 dec helpt
 rts
: lda #30
 sta helpt
 inc helpn
 lda helpn
 and #3
 asl
 asl
 tax
 lda helptab,x
 sta k_s
 lda helptab+1,x
 sta k_s+1
 txa
 pha
 ldx #23
 ldy #0
 jsr k_bmprint
 pla
 tax
 lda helptab+2,x
 sta k_s
 lda helptab+3,x
 sta k_s+1
 ldx #24
 ldy #0
 jmp k_bmprint
helptab: .word h1,h2,h1,h3,h4,h5,h4,h5
h1: .byte "STEUERN: WEITER    FEUER: SCHALTEN      ",$ff
h2: .byte "FEUER HALTEN + LINKS/RECHTS: DREHEN     ",$ff
h3: .byte "LEERTASTE BASSTAUSCH    M AUTO-DJ       ",$ff
h4: .byte "A: 1 START 2 CUE 3 SYNC 4 LOOP QWE  F1  ",$ff
h5: .byte "B: 7 START 8 CUE 9 SYNC 0 LOOP IOP  F7  ",$ff
