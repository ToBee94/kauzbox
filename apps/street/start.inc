mathinit: ldx #0             ; f(i)=i*i/4 und f(i-255)
 stx p1
 stx t0
 stx t1
 stx t2
 lda #>SQ1L                  ; i*i als 24 Bit: t0..t2, Zuwachs 2i+1
 sta p1+1
 lda #0
 sta t3                      ; i
 sta t4
mi1: ldy t3
 lda t4
 clc
 adc #>SQ1L
 sta p1+1
 lda t2                      ; /4
 lsr
 sta t5
 lda t1
 ror
 sta mlo
 lda t0
 ror
 lsr t5
 ror mlo
 ror
 sta (p1),y
 lda p1+1
 clc
 adc #>(SQ1H-SQ1L)
 sta p1+1
 lda mlo
 sta (p1),y
 lda t3                      ; += 2i+1
 asl
 sta p2
 lda t4
 rol
 sta p2+1
 sec
 lda t0
 adc p2
 sta t0
 lda t1
 adc p2+1
 sta t1
 bcc :+
 inc t2
: inc t3
 bne mi1
 inc t4
 lda t4
 cmp #2
 bne mi1
 ldx #0                      ; SQ2[i] = SQ1[|i-255|]
: txa
 eor #$ff
 tay
 lda SQ1L,y
 sta SQ2L,x
 lda SQ1H,y
 sta SQ2H,x
 lda SQ1L+1,x
 sta SQ2L+$100,x
 lda SQ1H+1,x
 sta SQ2H+$100,x
 inx
 bne :-
 ldx #24                     ; hohe Zeigerhaelften
: lda #>SQ1L
 sta mS+1,x
 lda #>SQ1H
 sta mS+3,x
 lda #>SQ2L
 sta mS+5,x
 lda #>SQ2H
 sta mS+7,x
 txa
 sec
 sbc #8
 tax
 bcs :-
 rts
; ---------------- Entpacken: p1 Quelle, p2 Ziel. 0nnnnnnn = n+1 Bytes roh, 1nnnnnnn lo hi = n+3 Bytes von Ziel-Abstand, $ff = Ende
auspacken: ldy #0
 lda (p1),y
 bmi ap3
 tax
 inx
 stx t0
 iny
: lda (p1),y
 dey
 sta (p2),y
 iny
 iny
 dex
 bne :-
 lda t0
 jsr apz
 inc t0
 lda t0
ap2: clc
 adc p1
 sta p1
 bcc auspacken
 inc p1+1
 bne auspacken
ap3: cmp #$ff
 beq ap9
 and #$7f
 clc
 adc #3
 sta t0
 iny
 sec
 lda p2
 sbc (p1),y
 sta p3
 iny
 lda p2+1
 sbc (p1),y
 sta p3+1
 ldy #0
: lda (p3),y
 sta (p2),y
 iny
 cpy t0
 bne :-
 lda t0
 jsr apz
 lda #3
 bne ap2
apz: clc
 adc p2
 sta p2
 bcc ap9
 inc p2+1
ap9: rts
