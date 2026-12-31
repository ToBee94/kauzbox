; ============================================================ Klang: SID 1 = Raum im Blick, SID 2 = Nachbarraum durch die Wand (Tiefpass)
; Der Schritt im Muster folgt der Bandstelle: rueckwaerts spulen spielt rueckwaerts.
.segment "BSS"
stpo: .res 1
snx: .res 1
snl: .res 1
sv3: .res 1
.segment "CODE"
; Klangfarbe je Thema: Wellenform Bass, Melodie, ADSR Melodie, Pulsbreite
thw1: .byte $11,$41,$11,$21,$11,$41,$21,$11
thw2: .byte $41,$21,$11,$41,$11,$11,$41,$15
tha:  .byte $08,$06,$4a,$04,$09,$0c,$08,$0b
ths:  .byte $a8,$88,$f9,$66,$89,$8a,$a8,$8a
sound: lda #15
 sta $d418
 lda #$14                    ; Nachbar: Stimmen 1+2 durch den Tiefpass, leise
 sta $d436
 lda #$33
 sta $d437
 lda #$1b
 sta $d438
 lda pos                     ; Schritt = Bandstelle/8
 sta tmp
 lda pos+1
 lsr
 ror tmp
 lsr
 ror tmp
 lsr
 ror tmp
 lda tmp
 cmp stpo
 beq snv
 sta stpo
 and #31
 sta snx
 lda hide
 beq :+
 lda rv
 cmp #48
 bcs :+
 tay
 lda plb,y
 cmp BB
 beq sndead
: ldy rv
 jsr snth
 LDW p1,$d400
 jsr snplay
 jmp sn2
sndead: lda #0               ; beschaedigtes Band: Rauschen
 sta $d404
 sta $d40b
 lda #$81
 sta $d412
 lda #$f0
 sta $d414
 jsr k_rnd
 sta $d40f
 lda #6
 sta sv3
sn2: ldy rv2
 jsr snth
 LDW p1,$d420
 jsr snplay
 jsr stepsnd
snv: lda sv3                 ; Stimme 3 klingt aus
 beq :+
 dec sv3
 bne :+
 lda $d412
 lda #$10
 sta $d412
: rts
snth: cpy #56                ; Raum Y -> Thema in snl
 bcc :+
 ldy #48
: lda plsnd,y
 sta snl
 rts
snplay: lda snl              ; Muster ab themes + Thema*64
 asl
 asl
 asl
 asl
 asl
 asl
 sta p2
 lda snl
 lsr
 lsr
 clc
 adc #>themes
 sta p2+1
 lda p2
 clc
 adc #<themes
 sta p2
 bcc :+
 inc p2+1
: ldy snx
 lda (p2),y
 beq :+
 tax
 ldy snl
 lda thw1,y
 sta tmp+2
 lda #$08
 sta tmp+3
 lda #$88
 ldy #0
 jsr snvo
: lda snx
 ora #32
 tay
 lda (p2),y
 beq :+
 tax
 ldy snl
 lda thw2,y
 sta tmp+2
 lda tha,y
 sta tmp+3
 lda ths,y
 ldy #7
 jsr snvo
: rts
snvo: pha                    ; Stimme ab Y: Ton X, Welle tmp+2, AD tmp+3, SR auf dem Stapel
 sty tmp
 iny
 iny
 iny
 iny
 lda tmp+2
 and #$fe
 sta (p1),y
 iny
 lda tmp+3
 sta (p1),y
 iny
 pla
 sta (p1),y
 ldy tmp
 lda frql,x
 sta (p1),y
 iny
 lda frqh,x
 sta (p1),y
 iny
 lda #0
 sta (p1),y
 iny
 lda #6
 sta (p1),y
 iny
 lda tmp+2
 sta (p1),y
 rts
; Schritte und Gemurmel im Raum auf SID 1 Stimme 3
stepsnd: lda hide
 beq :+
 rts
: lda snx
 and #1
 bne :+
 ldx fol
 bmi :+
 lda C0+256,x
 cmp #1
 bne :+
 lda #$02                    ; Schritt
 sta $d413
 lda #0
 sta $d414
 lda #$80
 sta $d412
 lda #14
 sta $d40f
 lda #$81
 sta $d412
 lda #3
 sta sv3
 rts
: ldx #63                    ; redet jemand im Raum?
: lda C0+192,x
 cmp rv
 bne :+
 lda C0+256,x
 cmp #5
 beq :++
 cmp #6
 beq :++
: dex
 bpl :--
 rts
: tay
 lda #$33
 sta $d413
 lda #$51
 sta $d414
 lda #$40
 sta $d412
 lda #0
 sta $d410
 lda #5
 sta $d411
 jsr k_rnd
 and #7
 clc
 adc #6
 cpy #6
 bne :+
 asl
: sta $d40f
 lda #$41
 sta $d412
 lda #4
 sta sv3
 rts
recsnd: lda #15              ; Zeitraffer: Band rast
 sta $d418
 sta $d438
 lda #$21
 sta $d404
 lda #$41
 sta $d424
 lda #$60
 sta $d406
 sta $d426
 lda #4
 sta $d423
 lda hr
 asl
 adc hr
 sta tmp
 lda k_frm
 and #3
 tay
 lda ract,y
 clc
 adc hr
 adc #18
 tax
 lda frql,x
 sta $d400
 lda frqh,x
 sta $d401
 lda k_frm
 lsr
 lsr
 lsr
 and #3
 tay
 lda ract,y
 clc
 adc hr
 adc #6
 tax
 lda frql,x
 sta $d420
 lda frqh,x
 sta $d421
 rts
ract: .byte 0,7,12,15
sfxnote: lda #15
 sta $d418
 lda #$0a
 sta $d413
 lda #0
 sta $d414
 lda #$10
 sta $d412
 lda #90
 sta $d40f
 lda #$11
 sta $d412
 lda #14
 sta sv3
 rts
sfxtick: lda #15
 sta $d418
 lda #$03
 sta $d413
 lda #0
 sta $d414
 lda #$10
 sta $d412
 lda #40
 sta $d40f
 lda #$11
 sta $d412
 rts
sfxkill: lda #15
 sta $d418
 sta $d438
 lda #0
 sta $d404
 sta $d424
 sta $d412
 lda #$0d
 sta $d405
 sta $d425
 sta $d413
 lda #0
 sta $d406
 sta $d426
 sta $d414
 lda #2
 sta $d401
 lda #3
 sta $d421
 lda #30
 sta $d40f
 lda #$21
 sta $d404
 sta $d424
 lda #$81
 sta $d412
 lda #40
 sta sv3
 rts
