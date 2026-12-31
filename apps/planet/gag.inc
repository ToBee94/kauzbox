; Gag: die Augen sind zwei Monde. Die Kamera sinkt, unter dem Logo geht der Planet auf
.import au_sfx
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda ig_t
 cmp #18
 bcs gg1
 lda #0                      ; erst einmal gross gucken
 sta $cff8
 sta $cff9
 clc
 rts
gg1: bne gg2
 ldx #127                    ; Augen -> Monde
: lda moonsrcd,x
 sta $c100,x
 dex
 bpl :-
 lda #0
 sta $d01c
 lda #4
 sta $cff8
 lda #5
 sta $cff9
 lda #7
 sta $d027
 sta $d028
 lda #9
 ldx #128
 jsr au_sfx
 ldx #NGST-1                 ; Sterne
: lda gsth,x
 sta ggs+2
 lda gstl,x
 sta ggs+1
 lda #14
ggs: sta $cc00
 lda ggs+2
 clc
 adc #$0c
 sta ggc+2
 lda ggs+1
 sta ggc+1
 txa
 and #1
 tay
 lda gstc,y
ggc: sta $d800
 dex
 bpl :-
gg2: lda ig_t                ; Monde steigen langsam
 sec
 sbc #18
 cmp #100
 bcc :+
 lda #100
: sta ggr                    ; 0-100
 lsr
 lsr
 sta ggt
 lda #110
 sec
 sbc ggt
 sta $d003
 sbc ggt
 sta $d001
 lda ggr
 lsr
 lsr
 lsr
 sta ggt
 lda #156
 sec
 sbc ggt
 sta $d000
 lda #192
 clc
 adc ggt
 adc ggt
 sta $d002
 lda ggr                     ; Horizont: bis 52 Punkte hoch
 lsr
 sta ggr
 ldx #39
gg3: lda ggr
 clc
 adc #4
 sec
 sbc ggcv,x
 bcs :+
 lda #0
: sta ggt
 lda #<($cc00+24*40)
 sta 2
 lda #>($cc00+24*40)
 sta 3
 txa
 tay
 lda #7
 sta ggn
gg4: lda ggt
 beq gg5
 cmp #8
 bcc :+
 sbc #8
 sta ggt
 lda #103
 bne gg6
: adc #95
 pha
 lda #0
 sta ggt
 pla
 .byte $2c
gg5: lda #0
gg6: sta (2),y
 lda 2
 sec
 sbc #40
 sta 2
 bcs :+
 dec 3
: dec ggn
 bne gg4
 dex
 bpl gg3
 lda ig_t
 cmp #20
 bne :++
 ldx #0                      ; Farben des Bodens einmal
: lda #13
 sta $d800+18*40,x
 lda #5
 sta $d800+20*40,x
 sta $d800+21*40,x
 lda #6
 sta $d800+22*40,x
 sta $d800+23*40,x
 sta $d800+24*40,x
 lda #5
 sta $d800+19*40,x
 inx
 cpx #40
 bne :-
: lda ig_t
 cmp #90
 bne :+
 PRINT 13,9,15,ggtx
: lda ig_t
 cmp #215
 rts
ggr: .byte 0
ggt: .byte 0
ggn: .byte 0
ggcv: .repeat 40,i
 .byte ((i*2-39)*(i*2-39))/72
 .endrepeat
NGST=14
gstl: .repeat NGST,i
 .byte <($cc00+(i*83+5)-(i*83+5)/480*477)
 .endrepeat
gsth: .repeat NGST,i
 .byte >($cc00+(i*83+5)-(i*83+5)/480*477)
 .endrepeat
gstc: .byte 15,12
ggtx: .byte "KEIN KAUZ. ZWEI MONDE.",$ff
