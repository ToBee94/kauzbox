; Gag: der Kauz sitzt auf einer Laterne. Sie geht an, er kneift die Augen zusammen
.import au_sfx
GS=$cc00
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda ig_t
 cmp #30
 bcs gg3
 tay                         ; Mast waechst von unten: Zeile 24-ig_t/2
 lsr
 cmp #14
 bcs gg1
 eor #$ff
 sec
 adc #24
 tax
 lda ggzl,x
 sta 2
 lda ggzh,x
 sta 3
 ldy #29
 lda #79
 sta (2),y
 lda 3
 clc
 adc #$0c
 sta 3
 lda #11
 sta (2),y
gg0: clc
 rts
gg1: ldx #14                 ; Ausleger und Lampenkopf
: lda #67
 sta GS+11*40+15,x
 lda #11
 sta $d800+11*40+15,x
 dex
 bpl :-
 ldx #5
: lda #79
 sta GS+12*40+17,x
 lda #11
 sta $d800+12*40+17,x
 dex
 bpl :-
 clc
 rts
gg3: cmp #50                 ; Flackern
 bcc gg0
 beq ggan
 cmp #54
 beq ggaus
 cmp #58
 beq ggan
 cmp #60
 beq ggaus
 cmp #66
 beq ggfest
 cmp #100
 bne :+
 PRINT 21,7,7,ggtx
: lda ig_t
 cmp #70
 bcc :+
 ldx #2                      ; blinzeln, spaeter vorsichtig ein Auge auf
 stx $cff9
 cmp #150
 bcc *+4
 ldx #1
 stx $cff8
: lda ig_t
 cmp #220
 rts
ggan: lda #7
 .byte $2c
ggaus: lda #11
 ldx #5
: sta $d800+12*40+17,x
 dex
 bpl :-
 lda #8
 ldx #110
 jsr au_sfx
 clc
 rts
ggfest: jsr ggan
 lda #3
 sta $cff8
 sta $cff9
 lda #13                     ; Lichtkegel: nur leere Felder, Zeile fuer Zeile breiter
 sta ggn
gg5: ldx ggn
 lda ggzl,x
 sta 2
 sta 4
 lda ggzh,x
 sta 3
 clc
 adc #$0c
 sta 5
 txa
 sec
 sbc #13
 sta ggt
 lda #17
 sec
 sbc ggt
 tay
 lda ggt
 asl
 adc #6
 tax
gg6: lda (2),y
 bne gg7
 lda #112
 cpx #0
 beq gg8
 sta (2),y
 lda #7
 sta (4),y
 bne gg8
gg7: cmp #79
 beq gg8
 lda #1
 sta (4),y
gg8: iny
 dex
 bne gg6
 inc ggn
 lda ggn
 cmp #25
 bne gg5
 clc
 rts
ggn: .byte 0
ggt: .byte 0
ggzl: .repeat 25,i
 .byte <(GS+i*40)
 .endrepeat
ggzh: .repeat 25,i
 .byte >(GS+i*40)
 .endrepeat
ggtx: .byte "LATERNE AN: AB HEIM!",$ff
