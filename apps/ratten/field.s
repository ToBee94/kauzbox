; Klangfeld: Breitensuche von allen Pfeifern durch die Gassen, auf mehrere Bilder verteilt
.segment "LOWBSS"
vN: .res 1
vE: .res 1
vS: .res 1
vW: .res 1
rads: .res NP
pcf: .res NP
pcd: .res NP
swr: .res 1
swe: .res 1
.segment "CODE"
field: lda fph
 beq fd0
 cmp #1
 jeq spread
 cmp #2
 beq fd2
 lda #13                     ; zweite Haelfte
 ldx #24
 jsr sweep
 jsr fears
 lda #0
 sta fph
 rts
fd2: lda #1
 ldx #13
 jsr sweep
 inc fph
 rts
fd0: inc fph
 dec wvt
 lda #0
 sta $bfff
 sta qr
 sta qw
 ldy #0
fdi: .repeat 7,i
 lda MT+i*256,y              ; Musik geht durch Bretter, Ratten nicht
 cmp #$80
 lda #254
 adc #0
 sta MD+i*256,y
 .endrepeat
 iny
 jne fdi
 ldx #0
fd1: stx ko
 lda pon,x
 beq fd9
 lda pph,x
 beq fd9
 lda pst,x
 bne fd9
 ldy #8                      ; Hoerweite: leise 8, laut 15 Zellen
 lda pld,x
 beq :+
 ldy #15
: tya
 sta rads,x
 lda pco,x
 tay
 asl
 asl
 asl
 asl
 sta pcf,x
 lda darkc,y
 sta pcd,x
 jsr cellof
 ldy #0
 lda (p),y
 cmp #254
 bne fd9
 tya
 sta (p),y
 ldx qw
 lda p
 sta QL,x
 lda p+1
 sta QH,x
 inc qw
 clc
 adc #>(MO-MD)
 sta p+1
 lda ko
 sta (p),y
 tax
 lda p+1
 sec
 sbc #>(MO-MF)
 sta p+1
 lda pph,x
 cmp #4
 beq :+
 lda #0
 .byte $2c
: lda #$40
 sta (p),y
fd9: ldx ko
 inx
 cpx #NP
 bne fd1
 rts
; Zelle des Pfeifers X -> p in MD, Y Spalte
cellof: lda pxh,x
 lsr
 lda pxl,x
 ror
 lsr
 lsr
 sta t0
 ldy pyy,x
 ora CLO,y
 sta p
 lda CHI,y
 ora #>MD
 sta p+1
 ldy t0
 rts
darkc: .byte 11,12,9,6,6,11,11,9,9,11,2,0,11,5,6,11
FT: .byte 0,0,0,0,0,0,0,0
 .byte $84,$85,$86,$87,$80,$81,$82,$83
 .byte $90,$91,$92,$93,$94,$95,$96,$97
 .byte $84,$85,$86,$87,$80,$81,$82,$83
 .byte $40,$40,$40,$40,$40,$40,$40,$40
spread: lda #150
 sta bcntr
sp1: ldx qr
 cpx qw
 bne :+
 lda #2
 sta fph
 rts
: inc qr
 lda QL,x
 sec
 sbc #65
 sta p
 sta pt
 sta q
 lda QH,x
 sbc #0
 sta p+1
 clc
 adc #>(MO-MD)
 sta pt+1
 sec
 sbc #>(MO-MF)
 sta q+1
 ldy #65
 lda (pt),y
 sta own
 tax
 lda (p),y
 sta ko                      ; bisherige Entfernung
 cmp rads,x
 bcs sp9
 adc #1
 sta dd
 lda pph,x
 asl
 asl
 asl
 sta ph
 ldy #1
 lda (p),y
 sta vN
 cmp #254
 bne :+
 ldx #0
 jsr visit
: ldy #66
 lda (p),y
 sta vE
 cmp #254
 bne :+
 ldx #2
 jsr visit
: ldy #129
 lda (p),y
 sta vS
 cmp #254
 bne :+
 ldx #4
 jsr visit
: ldy #64
 lda (p),y
 sta vW
 cmp #254
 bne :+
 ldx #6
 jsr visit
: lda ko                     ; schraeg nur jeden zweiten Schritt: ergibt runde Wellen
 lsr
 bcs spd
sp9: dec bcntr
 jne sp1
 rts
spd: ldy #2
 lda vN
 ora vE
 ldx #1
 jsr diag
 ldy #130
 lda vS
 ora vE
 ldx #3
 jsr diag
 ldy #128
 lda vS
 ora vW
 ldx #5
 jsr diag
 ldy #0
 lda vN
 ora vW
 ldx #7
 jsr diag
 jmp sp9
diag: cmp #255               ; Ecke versperrt?
 beq vi9
 lda (p),y
 cmp #254
 bne vi9
visit: lda dd
 sta (p),y
 lda own
 sta (pt),y
 txa
 ora ph
 tax
 lda FT,x
 cpx #24
 bcc vi1
 cpx #32
 bcs vi1
 sta t0                      ; nagen: Richtung zur Barrikade
 lda q+1
 pha
 sec
 sbc #>(MF-MG)
 sta q+1
 lda (q),y
 cmp #8
 bcc :+
 lda t0
 .byte $2c
: ora #$a0
 sta t0
 pla
 sta q+1
 lda t0
vi1: sta (q),y
 ldx qw
 inc qw
 tya
 clc
 adc p
 sta QL,x
 lda p+1
 adc #0
 sta QH,x
vi9: rts
; Zeilen A..X-1: Feld leeren, wo nichts klingt, und die Gassen faerben
sweep: sta swr
 stx swe
sw1: ldx swr
 lda RWL,x
 sta p
 sta pt
 sta q
 sta qo
 sta s0
 lda RWH,x
 ora #>MD
 sta p+1
 clc
 adc #>(MO-MD)
 sta s0+1
 lda RWH,x
 ora #>MF
 sta qo+1
 lda RWH,x
 clc
 adc #>MC
 sta q+1
 lda ROWL-1,x
 sta d0
 lda ROWH-1,x
 sta d0+1
 ldy #39
sw2: lda (p),y
 cmp #254
 bcc swv
 bne sw3
 lda #0
 sta (qo),y
 lda (q),y
 tax
 and #$0f
 bne :+
 txa
 ora dawn
 tax
: txa
 sta (d0),y
sw3: dey
 bpl sw2
 inc swr
 lda swr
 cmp swe
 bne sw1
 rts
swv: adc wvt
 and #7
 sta t0
 lda (s0),y
 tax
 lda (q),y
 cmp #$e6
 beq swa
 cmp #$89
 beq sw3
 and #$0f
 sta t1
 bne :+
 lda dawn
 sta t1
: lda t0
 bne :+
 lda pcd,x
 sta t1
: lda pcf,x
 ora t1
 sta (d0),y
 bne sw3
swa: lda t0                  ; Wasser: die Welle glitzert
 bne :+
 lda #$36
 sta (d0),y
 bne sw3
: lda #$e6
 sta (d0),y
 bne sw3
RWL: .repeat 25,i
 .byte <(i*64)
.endrepeat
RWH: .repeat 25,i
 .byte >(i*64)
.endrepeat
; Schreck um Katzen und geschnappte Pfeifer: 7x7 Zellen, Richtung weg davon
fears: ldx #NE-1
fe1: stx ko
 lda ekd,x
 cmp #1
 bne fe2
 lda exh,x
 lsr
 lda exl,x
 ldy eyy,x
 jsr fear
fe2: ldx ko
 dex
 bpl fe1
 ldx #NP-1
fe3: stx ko
 lda pon,x
 beq fe4
 lda pst,x
 cmp #70
 bcc fe4
 lda pxh,x
 lsr
 lda pxl,x
 ldy pyy,x
 jsr fear
fe4: ldx ko
 dex
 bpl fe3
 rts
fear: ror                    ; C:A = x, Y = Zeile
 lsr
 lsr
 ora CLO,y
 sec
 sbc #<(3*64+3)
 sta q
 lda CHI,y
 ora #>MF
 sbc #>(3*64+3)
 sta q+1
 ldx #0
fr1: ldy #0
 lda q+1
 cmp #>MF
 bcc fr3
 cmp #>MF+6
 bcs fr3
fr2: lda AWAY,x
 cmp #255
 beq :+
 sta (q),y
: inx
 iny
 cpy #7
 bne fr2
 beq fr4
fr3: txa
 clc
 adc #7
 tax
fr4: lda q
 clc
 adc #64
 sta q
 bcc :+
 inc q+1
: cpx #49
 bne fr1
 rts
; Richtungsfeld zu den Barrikaden (beim Start und nach jedem Durchbruch)
gnawmap: lda #0
 sta gdirty
 sta qr
 sta qw
 lda #>MT
 sta p+1
 lda #>MG
 sta q+1
 lda #0
 sta p
 sta q
 tay
gm1: lda (p),y
 and #$c0
 bne :+
 lda #255
 sta (q),y
 bne gm2
: and #$40
 beq gm2
 ldx qw
 tya
 sta QL,x
 lda q+1
 sta QH,x
 inc qw
gm2: iny
 bne gm1
 inc p+1
 inc q+1
 lda q+1
 cmp #>MG+7
 bne gm1
gm3: ldx qr
 cpx qw
 bne :+
 rts
: inc qr
 lda QL,x
 sec
 sbc #65
 sta q
 lda QH,x
 sbc #0
 sta q+1
 ldx #7
gm4: ldy gmo,x
 lda (q),y
 cmp #255
 bne gm5
 lda gmd,x
 sta (q),y
 stx t0
 ldx qw
 inc qw
 tya
 clc
 adc q
 sta QL,x
 lda q+1
 adc #0
 sta QH,x
 ldx t0
gm5: dex
 bpl gm4
 jmp gm3
gmo: .byte 0,2,130,128,64,129,66,1
gmd: .byte 3,5,7,1,2,0,6,4
; k_rnd allein wiederholt sich beim Ziehen von Koordinaten; zusammen mit einem 8-Bit-Zaehler Periode 2^24
rand: jsr k_rnd
 sta rnx_
 lda rny_
 asl
 asl
 clc
 adc rny_
 clc
 adc #$35
 sta rny_
 eor rnx_
 rts
rnx_: .byte 0
rny_: .byte 0
