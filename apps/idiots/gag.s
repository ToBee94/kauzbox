; Intro-Gag: rings um das Logo gehen Augenpaare auf, bis es sechzehn sind. Dann blinzeln alle.
.segment "INTRO"
.global au_sfx
gagspr: .incbin "gag.bin"
gi: .byte 0
gx: .byte 60,20,150,96,130,34     ; halbe Bildpunkte
gy: .byte 70,140,75,205,150,215
gc: .byte 13,10,14,3,8,4
gt: .byte 8,24,38,50,60,70
gph: .byte 3,4,3,2,3,4            ; Blick zum Logo ... naja
; ferne Augen als Zeichen: Zeile, Spalte, Farbe
gcr: .byte 3,22,8,18,6,17,19,13,23
gcc: .byte 6,34,31,9,27,3,29,36,16
gcl: .byte 5,12,15,8,11,14,2,12,9
app_gag: lda ig_phase
 cmp #3
 beq :+
 clc
 rts
: lda gi
 bne ga1
 inc gi
 ldx #0
: lda gagspr,x
 sta $c100,x
 lda gagspr+64,x
 sta $c140,x
 inx
 bne :-
 ldx #5
: lda gc,x
 sta $d029,x
 txa
 asl
 tay
 lda gx,x
 asl
 sta $d004,y
 lda gy,x
 sta $d005,y
 dex
 bpl :-
 lda #%01010000              ; Paare 3 und 5 liegen rechts von 255
 sta $d010
ga1: ldx #5                  ; Paare oeffnen
ga2: lda ig_t
 sec
 sbc gt,x
 bcc ga4
 bne :+
 pha
 txa
 pha
 lda gab,x
 ora $d015
 sta $d015
 lda #8
 ldy gx,x
 pha
 tya
 tax
 pla
 jsr au_sfx
 pla
 tax
 pla
: ldy #0
 cmp #4
 bcc ga3
 iny
 cmp #8
 bcc ga3
 iny
 cmp #60
 bcc ga3
 lda gph,x
 tay
ga3: lda ig_t                ; gemeinsames Blinzeln
 cmp #196
 bcc :+
 cmp #202
 bcs :+
 ldy #0
: tya
 clc
 adc #4
 sta $cffa,x
ga4: dex
 bpl ga2
 lda ig_t                    ; neun weitere ganz hinten
 sec
 sbc #84
 bcc ga8
 lsr
 bcs ga8
 lsr
 bcs ga8
 lsr
 bcs ga8
 cmp #9
 bcs ga8
 tax
 lda gcl,x
 sta k_col
 lda gcc,x
 tay
 lda gcr,x
 tax
 lda #92
 pha
 tya
 pha
 txa
 pha
 lda #92
 jsr k_putc
 pla
 tax
 pla
 tay
 iny
 pla
 jsr k_putc
 lda #8
 ldx ig_t
 jsr au_sfx
ga8: lda ig_t
 ldy #0
 cmp #196
 bcc :+
 cmp #202
 bcs :+
 ldy #3
: sty $cff8
 sty $cff9
 cmp #225
 rts
gab: .byte 4,8,16,32,64,128
