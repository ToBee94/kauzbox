; Gag im Vorspann: statt des Endes kippt das Bild auf den blauen Startschirm, und hinter READY blinzelt etwas.
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda ig_t
 cmp #1
 bne gg1
 php                         ; eigene Schrift unter den I/O-Bereich
 sei
 lda #$34
 sta 1
 ldx #0
: lda font8,x
 sta $d000,x
 lda font8+256,x
 sta $d100,x
 lda font8+512,x
 sta $d200,x
 inx
 bne :-
 lda #$35
 sta 1
 plp
 lda #$34
 sta $d018
 lda #0
 sta $d015
 lda #14
 sta $d020
 sta k_col
 lda #6
 sta $d021
 jsr k_cls
 PRINT 1,4,14,boot1
 PRINT 3,1,14,boot2b
 PRINT 5,0,14,boot3
 lda #7
 ldx #128
 jsr au_sfx
gg1: ldx #6                  ; Blinkmarke
 ldy #0
 lda ig_t
 lsr
 lsr
 lsr
 lsr
 and #1
 beq :+
 lda #63
: jsr k_putc
 lda ig_t
 cmp #70
 bcc gg9
 bne :+
 lda #38                     ; die Kaeuzin hinter dem Text
 sta $d000
 lda #62
 sta $d002
 lda #88
 sta $d001
 sta $d003
 lda #0
 sta $d010
 lda #3
 sta $d01b
 sta $d01c
 sta $d015
 lda #7
 sta $d027
 sta $d028
: lda ig_t
 sec
 sbc #70
 lsr
 lsr
 cmp #31
 bcs gg8
 tax
 lda gge,x
 sta $cff8
 sta $cff9
 lda ig_t
 cmp #72
 bne gg9
 lda #3
 ldx #60
 jsr au_sfx
gg9: clc
 rts
gg8: lda #0
 sta $d015
 sec
 rts
gge: .byte 3,2,1,0,0,0,0,0,2,3,2,0,0,0,0,0,0,0,1,1,0,0,0,0,3,3,0,0,1,2,3
