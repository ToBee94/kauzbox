; ============================================================ Klang im IRQ. SID 1: Walkman ("Abendrunde", eigene Komposition), SID 2: Fahrrad, Grillen, Effekte
sndinit: jsr k_sidoff
 ldx #mun-1
: ldy mur,x
 lda muv,x
 sta $d400,y
 dex
 bpl :-
 lda #0
 sta mph
 sta mst
 sta sxn
 sta kett
 sta gril
 rts
mur: .byte $05,$06,$02,$03, $0c,$0d,$09,$0a, $13,$14,$10,$11, $15,$16,$17,$18
     .byte $25,$26, $2c,$2d, $33,$34,$32,$36,$37,$38
muv: .byte $08,$49,$00,$08, $04,$25,$00,$03, $29,$a8,$00,$06, $00,$38,$32,$1c
     .byte $00,$20, $10,$31, $09,$a7,$08,$90,$00,$1b
mun=*-muv
dp_tick: dec mph
 jpl mu8
 lda #6                      ; 16tel = 7 Bilder, 107 Schlaege
 sta mph
 ldx mst                     ; 0-127
 txa
 lsr
 lsr
 lsr
 lsr
 tay                         ; Takt 0-7
 lda mgr,y
 sta mt0                     ; Grundton
 txa
 and #15
 tay
 lda mbass,y
 bmi mu1
 clc
 adc mt0
 jsr ton
 sta $d400
 sty $d401
 lda #$40
 sta $d404
 lda #$41
 sta $d404
mu1: lda mst                 ; Zerlegung
 and #3
 tay
 lda mst
 lsr
 lsr
 lsr
 lsr
 tax
 lda mart,x
 beq :+
 lda marp+4,y
 bne :++
: lda marp,y
: clc
 adc mt0
 adc #24
 jsr ton
 sta $d407
 sty $d408
 lda #$40
 sta $d40b
 lda #$41
 sta $d40b
 ldx mst                     ; Melodie
 lda mmel,x
 beq mu2
 bmi mu3
 jsr ton
 sta $d40e
 sty $d40f
 lda #$20
 sta $d412
 lda #$21
 sta $d412
 bne mu2
mu3: lda #$20
 sta $d412
mu2: ldx mst
 inx
 txa
 and #127
 sta mst
mu8: ldx sxn                 ; ---- Effekt auf SID 2 Stimme 3
 beq mu9
 dex
 stx sxn
 beq :+
 lda sxf
 clc
 adc sxd
 sta sxf
 sta $d42f
 lda sxw
 sta $d432
 bne mu9
: lda sxw
 and #$fe
 sta $d432
mu9: lda spd                 ; ---- Freilauf und Reifen
 beq :+
 clc
 adc kett
 sta kett
 bcc :+
 ldx #$20
 lda k_joy
 and #1
 beq *+4
 ldx #$38
 stx $d421
 lda #$80
 sta $d424
 lda #$81
 sta $d424
: inc gril                   ; ---- Grillen: je dunkler, desto lauter
 lda gril
 and #63
 cmp #24
 bcs :+
 and #3
 bne mu10
 lda clock+1
 lsr
 lsr
 lsr
 lsr
 beq mu10
 lda #$c8
 sta $d428
 lda #$10
 sta $d42b
 lda #$11
 sta $d42b
 rts
: lda #$10
 sta $d42b
mu10: rts
ton: tax
 ldy tonh,x
 lda tonl,x
 rts
mt0: .byte 0
; Effekt A: 0 Rumms 1 Wurf 2 Klingel 3 Treffer 4 Hund
klang: tax
 lda ksf,x
 sta sxf
 lda ksd,x
 sta sxd
 lda ksw,x
 sta sxw
 lda ksn,x
 sta sxn
 rts
ksf: .byte 16,20,150,40,26
ksd: .byte 255,4,0,6,253
ksw: .byte $81,$81,$15,$41,$21
ksn: .byte 10,16,22,14,8
;     Am F C G | Am F G E
mgr: .byte 9,5,12,7, 9,5,7,4
mart: .byte 0,1,1,1, 0,1,1,1          ; 0 Moll 1 Dur
marp: .byte 0,3,7,12, 0,4,7,12
mbass: .byte 0,255,0,12, 255,0,255,12, 0,255,0,12, 255,7,12,255
;     Tonnummer (0 = weiter, 255 = aus), 16 je Takt
mmel: .byte 57,0,0,60, 0,0,64,0, 62,0,60,0, 59,0,60,0
 .byte 57,0,0,0, 0,0,53,0, 57,0,60,0, 57,0,0,255
 .byte 55,0,0,60, 0,0,64,0, 67,0,64,0, 62,0,60,0
 .byte 62,0,0,0, 0,0,59,0, 62,0,0,0, 255,0,59,60
 .byte 57,0,0,60, 0,0,64,0, 69,0,67,0, 64,0,62,0
 .byte 65,0,0,0, 64,0,62,0, 60,0,57,0, 60,0,0,255
 .byte 59,0,0,62, 0,0,67,0, 65,0,64,0, 62,0,59,0
 .byte 64,0,0,0, 0,0,0,0, 56,0,59,0, 64,0,0,255
tonl: .incbin "ton.bin",0,72
tonh: .incbin "ton.bin",72,72
