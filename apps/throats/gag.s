; Gag: Unter den Augen geht ein Schnabel auf und singt mit dem Stimmapparat "KAUZ-BAU", zweistimmig. Danach ist es ihm peinlich.
gagt: .byte 0                 ; Bild seit Gag-Beginn, 0 = noch nicht begonnen
g9: clc
 rts
app_gag: lda ig_phase
 cmp #3
 bne g9
 lda gagt
 bne gg1
 jsr au_init                 ; Musik aus
 lda #0
 sta pm
 sta touched
 sta crot
 sta vlev
 sta vph
 lda #1
 sta phr
 sta mapd                    ; nichts zeichnen
 sta zw
 sta vib
 sta tempo
 lda #12
 sta trans
 lda #$ff
 sta crot
 jsr setscale
 jsr engstart
 jsr start
 lda #0
 sta mou
 lda #162
 sta $d004
 sta $d006
 lda #126
 sta $d005
 sta $d007
 lda #8
 sta $d029
 lda #2
 sta $d02a
 lda #4
 sta $cffa
 lda #5
 sta $cffb
 jsr gmund
 lda $d01c
 ora #$0c
 sta $d01c
 lda #$0c
 sta $d017
 sta $d01d
 lda #$0f
 sta $d015
gg1: inc gagt
 lda #4
 sta dog
 jsr sing
 jsr gmund
 ldx #0                      ; Logo leuchtet mit
glo1: lda #7
 cpx #7
 bcs :+
 ldy playing
 beq :+
 ldy mkx
 beq :+
 cpx #4
 bcc glo2
 cpy #16
 bne :+
 lda #1
 bne :+
glo2: cpy #8
 bne :+
 lda #1
: sta $d800+15*40+12,x
 inx
 cpx #15
 bne glo1
 ldx #0                      ; Augen: beim hellen A genuesslich zu, am Ende verlegen
 lda playing
 beq :+
 lda mou
 cmp #4
 bne :++
 ldx #1
 bne :++
: ldx #3
: stx $cff8
 stx $cff9
 lda playing
 bne g8
 lda loopt
 cmp #20
 bcs g8
 jsr engstop
 lda #0
 sta gagt
 sec
 rts
g8: jmp g9
gmund: ldx #0                ; Schnabelform wie im Programm; hier zwei Sprites, die gemeinsamen Farben gehoeren den Augen
 lda vlev
 ldy playing
 bne :+
 lda #0
: jsr schnabn
 sec
 sbc #16
 sta ptr+1
 lda #0
 lsr ptr+1
 ror
 lsr ptr+1
 ror
 clc
 adc #<SPR
 sta ptr
 lda ptr+1
 adc #>SPR
 sta ptr+1
 ldy #62
: lda (ptr),y
 and #$55
 asl
 sta $c140,y                 ; Rachen
 eor #$ff
 and (ptr),y
 and #$aa
 sta $c100,y                 ; Schnabel
 dey
 bpl :-
 rts
