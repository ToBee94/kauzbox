; Aufnahme vorbereiten: Rand fuellen, dann viermal halbieren (Halbbandfilter, 9 Koeffizienten)
.segment "LOWBSS"
pstg: .res 1
pblk: .res 2
psrc: .res 3
pdst: .res 3
pn: .res 3
pbars: .res 1
.segment "CODE"
; Verschiebung und Bank der Stufe X (0 Original .. 4)
ofl: .byte <OFFO,<$500,<$300,<$200,<$200
ofh: .byte >OFFO,>$500,>$300,>$200,>$200
ofb: .byte 0,8,12,14,15
c128: .byte 128
; k_n Byte mit 128 fuellen ab k_r
fill128: LDW k_c,c128
 lda k_c
 sta $df02
 lda k_c+1
 sta $df03
 lda k_r
 sta $df04
 lda k_r+1
 sta $df05
 lda k_r+2
 sta $df06
 lda k_n
 sta $df07
 lda k_n+1
 sta $df08
 lda #0
 sta $df09
 lda #$80
 sta $df0a
 lda #$90
 sta $df01
 rts
prep: ldx #4                 ; Raender leer
: stx pstg
 lda #0
 sta k_r+1
 lda #16
 sta k_r
 clc
 lda base
 adc ofb,x
 sta k_r+2
 lda ofl,x
 sec
 sbc #16
 sta k_n
 lda ofh,x
 sbc #0
 sta k_n+1
 jsr fill128
 ldx pstg
 dex
 bpl :-
 LDW k_c,MIXL                ; hinter das Ende kommt der Anfang (Schleife ohne Naht)
 lda base
 sta k_r+2
 LDW k_r,OFFO
 LDW k_n,1200
 lda #0
 sta t3
pr0: LDW k_c,MIXL
 LDW k_n,1200
 clc
 ldx t3
 lda mul4l,x
 adc #<OFFO
 sta k_r
 lda mul4h,x
 adc #>OFFO
 sta k_r+1
 lda base
 sta k_r+2
 lda #$91
 jsr dma
 ldx t3
 clc
 lda k_r
 adc len
 sta k_r
 lda k_r+1
 adc len+1
 sta k_r+1
 lda k_r+2
 adc len+2
 sta k_r+2
 lda #$90
 LDW k_n,1200
 lda #$90
 jsr dma
 inc t3
 lda t3
 cmp #4
 bne pr0
 lda len                     ; Samples je Stufe, dazu 4096 Rand
 sta pn
 clc
 lda len+1
 adc #16
 sta pn+1
 lda len+2
 adc #0
 sta pn+2
 ldx #0
pr1: stx pstg                ; ---- Stufe X -> X+1
 jsr mktap
 ldx pstg
 sec
 lda ofl,x
 sbc #8
 sta psrc
 lda ofh,x
 sbc #0
 sta psrc+1
 clc
 lda base
 adc ofb,x
 sta psrc+2
 lda ofl+1,x
 sta pdst
 lda ofh+1,x
 sta pdst+1
 clc
 lda base
 adc ofb+1,x
 sta pdst+2
 lda pn+1                    ; Bloecke zu 256
 sta pblk
 lda pn+2
 sta pblk+1
pr2: LDW k_c,INB
 ldx #2
: lda psrc,x
 sta k_r,x
 dex
 bpl :-
 LDW k_n,272
 lda #$91
 jsr dma
 jsr decim
 LDW k_c,OUTB
 ldx #2
: lda pdst,x
 sta k_r,x
 dex
 bpl :-
 LDW k_n,128
 lda #$90
 jsr dma
 inc psrc+1
 bne :+
 inc psrc+2
: clc
 lda pdst
 adc #128
 sta pdst
 bcc :+
 inc pdst+1
 bne :+
 inc pdst+2
: lda pblk
 bne :+
 dec pblk+1
: dec pblk
 lda pblk
 and #63
 bne :+
 jsr prepprog
: lda pblk
 ora pblk+1
 bne pr2
 lsr pn+2
 ror pn+1
 ror pn
 ldx pstg
 inx
 cpx #4
 jne pr1
 rts
mul4l: .byte <0,<1200,<2400,<3600
mul4h: .byte >0,>1200,>2400,>3600
; Koeffizienten-Tabellen: T[x] = (c*(x-128)+128)>>8, Stufe 0 mit 0.8
mktap: ldy #0
 lda pstg
 beq :+
 ldy #15
: LDW ptr,TAPT
 lda #5
 sta t3
mt1: lda tapa,y              ; -c*128+128 aufbauen
 sta s1
 lda tapa+1,y
 sta s1+1
 lda tapa+2,y
 sta s1+2
 sty t4
 lda s1+2                    ; c<<7 = c*256>>1
 lsr
 lda s1+1
 ror
 sta s2+2
 lda s1
 ror
 sta s2+1
 lda #0
 ror
 sta s2
 sec
 lda #128
 sbc s2
 sta s2
 lda #0
 sbc s2+1
 sta s2+1
 lda #0
 sbc s2+2
 sta s2+2
 ldy #0
mt2: lda s2+1
 sta (ptr),y
 inc ptr+1
 lda s2+2
 sta (ptr),y
 dec ptr+1
 clc
 lda s2
 adc s1
 sta s2
 lda s2+1
 adc s1+1
 sta s2+1
 lda s2+2
 adc s1+2
 sta s2+2
 iny
 bne mt2
 inc ptr+1
 inc ptr+1
 lda t4
 clc
 adc #3
 tay
 dec t3
 jne mt1
 rts
.macro TAP d,k
 ldy INB+8+(d),x
 clc
 lda s0
 adc TAPT+(k)*512,y
 sta s0
 lda s0+1
 adc TAPT+(k)*512+256,y
 sta s0+1
.endmacro
decim: ldx #0
dc1: ldy INB+8,x
 lda TAPT,y
 sta s0
 lda TAPT+256,y
 sta s0+1
 TAP -1,1
 TAP 1,1
 TAP -3,2
 TAP 3,2
 TAP -5,3
 TAP 5,3
 TAP -7,4
 TAP 7,4
 clc
 lda s0
 adc #$80
 txa
 php
 lsr
 tay
 plp
 lda s0+1
 adc #$80
 sta OUTB,y
 inx
 inx
 jne dc1
 rts
