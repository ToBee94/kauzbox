; ============================================================ Klang im IRQ: SID 1 Motor und Wind, SID 2 Melodie aus dem Grundstueck
.segment "ZEROPAGE"
sn_t: .res 1
sn_s: .res 1
sn_r: .res 1
sx_n: .res 1
sx_f: .res 2
sx_d: .res 1
sx_w: .res 1
.segment "CODE"
sndinit: jsr k_sidoff
 ldx #sntn-1
: ldy sntr,x
 lda sntv,x
 sta $d400,y
 dex
 bpl :-
 lda #0
 sta sn_t
 sta sn_s
 sta sx_n
 rts
sntr: .byte $05,$06,$04,$02,$03, $0c,$0d,$0b, $13,$14, $17,$18
      .byte $25,$26,$22,$23, $2c,$2d, $33,$34,$32,$36,$37,$38
sntv: .byte $88,$a8,$21,$00,$06, $88,$78,$81, $09,$a6, $32,$1f
      .byte $09,$66,$00,$04, $18,$47, $4a,$8a,$11,$60,$81,$1c
sntn=*-sntv
dp_tick: lda spd             ; Motor: zwei verstimmte Saegen tief, Wind = Rauschen durchs Filter
 lsr
 adc pz+1
 lsr
 sta sn_r
 lda spd
 asl
 sta $d400
 lda spd
 rol
 rol
 and #1
 adc #2
 sta $d401
 lda sn_r
 lsr
 lsr
 adc #10
 sta $d408
 lda sn_r
 lsr
 adc #16
 sta $d416
 ldx sx_n                    ; Effekt auf Stimme 3
 beq sn2
 dex
 stx sx_n
 beq sn1
 lda sx_f+1
 clc
 adc sx_d
 sta sx_f+1
 sta $d40f
 lda sx_w
 sta $d412
 bne sn2
sn1: lda sx_w
 and #$fe
 sta $d412
sn2: dec sn_t
 bpl sn9
 lda #8
 sta sn_t
 inc sn_s
 lda sn_s
 and #15
 tax
 lda mel,x
 cmp #15
 beq sn3
 clc
 adc #10
 jsr sntone
 sta $d420
 sty $d421
 lda #$40
 sta $d424
 lda #$41
 sta $d424
sn3: lda sn_s                ; Echo drei Schritte spaeter, eine Oktave hoeher
 sec
 sbc #3
 and #15
 tax
 lda mel,x
 cmp #15
 beq sn4
 clc
 adc #14
 jsr sntone
 sta $d427
 sty $d428
 lda #$10
 sta $d42b
 lda #$11
 sta $d42b
sn4: lda sn_s                ; Bass
 and #7
 bne sn9
 lda sn_s
 and #8
 beq :+
 lda #2
: jsr sntone
 sta $d42e
 sty $d42f
 lda #$10
 sta $d432
 lda #$11
 sta $d432
sn9: rts
sntone: tax
 lda noten+25,x
 tay
 lda noten,x
 rts
noten: .incbin "noten.bin"
; Effekt A starten
sfx: tax
 lda sxf,x
 sta sx_f+1
 lda sxd,x
 sta sx_d
 lda sxw,x
 sta sx_w
 lda sxn,x
 sta sx_n
 rts
;        Aufsetzen Klick Bauen Rausch Fertig Nein
sxf: .byte 30,  60,  20,  10,  40,  14
sxd: .byte 256-3,0,  4,   5,   3,   256-1
sxw: .byte $81, $11, $41, $81, $11, $21
sxn: .byte 9,   2,   5,   30,  14,  9
