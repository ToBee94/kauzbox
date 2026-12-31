; SID 1: Blasmusik (Bass, Nachschlag, Melodie); SID 2: Effekte. mus: 0 still, 1-3 Spiele, 4 Tabelle
.segment "LOWBSS"
mst: .res 1
mpo: .res 1
mlo: .res 1
mgl: .res 1
a1i: .res 1                  ; Effekt Stimme 1/2: Art, Zeit
a1t: .res 1
a2i: .res 1
a2t: .res 1
bfr: .res 1
.segment "CODE"
sndinit: jsr k_sidoff
 lda #0
 sta mst
 sta mpo
 sta mlo
 sta mus
 sta a1t
 sta a2t
 sta ev1
 sta ev2
 lda #$1c
 sta $d418
 lda #$f1
 sta $d417
 lda #$50
 sta $d416
 lda #$0f
 sta $d438
 lda #$08
 sta $d403
 sta $d40a
 sta $d423
 sta $d42a
 rts
sndtick: lda mus
 cmp mlo
 beq :+
 sta mlo
 ldx #0
 stx mpo
 stx mst
: lda mlo
 bne :+
 lda #$20                    ; Musik aus: abrupt, gehoert zum Spiel
 sta $d404
 lda #$10
 sta $d40b
 sta $d412
 jmp sfx
: dec mst
 jpl mu5
 ldx mlo
 lda spd-1,x
 sta mst
 lda mpo
 and #15
 lsr
 bcs mu5                     ; Achtel
 sta m9
 lda mpo                     ; Akkord je 16 Schritte
 lsr
 lsr
 lsr
 lsr
 and #3
 ldx mlo
 clc
 adc chb-1,x
 tay
 lda root,y
 sta mgl
 lda m9
 and #1
 bne mu3
 lda m9                      ; Bass: Grundton, Quinte
 and #2
 beq :+
 lda #256-5
: clc
 adc mgl
 tay
 lda FLO,y
 sta $d400
 lda FHI,y
 sta $d401
 lda #$20
 sta $d404
 lda #$08
 sta $d405
 lda #$00
 sta $d406
 lda #$21
 sta $d404
 bne mu4
mu3: ldy mgl                 ; Nachschlag
 lda FLO+28,y
 sta $d407
 lda FHI+28,y
 sta $d408
 lda #$40
 sta $d40b
 lda #$05
 sta $d40c
 lda #$00
 sta $d40d
 lda #$41
 sta $d40b
mu4:
mu5: lda mst
 ldx mlo
 cmp spd-1,x
 bne mu9
 lda mpo
 and #63
 clc
 adc mlb-1,x
 tay
 inc mpo
 lda mel,y
 beq mu8
 cmp #1
 beq mu9
 tay
 lda FLO,y
 sta $d40e
 lda FHI,y
 sta $d40f
 lda #$10
 sta $d412
 lda #$19
 sta $d413
 lda #$84
 sta $d414
 lda #$11
 sta $d412
 bne mu9
mu8: lda #$10
 sta $d412
mu9: jmp sfx
m9: .byte 0
spd: .byte 5,4,5,6
chb: .byte 0,4,8,0
mlb: .byte 0,64,128,0
root: .byte 36,41,43,36, 33,33,28,33, 38,43,33,38
; 64 Schritte je Lied, Halbtoene ab C0, 1 halten 0 Pause
mel: .byte 72,1,67,1,64,1,67,1,72,1,74,72,71,1,67,0, 69,1,72,1,77,1,72,1,69,1,72,69,65,1,1,0
 .byte 71,1,74,1,79,1,74,1,71,1,74,71,67,1,1,0, 72,74,76,72,74,76,79,1,76,1,74,1,72,1,0,0
 .byte 69,0,69,0,69,68,69,0,72,0,71,0,69,0,64,0, 69,0,69,0,69,68,69,0,76,0,74,0,72,0,0,0
 .byte 68,0,68,0,68,67,68,0,71,0,69,0,68,0,64,0, 69,70,69,68,69,72,76,0,81,0,80,0,81,1,0,0
 .byte 74,1,1,69,66,1,69,1,74,1,78,1,76,74,73,0, 71,1,1,74,79,1,74,1,71,1,74,1,73,71,69,0
 .byte 73,1,1,69,76,1,73,1,69,1,73,1,76,78,79,0, 78,76,74,73,74,1,69,1,66,1,69,1,74,1,0,0
; ------------------------------------------------------------ Effekte: Stimme 1 (Spielerlaute), Stimme 2/3 (Ereignisse)
sfx: lda ev1
 beq sx2
 tax
 lda #0
 sta ev1
 stx a1i
 lda e1d-1,x
 sta a1t
 lda #0
 sta $d424
 lda e1a-1,x
 sta $d425
 lda #0
 sta $d426
sx2: lda a1t
 beq sx3
 dec a1t
 bne :+
 lda #$10
 sta $d424
 bne sx3
: ldx a1i
 lda a1t
 asl
 cpx #1
 beq :+                      ; 1 Anlauf: hoch
 cpx #2
 bne :++
 adc #6                      ; 2 Bumm: Fell
 ldy #$11
 bne :+++
: eor #$1f
 asl
 adc #20
 ldy #$41
 bne :++
: asl                        ; 3 Bombe wechselt / 9 sitzt / 4 Eis knackt
 asl
 adc #40
 ldy #$21
 cpx #4
 bne :+
 lda $d012
 and #63
 adc #10
 ldy #$81
: sta $d421
 sty $d424
sx3: lda ev2
 beq sx4
 tax
 lda #0
 sta ev2
 stx a2i
 lda e2d-1,x
 sta a2t
 lda #0
 sta $d42b
 lda e2a-1,x
 sta $d42c
 lda e2s-1,x
 sta $d42d
sx4: lda a2t
 bne :+
 rts
: dec a2t
 bne :+
 lda #$10
 sta $d42b
 rts
: ldx a2i
 lda a2t
 cpx #5
 bne :+
 asl                         ; 5 Platsch
 adc #10
 ldy #$81
 bne sxw
: cpx #6
 bne :+
 lda #60                     ; 6 Tick
 ldy #$41
 bne sxw
: cpx #7
 bne :+
 lsr                         ; 7 Rumms
 adc #4
 ldy #$81
 bne sxw
: cpx #8
 bne :+
 and #4                      ; 8 Musik aus: Pfiff
 asl
 adc #90
 ldy #$11
 bne sxw
: lsr                        ; 10-13 Fanfaren
 lsr
 and #7
 clc
 adc fan-10,x
 tay
 lda fnt,y
 tay
 lda FLO,y
 sta $d427
 lda FHI,y
 ldy #$41
sxw: sta $d428
 sty $d42b
 rts
e1d: .byte 10,8,10,30,0,0,0,0,12
e1a: .byte $09,$08,$09,$0a,0,0,0,0,$09
e2d: .byte 0,0,0,0,20,4,60,26,0,14,32,20,32
e2a: .byte 0,0,0,0,$0a,$03,$0c,$08,0,$09,$09,$09,$09
e2s: .byte 0,0,0,0,$00,$00,$00,$a4,0,$a4,$a6,$84,$a8
fan: .byte 0,8,0,16
fnt: .byte 84,84,84,72,72,72,72,72, 88,88,84,84,79,76,72,72, 96-12,79,84,79,76,79,76,72
