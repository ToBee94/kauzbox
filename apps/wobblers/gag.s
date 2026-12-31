; Gag: das Logo stolpert auf wackligen Beinen ins Bild und faellt um
.global au_sfx
gspr: .incbin "gagspr.bin"
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda ig_t
 cmp #2
 bcs gg1
 ldx #0                       ; Beine bereitlegen
: lda gspr,x
 sta $c100,x
 lda gspr+128,x
 sta $c180,x
 inx
 bne :-
 ldx #3
: lda #10
 sta $d029,x
 dex
 bpl :-
 lda #0
 sta gvy
 clc
 rts
gg1: cmp #235
 bcc :+
 lda #$08
 sta $d016
 lda #3
 sta $d015
 sec
 rts
: jsr gclr
 lda ig_t
 cmp #128
 jcs gfall
; ---- laufen: Weg aus der Tabelle, 0-216 Punkte (Logo rechts bis Spalte 12)
 tax
 cpx #110
 bcc :+
 ldx #110
: txa
 asl                          ; 2 Punkte je Bild + Stolpern
 sta gx
 txa
 lsr
 lsr
 lsr
 and #7
 tay
 lda gst,y
 clc
 adc gx
 sta gx
 cpx #110
 bcc :+
 lda ig_t                     ; am Ziel: schwanken
 lsr
 and #3
 tay
 lda gsw,y
 clc
 adc #212
 sta gx
: lda gx                      ; fein scrollen
 and #7
 ora #$08
 sta $d016
 lda gx
 lsr
 lsr
 lsr
 sec
 sbc #15                      ; linke Spalte des Logos (-15..12)
 sta gcol
 ldx #0
gl1: stx gi_
 txa                          ; jeder Buchstabe huepft eine Zeile im Takt
 clc
 adc gcol
 bmi gl2
 cmp #40
 bcs gl2
 tay
 lda ig_t
 lsr
 lsr
 adc gi_
 and #7
 cmp #1
 lda #15
 sbc #0
 tax
 lda #7
 sta k_col
 sty gt_
 ldy gi_
 lda glog,y
 ldy gt_
 jsr k_putc
gl2: ldx gi_
 inx
 cpx #15
 bne gl1
 ldx #0                       ; vier Beine
gl3: txa
 asl
 tay
 lda gx
 clc
 adc glx,x
 bcs :+
 cmp #96                      ; links vom Bild: verstecken
 bcs :+
 lda #0
 sta $d005,y
 beq :++
: sbc #96
 sta $d004,y
 lda #178
 sta $d005,y
: lda ig_t
 lsr
 lsr
 clc
 adc glp,x
 and #3
 clc
 adc #4
 sta $cffa,x
 inx
 cpx #4
 bne gl3
 lda #0
 sta $d010
 lda #$3f
 sta $d015
 lda ig_t                     ; Tritte
 and #15
 cmp #3
 bne :+
 lda #8
 ldx #100
 jsr au_sfx
: clc
 rts
; ---- umfallen: Buchstaben purzeln nacheinander, Beine zappeln in der Luft
gfall: cmp #128
 bne :+
 lda #12
 ldx #128
 jsr au_sfx
: lda #$08
 sta $d016
 ldx #0
gf1: stx gi_
 lda ig_t                     ; Zeit dieses Buchstabens
 sec
 sbc #128
 sec
 sbc gi_
 bcs :+
 lda #0
: lsr
 cmp #12
 bcc :+
 lda #11
: tay
 lda gfy,y                    ; Fallhoehe
 cmp gfe,x
 bcc :+
 lda gfe,x
: clc
 adc #15
 tax
 stx gt_
 ldy gi_
 lda ig_t
 cmp #150
 lda #0
 bcc :+
 lda gfx,y
: clc
 adc #12
 clc
 adc gi_
 tay
 lda #7
 sta k_col
 ldx gi_
 lda glog,x
 ldx gt_
 jsr k_putc
 ldx gi_
 inx
 cpx #15
 bne gf1
 ldx #3
: txa
 asl
 tay
 lda gux,x
 sta $d004,y
 lda guy,x
 sta $d005,y
 lda ig_t
 lsr
 lsr
 lsr
 clc
 adc glp,x
 and #1
 clc
 adc #8
 sta $cffa,x
 dex
 bpl :-
 lda ig_t                     ; die Augen kneifen zu
 ldy #0
 cmp #132
 bcc :+
 cmp #160
 bcs :+
 ldy #3
: sty $cff8
 sty $cff9
 clc
 rts
gclr: ldx #14
: stx gi_
 ldy #0
 jsr k_at
 lda #0
 ldy #39
: sta (k_d),y
 dey
 bpl :-
 ldx gi_
 inx
 cpx #23
 bne :--
 rts
glog: .byte "KAUZBAU STUDIOS"
gst: .byte 0,4,9,6,2,8,12,5
gsw: .byte 0,2,4,2
glx: .byte 0,24,60,84         ; Beine relativ zum Logo
glp: .byte 0,2,1,3
gfy: .byte 0,0,1,1,2,3,4,5,6,5,6,6
gfe: .byte 6,5,6,6,5,6,6,0,6,5,6,6,6,5,6
gfx: .byte 254,255,255,0,1,0,255,0,1,0,255,1,2,1,3
gux: .byte 120,146,196,222
guy: .byte 190,194,189,195
gvy: .byte 0
gx: .byte 0
gcol: .byte 0
gi_: .byte 0
gt_: .byte 0
