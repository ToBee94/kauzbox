; Intro-Gag: Ratten nagen das Logo Buchstabe fuer Buchstabe weg, die Augen sehen ihnen nach
.segment "INTRO"
gagspr: .incbin "gag.bin"
gginit: .byte 0
gr_x: .byte 0,0,0,0,0,0     ; halbe Bildpunkte (x/2)
gr_r: .byte 15,17,15,17,15,17
gr_d: .byte 0,1,1,0,0,1     ; 0 nach rechts
gr_c: .byte 0,0,0,0,0,0     ; Ziel-Spalte
gr_n: .byte 0,0,0,0,0,0     ; Nagezeit
gr_w: .byte 0,24,36,58,74,88 ; Startverzoegerung
gleft: .byte 0
ggi: .byte 0
ggt: .byte 0
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda gginit
 bne gg1
 inc gginit
 ldx #0
: lda gagspr,x
 sta $c100,x
 lda gagspr+192,x
 sta $c1c0,x
 inx
 bne :-
 ldx #5
: ldy gr_d,x
 lda gsx,y
 sta gr_x,x
 lda #15
 sta $d029,x
 lda gsy,x
 sta ggt
 txa
 asl
 tay
 lda ggt
 sta $d005,y
 dex
 bpl :-
 lda #26
 sta gleft
gg1: ldx #5
gg2: stx ggi
 lda gr_w,x
 beq :+
 dec gr_w,x
 jmp gg8
: lda gr_n,x
 beq gg3
 dec gr_n,x
 bne gg4
 jsr ggeat                   ; Buchstabe weg
 ldx ggi
 jmp gg8
gg4: and #3
 bne gg8
 lda gr_n,x                  ; Kruemel
 lsr
 lsr
 clc
 adc #112
 jsr ggput
 ldx ggi
 jmp gg8
gg3: jsr ggnext               ; naechster Buchstabe in Laufrichtung vor der Nase?
 ldx ggi
 bcs gg8
 lda gr_d,x
 bne :+
 lda gr_x,x
 clc
 adc #2
 sta gr_x,x
 cmp #172
 bcc gg8
 lda #1
 sta gr_d,x
 bne gg8
: lda gr_x,x
 sec
 sbc #2
 sta gr_x,x
 cmp #6
 bcs gg8
 lda #0
 sta gr_d,x
gg8: ldx ggi                 ; zeichnen
 txa
 asl
 tay
 lda gr_x,x
 asl
 sta $d004,y
 lda #0
 rol
 beq :+
 lda ggb,x
: sta ggt
 lda ggb,x
 eor #$ff
 and $d010
 ora ggt
 sta $d010
 lda gr_n,x
 bne :+
 lda gr_x,x
 lsr
 lsr
: and #1
 sta ggt
 lda gr_d,x
 asl
 ora ggt
 ora #4
 sta $cffa,x
 dex
 jpl gg2
 lda #$ff
 sta $d015
 lda gr_x                    ; Augen folgen der ersten Ratte
 ldy #8
 cmp #72
 bcc :+
 iny
 cmp #104
 bcc :+
 iny
: lda ig_t
 and #63
 cmp #3
 bcs :+
 ldy #3
: sty $cff8
 sty $cff9
 lda gleft
 beq :+
 clc
 rts
: inc ggw                    ; fertig: kurz stehen lassen
 lda ggw
 cmp #40
 rts
ggw: .byte 0
gsx: .byte 4,174
gsy: .byte 164,180,164,180,164,180
ggb: .byte 4,8,16,32,64,128
; Buchstabe vor der Nase suchen. C=1: gefunden, gr_n gesetzt
ggnext: lda gr_x,x
 ldy gr_d,x
 clc
 adc ggnose,y                ; Nase in halben Punkten, Bildrand abgezogen
 lsr
 lsr
 cmp #40
 bcs gn0
 sta gr_c,x
 tay
 lda gr_r,x
 tax
 jsr k_at
 ldy #0
 lda (k_d),y
 beq gn0
 cmp #112                    ; da nagt schon jemand
 bcs gn0
 ldx ggi
 lda #14
 sta gr_n,x
 lda #8
 ldx #128
 jsr au_sfx
 sec
 rts
gn0: clc
 rts
ggnose: .byte 256-12+10,256-12+2
.global au_sfx
ggeat: lda #0
 dec gleft
ggput: pha
 ldx ggi
 ldy gr_c,x
 lda gr_r,x
 tax
 lda #15
 sta k_col
 pla
 jmp k_putc
