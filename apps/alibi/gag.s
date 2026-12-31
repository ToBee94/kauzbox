; Gag im Vorspann: die Kaeuzin ist die einzige Zeugin. Blick links, Blick rechts, ein Schatten geht vorbei, dann spult das Bild zurueck.
.import au_sfx
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: ldx ig_t
 cpx #1
 bne gg0
 LDW p1,sprdat                ; Schatten: der Mann mit Hut, einfarbig dunkel
 LDW p2,$d000
 jsr unpack
 php
 sei
 lda #$34
 sta 1
 ldx #127
: lda $d000+16*64,x          ; Mehrfarbpunkte fuellen
 asl
 and #$aa
 ora $d000+16*64,x
 sta $c200,x
 lsr
 and #$55
 ora $c200,x
 sta $c200,x
 dex
 bpl :-
 lda #$35
 sta 1
 plp
 lda #0
 sta ggw
 lda #11
 sta $d029
 lda #9
 ldx #60
 jsr au_sfx
gg0: ldx ig_t
 cpx #60
 bcs gg1
 lda ggx,x                   ; Augen wandern
 jsr ggeye
 clc
 rts
gg1: cpx #160
 jcs gg3
 txa                         ; Schatten laeuft von links nach rechts durch
 sec
 sbc #60
 sta ggw
 cpx #61
 bne :+
 lda #4
 sta $d01d
 sta $d017
 lda #7
 sta $d015
: lda ggw
 asl
 asl
 php
 clc
 adc #0
 sta $d004
 lda $d010
 and #$fb
 plp
 bcc :+
 ora #4
: ldy ggw
 cpy #64
 bcc :+
 ora #4
: sta $d010
 cpy #88
 bcc :+
 lda #0
 sta $d005
 beq :++
: lda #150
 sta $d005
: lda ggw
 lsr
 lsr
 and #1
 ora #8
 sta $cffa
 lda ggw
 and #15
 bne :+
 lda #8
 ldx ggw
 jsr au_sfx
: lda ggw                    ; Augen verfolgen ihn
 lsr
 lsr
 lsr
 sec
 sbc #6
 jsr ggeye
 lda ggw
 cmp #40
 bne :+
 lda #2                      ; erschrocken schmal
 sta $cff8
 sta $cff9
: clc
 rts
gg3: lda #0                  ; Rueckspulen: Schrift verschwindet, Streifen laufen
 sta $d005
 cpx #161
 bne :+
 lda #9
 ldx #200
 jsr au_sfx
: ldx ig_t
 cpx #164
 bcc gg9
 lda #0
 sta $cff8
 sta $cff9
 txa
 sec
 sbc #164
 cmp #15
 bcs gg4
 sta ggw
 lda #26                     ; Buchstabe fuer Buchstabe von hinten
 sec
 sbc ggw
 tax
 lda #0
 sta $cc00+15*40,x
 sta $cc00+17*40,x
gg9: lda ig_t                ; Laufstreifen
 and #7
 asl
 asl
 adc #100
 tax
 ldy #39
: lda #112
 sta $cc00+20*40,y
 lda ggc,y
 sta $d800+20*40,y
 dey
 bpl :-
 lda ig_t
 and #7
 tax
 lda ggrol,x
 sta $cc00+20*40+3
 LDW k_s,ggt
 lda #7
 sta k_col
 ldx #22
 ldy #16
 jsr k_print
 lda ig_t
 and #3
 bne :+
 lda #8
 ldx #128
 jsr au_sfx
: clc
 rts
gg4: cmp #22
 bcc gg9
 cmp #30
 bcs :+
 lda #3                      ; Augen zu. Nichts gesehen.
 sta $cff8
 sta $cff9
 clc
 rts
: sec
 rts
ggeye: sta ggw2              ; Versatz A der Augen
 clc
 adc #156
 sta $d000
 clc
 adc #36
 sta $d002
 rts
ggw: .byte 0
ggw2: .byte 0
ggt: .byte 88,88," 21:14",$ff
ggrol: .byte 96,97,98,99,100,101,102,103
ggc: .repeat 40,k
 .byte 11+(k&1)
 .endrepeat
ggx: .repeat 60,k
 .if k<8
 .byte <(-k)
 .elseif k<26
 .byte <(-8)
 .elseif k<34
 .byte <((k-26)*2-8)
 .elseif k<52
 .byte 8
 .else
 .byte (59-k)
 .endif
 .endrepeat
