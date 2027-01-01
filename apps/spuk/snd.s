; ============================================================ Klang: SID 1 gehoert dem Gast, SID 2 der Welt draussen. Spaeter sickert eins ins andere
sndkey: lda #$02
 ldx #60
blip: sta $d40c              ; kurzer Ton auf SID 1 Stimme 2: A = AD, X = hoch
 lda #0
 sta $d40d
 stx $d408
 lda #$10
 sta $d40b
 lda #$11
 sta $d40b
 lda #15
 sta $d418
 rts
sndtyp: jsr k_rnd            ; Kunos Stimme: leise, tief, ein wenig zittrig
 and #3
 clc
 adc #11
 tax
 lda #$04
 jsr blip
 lda stage                   ; spaeter hoert man ihn auch draussen
 cmp #7
 bcc :+
 lda #$05
 sta $d42c
 lda #0
 sta $d42d
 txa
 clc
 adc #1
 lsr
 sta $d428
 lda #$20
 sta $d42b
 lda #$21
 sta $d42b
: rts
sndhit: lda #0
 sta $d412
 sta $d413
 lda #$0c
 sta $d413
 lda #0
 sta $d414
 lda #4
 sta $d40f
 lda #$81
 sta $d412
 lda #$0b
 sta $d42c
 lda #0
 sta $d42d
 lda #3
 sta $d428
 lda #0
 sta $d42b
 lda #$21
 sta $d42b
 rts
sndstep: lda #$02
 ldx #20
 jmp blip
sndbump: lda #$06
 ldx #3
 jmp blip
sndval: ldy #0
 lda (ap),y
 lsr
 lsr
 clc
 adc #10
 tax
 lda #$03
 jmp blip
sndrew: lda view
 asl
 and #63
 eor #63
 adc #20
 tax
 lda #$02
 jmp blip
sndfrz: lda #0
 sta $d404
 sta seqt
 rts
zsnd: lda j                  ; Zoom: Ton faellt
 eor #31
 tax
 lda #$04
 jmp blip
; Wiegenlied des Gastes, Stimme 1; Oktave und Tempo je nach Stufe
tune: .byte 24,0,28,0,31,0,28,0,29,0,26,0,24,0,0,0, 31,0,31,29,28,0,24,0,26,0,28,26,24,0,0,0
      .byte 36,0,31,0,28,0,31,0,33,0,29,0,31,0,0,0, 29,0,28,26,24,0,23,0,24,0,0,0,0,0,0,0
snd: jsr outside
 lda #15
 sta $d418
 lda light
 bne :+
 rts
: lda stage
 cmp #3
 bcs :+
 rts
: cmp #19
 bcc :+
 rts
: inc seqt
 lda seqt
 cmp #13
 bcs :+
 rts
: lda #0
 sta seqt
 inc seq
 lda seq
 and #63
 tax
 lda tune,x
 beq snx
 tax
 lda nfl,x
 sta $d400
 lda nfh,x
 sta $d401
 lda #$0a
 sta $d405
 lda #0
 sta $d406
 lda #$10
 sta $d404
 lda #$11
 sta $d404
 lda stage                   ; Echo draussen, leicht verstimmt
 cmp #10
 bcc snx
 lda nfl,x
 clc
 adc #40
 sta $d420
 lda nfh,x
 adc #0
 sta $d421
 lda #$0c
 sta $d425
 lda #0
 sta $d426
 lda #$10
 sta $d424
 lda #$11
 sta $d424
snx: rts
; Wind und tiefes Brummen auf SID 2, je Bild ein wenig anders
outside: inc wind
 bne :+
 inc wind+1
: lda wind+1
 lsr
 lda wind
 ror
 tax
 lda sintab,x
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc #48
 sta $d436
 lda #$f4
 sta $d437
 lda hmode
 beq :+
 lda #$1f
 bne :++
: lda #$14
: sta $d438
 lda #$44
 sta $d433
 lda #$80
 sta $d434
 lda #12
 sta $d42f
 lda #$81
 sta $d432
 rts
; in der Landschaft: Schritte, Brummen; das Wiegenlied bleibt als Rest auf SID 1
sndland: jsr outside
 lda #10
 sta $d418
 lda stepc
 cmp #14
 bcc :+
 lda #0
 sta stepc
 lda #$03
 sta $d42c
 lda #0
 sta $d42d
 lda #6
 sta $d428
 lda #$80
 sta $d42b
 lda #$81
 sta $d42b
: lda stage
 cmp #10
 bcc :+
 inc seqt
 lda seqt
 cmp #30
 bcc :+
 lda #0
 sta seqt
 inc seq
 lda seq
 and #63
 tax
 lda tune,x
 beq :+
 tax
 lda nfh-12,x
 sta $d401
 lda nfl-12,x
 sta $d400
 lda #$0d
 sta $d405
 lda #$10
 sta $d404
 lda #$11
 sta $d404
: rts
