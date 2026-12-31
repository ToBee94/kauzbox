; Spektrum: je Halbton Korrelation mit cos und sin (Hann-Fenster, 128 Werte) ueber Quadrattabellen.
; Oktaven: 55-104 und 110-208 Hz aus 500 Hz Abtastrate, dann 1, 2 und 4 kHz.
.segment "LOWBSS"
aoct: .res 1
.segment "CODE"
ast: .byte 4,4,3,2,1
alo: .byte 0,12,24,36,48
analyse: ldx #0
 lda sub                    ; im Bild mit dem Zeichenschub bleiben die zwei tiefen Oktaven stehen
 bne an1
 ldx #2
an1: stx aoct
 ldy ast,x                   ; Mitte = (pos+LOOK)>>st
 sty t0
 clc
 lda pos
 adc #<LOOK
 sta s1
 lda pos+1
 adc #>LOOK
 sta s1+1
 lda pos+2
 adc #0
 sta s1+2
: lda s1+2
 lsr
 sta s1+2
 ror s1+1
 ror s1
 dey
 bne :-
 ldy t0
 clc
 lda s1
 adc ofl,y
 sta k_r
 lda s1+1
 adc ofh,y
 sta k_r+1
 lda s1+2
 adc ofb,y
 clc
 adc base
 sta k_r+2
 sec
 lda k_r
 sbc #64
 sta k_r
 bcs :+
 lda k_r+1
 bne an2
 dec k_r+2
an2: dec k_r+1
: LDW k_c,SEG
 LDW k_n,128
 lda #$91
 jsr dma
 ldx #47
 lda #0
: sta acc,x
 dex
 bpl :-
 lda #>sqta
 sta p1+1
 lda #>sqtb
 sta p2+1
 lda aoct
 bne :+
 jsr corr0
 jmp :++
: jsr corr1
: jsr logs
 jsr k_pump
 ldx aoct
 inx
 cpx #5
 jne an1
 rts
.macro CORR ker
 .local lo
 ldx #127
lo: lda SEG,x
 sta p1
 eor #$ff
 sta p2
 .repeat 24,i
 ldy ker+i*128,x
 lda (p1),y
 sec
 sbc (p2),y
 adc acc+i*2                 ; Uebertrag ist hier immer 1: steckt in BIAS
 sta acc+i*2
 bcc *+4
 inc acc+i*2+1
 .endrepeat
 dex
 bmi :+
 jmp lo
: rts
.endmacro
corr0: CORR KERN
corr1: CORR KERN+3072
BIAS=128*111
; Betrag und Logarithmus (16 Stufen je Oktave)
logs: ldy aoct
 lda alo,y
 sta t3
 ldx #0
lo1: ldy #0
 jsr absv
 sta s0
 sty s0+1
 inx
 inx
 jsr absv
 sta s1
 sty s1+1
 inx
 inx
 cpy s0+1                    ; groesserer Wert nach s0
 bcc lo2
 bne :+
 cmp s0
 bcc lo2
: lda s0
 ldy s1
 sta s1
 sty s0
 lda s0+1
 ldy s1+1
 sta s1+1
 sty s0+1
lo2: lsr s1+1                ; + 3/8 des kleineren
 ror s1
 lsr s1+1
 ror s1
 clc
 lda s0
 adc s1
 sta s0
 lda s0+1
 adc s1+1
 sta s0+1
 lsr s1+1
 ror s1
 clc
 lda s0
 adc s1
 sta s0
 lda s0+1
 adc s1+1
 ldy #0
 cmp #0
 beq :++
: iny
 lsr
 ror s0
 cmp #0
 bne :-
: stx t4
 ldx s0
 tya
 asl
 asl
 asl
 asl
 clc
 adc lgt,x
 ldy t3
 sta L,y
 inc t3
 ldx t4
 cpx #48
 bne lo1
 rts
absv: sec
 lda acc,x
 sbc #<BIAS
 sta t0
 lda acc+1,x
 sbc #>BIAS
 bcs :+
 eor #$ff
 tay
 lda t0
 eor #$ff
 clc
 adc #1
 bcc :++
 iny
 rts
: tay
 lda t0
: rts
