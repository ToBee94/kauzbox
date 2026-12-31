; ============================================================ Der Planet entsteht (nur beim Start, liegt im spaeteren Bitmap-Bereich)
; 16x16 Zufallswerte, sechsmal verdoppelt mit immer kleineren Stoerungen -> 1024x1024 im REU. Gleiches Verfahren in planet-karte.js
gA=$8000                     ; Zeile r (bis 1025)
gB=$8500
g0=$9000                     ; zwei Ergebniszeilen
g1=$9400
gR0=$9800                    ; Zeile 0 der Quelle (fuer den Umlauf)
gD=$9e00                     ; Stoerungen, doppelt
GS=$200000                   ; Zwischenkarten
GT=$280000
.segment "DATA"
gseed: .word SEED2
grand: lda gseed             ; x = x*5+$3113 -> A = oberes Byte
 sta wt0
 lda gseed+1
 sta wt1
 asl wt0
 rol wt1
 asl wt0
 rol wt1
 clc
 lda gseed
 adc wt0
 sta gseed
 lda gseed+1
 adc wt1
 sta gseed+1
 clc
 lda gseed
 adc #$13
 sta gseed
 lda gseed+1
 adc #$31
 sta gseed+1
 rts
gn: .word 16
gamp: .byte 64
gsrc: .res 3
gdst: .res 3
grow: .word 0
gpass: .byte 0
; k_n = Laenge, k_c, REU aus 3-Byte-Zeiger X (0 gsrc 3 gdst), danach weiterzaehlen
gptr: stx wt2
 lda gsrc,x
 sta k_r
 lda gsrc+1,x
 sta k_r+1
 lda gsrc+2,x
 sta k_r+2
 rts
gadv: ldx wt2
 clc
 lda gsrc,x
 adc k_n
 sta gsrc,x
 lda gsrc+1,x
 adc k_n+1
 sta gsrc+1,x
 lda gsrc+2,x
 adc #0
 sta gsrc+2,x
 rts
.macro SETR p,v
 lda #<(v)
 sta p
 lda #>(v)
 sta p+1
 lda #^(v)
 sta p+2
.endmacro
genesis: ldx #0                     ; 16x16
: jsr grand
 lsr
 clc
 adc #64
 sta gA,x
 inx
 bne :-
 LDW k_c,gA
 REUA GS
 LDW k_n,256
 jsr k_stash
ge1: jsr gmsg
 ldx #0                      ; Stoerung dieser Stufe
 lda gamp
 lsr
 sta wt1
: lda gamp
 sec
 sbc #1
 and T_RND,x
 sec
 sbc wt1
 sta gD,x
 sta gD+$100,x
 inx
 bne :-
 lda gpass
 and #1
 bne :+
 SETR gsrc,GS
 SETR gdst,GT
 jmp :++
: SETR gsrc,GT
 SETR gdst,GS
: lda gpass
 cmp #5
 bne :+
 SETR gdst,R_C
: MOV2 k_n,gn
 LDW k_c,gA
 ldx #0
 jsr gptr
 jsr k_fetch
 LDW k_c,gR0
 jsr k_fetch
 ldx #0
 stx wt2
 jsr gadv
 LDW grow,0
ge2: inc grow
 bne :+
 inc grow+1
: MOV2 k_n,gn
 LDW k_c,gB
 ldx #0
 jsr gptr
 lda grow                    ; letzte Zeile: wieder Zeile 0
 cmp gn
 lda grow+1
 sbc gn+1
 bcc :+
 jsr k_wrap
 jmp :++
: jsr k_fetch
 jsr gadv
: jsr gline
 MOV2 k_n,gn
 asl k_n
 rol k_n+1
 LDW k_c,g0
 ldx #3
 jsr gptr
 jsr k_stash
 jsr gadv
 LDW k_c,g1
 ldx #3
 jsr gptr
 jsr k_stash
 jsr gadv
 ldx #0                      ; B -> A
: lda gB,x
 sta gA,x
 lda gB+$100,x
 sta gA+$100,x
 inx
 bne :-
 lda grow
 and #7
 bne :+
 jsr k_pump
: lda grow
 cmp gn
 lda grow+1
 sbc gn+1
 jcc ge2
 asl gn
 rol gn+1
 lda gamp
 lsr
 cmp #2
 bcs :+
 lda #2
: sta gamp
 inc gpass
 lda gpass
 cmp #6
 beq :+
 jmp ge1
: jmp gcolor
k_wrap: ldx #0
: lda gR0,x
 sta gB,x
 lda gR0+$100,x
 sta gB+$100,x
 inx
 bne :-
 rts
; gA,gB -> g0,g1
gline: jsr grand
 sta go0
 jsr grand
 sta go1
 jsr grand
 sta go2
 lda gn                      ; Umlauf: A[n]=A[0]
 clc
 adc #<gA
 sta ptr
 lda gn+1
 adc #>gA
 sta ptr+1
 ldy #0
 lda gA
 sta (ptr),y
 lda ptr+1
 clc
 adc #>(gB-gA)
 sta ptr+1
 lda gB
 sta (ptr),y
 lda gn                      ; Stuecke zu 128
 ldx gn+1
 bne :+
 cmp #128
 bcs :+
 sta gi3+1
 lda #1
 bne :++
: lda #128
 sta gi3+1
 lda gn
 asl
 lda gn+1
 rol
: sta wt3
 lda #0
 sta wt2
gl1: lda wt2                 ; Quelle + 128*Stueck, Ziel + 256*Stueck
 lsr
 sta wt1
 lda #0
 ror
 sta ga1+1
 sta ga4+1
 sta gb1+1
 ora #1
 sta ga2+1
 sta gb2+1
 lda ga1+1
 sta gb3+1
 lda #>gA
 clc
 adc wt1
 sta ga1+2
 sta ga2+2
 sta ga4+2
 lda #>gB
 clc
 adc wt1
 sta gb1+2
 sta gb2+2
 sta gb3+2
 lda #>g0
 clc
 adc wt2
 sta gz0+2
 sta gz1+2
 lda #>g1
 clc
 adc wt2
 sta gz2+2
 sta gz3+2
 lda go0
 sta gd0+1
 lda go1
 sta gd1+1
 lda go2
 sta gd2+1
 ldx #0
 ldy #0
gi1:
ga1: lda gA,x
gz0: sta g0,y
 clc
ga2: adc gA+1,x
 ror
 sta wt0
 clc
gd0: adc gD,x
gz1: sta g0+1,y
gb1: lda gB,x
 clc
ga4: adc gA,x
 ror
 clc
gd1: adc gD,x
gz2: sta g1,y
gb3: lda gB,x
 clc
gb2: adc gB+1,x
 ror
 clc
 adc wt0
 ror
 clc
gd2: adc gD,x
gz3: sta g1+1,y
 iny
 iny
 inx
gi3: cpx #128
 bne gi1
 lda go0
 eor #128
 sta go0
 lda go1
 eor #128
 sta go1
 lda go2
 eor #128
 sta go2
 inc wt2
 dec wt3
 jne gl1
 rts
go0: .byte 0
go1: .byte 0
go2: .byte 0
; Rohhoehen R_C (werden ueberschrieben) -> Hoehen R_H und Farben R_C
gcolor: jsr gmsg
 SETR gsrc,R_C
 SETR gdst,R_H
 LDW grow,0
gc1: LDW k_n,1024
 LDW k_c,gA
 ldx #0
 jsr gptr
 jsr k_fetch
 jsr gadv
 lda gA+1023
 sta gA-1
.repeat 4,p
.scope
 ldx #0
a1: ldy gA+p*256,x
 lda gshape,y
 sta g0+p*256,x
 cpy #SEA
 bcs :+
 lda gmatA,y                 ; Wasser
 bcc a2
: tya
 sec
 sbc gA+p*256-1,x
 sta wt1
 lda gA+((p+2)&3)*256,x      ; andere Seite des Planeten bestimmt den Bewuchs
 cmp #SEA
 lda T_RND,x                 ; ausgefranste Grenzen
 and #3
 bcs :+
 adc gA+p*256,x
 tay
 lda gmatA,y
 jmp :++
: clc
 adc gA+p*256,x
 tay
 lda gmatB,y
: ldy wt1                    ; Licht von links
 clc
 adc gslope,y
a2: sta g1+p*256,x
 inx
 jne a1
.endscope
.endrepeat
 LDW k_c,g0
 ldx #3
 jsr gptr
 jsr k_stash
 LDW k_c,g1
 lda k_r+2
 ora #$10
 sta k_r+2
 jsr k_stash
 jsr gadv
 inc grow
 bne :+
 inc grow+1
: lda grow
 and #3
 bne :+
 jsr k_pump
 lda grow
: and #31
 bne :+
 jsr gmap
: lda grow+1
 cmp #4
 jne gc1
; Verzeichnis leer
 ldx #0
 txa
: sta g0,x
 inx
 bne :-
 LDW k_c,g0
 REUA R_IX
 LDW k_n,256
 ldy #2
: ldx #0
: txa
 pha
 tya
 pha
 jsr k_stash
 inc k_r+1
 pla
 tay
 pla
 tax
 inx
 bne :-
 inc k_r+2
 dey
 bne :--
 rts
; eine Zeile der Karte auf den Textschirm: Zeilen 0-31 -> hier 1024/32 = 32 Zeilen zu 1 Halbzeichen? 25 reichen: jede 5. faellt weg
gmap: lda grow+1
 sta wt1
 lda grow
 lsr wt1
 ror
 lsr wt1
 ror
 lsr
 lsr
 lsr                         ; 0-31
 tax
 lda gmrow,x
 bmi gm9
 tax
 ldy #4
 jsr k_at
 lda k_d
 sta ptr
 lda k_d+1
 clc
 adc #$0c                    ; $CC -> $D8
 sta ptr+1
 ldx #0
 ldy #0
gm1: stx wt0
 lda #>g1
 sta wt3
 txa                         ; x*32
 asl
 asl
 asl
 asl
 rol wt1
 asl
 rol wt1
 sta wt2
 lda wt1
 and #3
 clc
 adc #>g1
 sta wt3
 ldy #0
 lda (wt2),y
 pha
 lsr
 lsr
 lsr
 tay
 lda gmcol,y
 sta wt1
 pla
 and #7
 tay
 lda gmchr,y
 ldy wt0
 sta (k_d),y
 lda wt1
 sta (ptr),y
 ldx wt0
 inx
 cpx #32
 bne gm1
gm9: rts
gmrow: .repeat 32,i
 .if (i&1)=0
 .byte 5+((i/2+15)&15)
 .else
 .byte $ff
 .endif
 .endrepeat
gmcol: .byte 6,5,5,8,1,8,12,10,6,4,4,15,4,3,12,7
gmchr: .byte 113,114,116,118,79,79,79,79
gmsg: ldx gpass
 lda gmsl,x
 sta k_s
 lda gmsh,x
 sta k_s+1
 lda #15
 sta k_col
 ldx #23
 ldy #1
 jmp k_print
gmsl: .byte <gt0,<gt1,<gt2,<gt3,<gt4,<gt5,<gt6
gmsh: .byte >gt0,>gt1,>gt2,>gt3,>gt4,>gt5,>gt6
gt0: .byte "URKNALL ...                           ",$ff
gt1: .byte "KONTINENTE WERDEN AUSGEROLLT          ",$ff
gt2: .byte "BERGE WERDEN GEKNETET                 ",$ff
gt3: .byte "BUCHTEN WERDEN ANGEKNABBERT           ",$ff
gt4: .byte "STEINE WERDEN EINZELN HINGELEGT       ",$ff
gt5: .byte "DER KAUZ PRUEFT DIE AUSSICHT          ",$ff
gt6: .byte "JETZT NOCH FARBE DRAUF                ",$ff
gshape: .incbin "gen.bin",0,256
gmatA: .incbin "gen.bin",256,256
gmatB: .incbin "gen.bin",512,256
gslope: .incbin "gen.bin",768,256
.segment "PAGED"
