; ============================================================ Zum Start stehen schon ein paar Grundstuecke: KAUZSTADT und Umgebung
.segment "DATA"
stadt: ldx #NST*4-4
st1: stx gpass
 lda stl,x
 sta hdx
 lda stl+1,x
 sta hdy
 lda stl+2,x
 pha
 lda stl+3,x
 asl
 asl
 tay
 ldx #0
: lda stn,y
 sta hdn,x
 iny
 inx
 cpx #12
 bne :-
 lda #2
 sta hdo
 pla
 bne st5
 ldx #0                      ; Stadt: Strassen am Rand und in der Mitte, sonst Tuerme
st2: txa
 and #7
 beq st3
 cmp #7
 beq st3
 txa
 and #$70
 beq st3
 cmp #$70
 beq st3
 txa                         ; Haus je 3x3
 and #7
 cmp #4
 lda #0
 rol
 sta wt0
 txa
 lsr
 lsr
 lsr
 lsr
 and #7
 cmp #4
 lda wt0
 rol
 sta wt0
 txa
 and #$88
 ora wt0
 adc hdx
 asl
 adc hdy
 tay
 lda T_RND,y
 lsr
 lsr
 lsr
 lsr
 cmp #13
 bcc :+
 sbc #5
: cmp #3
 bcs :+
 adc #3
: asl
 asl
 asl
 asl
 ora #13
 .byte $2c
st3: lda #6
 sta plb16,x
 inx
 bne st2
 beq st9
st5: cmp #2                  ; 1 Pyramide 2 Kreis aus Licht
 beq st7
 ldx #0
st6: txa
 and #15
 jsr stq
 sta wt0
 txa
 lsr
 lsr
 lsr
 lsr
 jsr stq
 cmp wt0
 bcc :+
 lda wt0
: sta wt0
 asl
 asl
 asl
 asl
 ora #3
 ldy wt0
 cpy #7
 bne :+
 lda #$be
: cpy #0
 bne :+
 lda #3
: sta plb16,x
 inx
 bne st6
 beq st9
st7: ldx #0
st8: txa
 and #15
 jsr stq
 sta wt0
 txa
 lsr
 lsr
 lsr
 lsr
 jsr stq
 clc
 adc wt0
 tay
 lda stk,y
 sta plb16,x
 inx
 bne st8
st9: jsr plput
 ldx gpass
 dex
 dex
 dex
 dex
 jpl st1
 rts
stq: cmp #8                  ; 0-15 -> 0..7..0
 bcc :+
 eor #15
: rts
stk: .byte 0,0,0,0,$41,$61,$11,2,2,2,$12,$3b,$5c,$7e,$be
NST=15
CX=135
CY=72
stl: .byte CX,CY,0,0, CX+1,CY,0,0, CX,CY+1,0,0, CX+1,CY+1,0,0, CX+1,CY-1,0,0, CX+2,CY,0,0, CX+2,CY+1,0,0
 .byte CX-3,CY+2,1,3, CX+4,CY-2,2,6, CX+3,CY+3,1,3, 60,200,1,3, 200,30,2,6, 33,96,2,6, 230,110,1,3, 90,185,0,0
stn: .byte "KAUZSTADT   "
 .byte "UHU-PYRAMIDE"
 .byte "MONDTEICH   "
.segment "CODE"
