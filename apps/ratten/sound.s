; SID 1: Floeten und Laute; SID 2: Getrappel (Dichte), Quieken, Platscher, Ereignisse
.segment "LOWBSS"
sph: .res 1
spi: .res 1
nv: .res 1
nn: .res 1
v1n: .res 1
hist: .res 8
evl: .res 1
evs: .res 1
sqk: .res 1
sqf: .res 1
nct: .res 1
bpos: .res 1
lds: .res 1
.segment "CODE"
sndinit: jsr k_sidoff
 ldx #0
 stx sph
 stx spi
 stx evt
 stx evl
 stx sqk
 stx densi
 stx nct
 stx bpos
 lda #$0f
 sta $d418
 lda #$1f                    ; SID 2: Tiefpass + laut, Rauschen durchs Filter
 sta $d438
 lda #$31
 sta $d437
 lda #$09
 sta $d40c
 lda #$00
 sta $d40d
 lda #$08
 sta $d40a
 lda #$18
 sta $d413
 lda #$a9
 sta $d413
 lda #$42
 sta $d414
 rts
sndtick: inc sph             ; einmal je Bild im IRQ
 lda sph
 cmp #7
 bcc sn_vib
 lda #0
 sta sph
 inc spi
 jsr sn_note
 jmp sn_fx
sn_vib: lda lvox+1           ; Vibrato
 beq :+
 lda sph
 asl
 asl
 asl
 tax
 lda SINE,x
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc lvox
 sta $d400
: jmp sn_fx
; naechste Note: erste zwei spielenden Pfeifer auf Stimme 1 und 2
sn_note: ldx #0
 ldy #0
 sty nv
 sty lds
: lda pon,x
 beq :+
 lda pph,x
 beq :+
 lda pst,x
 bne :+
 jsr sn_play
 lda nv
 cmp #2
 beq sn_bass
: inx
 cpx #NP
 bne :--
 lda nv
 beq sn_off
 cmp #1
 bne sn_bass
; allein: Echo drei Schritte spaeter, leise
 lda spi
 sec
 sbc #3
 and #7
 tax
 lda hist,x
 beq sn_bass
 sec
 sbc #12
 tax
 lda FLO,x
 sta $d407
 lda FHI,x
 sta $d408
 lda #$10
 sta $d40b
 lda #$29
 sta $d40c
 lda #$36
 sta $d40d
 lda #$11
 sta $d40b
 jmp sn_bass
sn_off: lda #$10
 sta $d404
 sta $d40b
 lda #0
 sta lvox+1
 lda spi
 and #7
 tax
 lda #0
 sta hist,x
sn_bass: lda spi             ; Laute: ruhige Nachtmusik
 and #3
 bne :+
 lda spi
 lsr
 lsr
 and #15
 tax
 lda bassn,x
 tax
 lda FLO,x
 sta $d40e
 lda FHI,x
 sta $d40f
 lda #$20
 sta $d412
 lda #$0a
 sta $d413
 lda #$00
 sta $d414
 lda #$21
 sta $d412
: rts
sn_play: lda pph,x            ; A = Melodie, X = Pfeifer
 asl
 asl
 asl
 asl
 sta nn
 lda spi
 and #15
 clc
 adc nn
 tay
 lda tunes-16,y
 beq pl9
 cmp #1
 beq plh
 clc
 adc trn,x                    ; jedes Handy eine eigene Lage
 sta nn
 tay
 lda pld,x
 sta lds
 lda nv
 bne pl2
 lda FLO,y
 sta $d400
 sta lvox
 lda FHI,y
 sta $d401
 sta lvox+1
 lda #$10
 sta $d404
 lda #$48
 sta $d405
 ldy lds
 lda flsr,y
 sta $d406
 lda #$11
 sta $d404
 lda spi
 and #7
 tay
 lda nn
 sta hist,y
 inc nv
 rts
pl2: lda FLO,y
 sta $d407
 lda FHI,y
 sta $d408
 lda #$10
 sta $d40b
 lda #$48
 sta $d40c
 ldy lds
 lda flsr,y
 sta $d40d
 lda #$11
 sta $d40b
plh: inc nv
 rts
pl9: lda nv
 bne :+
 lda #$10
 sta $d404
 lda spi
 and #7
 tay
 lda #0
 sta hist,y
: inc nv
 rts
flsr: .byte $77,$f8
trn: .byte 0,7,12,0,5,12,7,0,12,3,0,7,12,5,0,7,12
; Noten: Halbtoene ab C0, 1 halten, 0 Pause
tunes: .byte 62,1,65,69,67,65,64,1,62,64,65,62,69,1,1,0    ; folgt mir
 .byte 81,77,81,77,74,77,74,69,81,77,81,77,86,81,77,74    ; haut ab
 .byte 50,50,0,53,50,50,0,57,50,50,0,58,57,53,52,0        ; nagt
 .byte 69,1,1,1,1,1,1,1,65,1,1,1,1,1,1,1                  ; still
bassn: .byte 26,33,38,33,24,31,36,31,22,29,34,29,21,28,33,25
; ------------------------------------------------------------ SID 2
sn_fx: inc nct               ; Getrappel: kurze Rauschstoesse, dichter und heller mit der Menge
 ldx densi
 beq sf2
 lda nct
 and trpm,x
 bne sf2
 lda #0
 sta $d435
 txa
 asl
 asl
 asl
 adc #20
 sta $d436
 lda $d012
 and #31
 adc trpf,x
 sta $d421
 lda #$80
 sta $d424
 lda #$02
 sta $d425
 txa
 lsr
 ora #1
 asl
 asl
 asl
 asl
 ora #2
 sta $d426
 lda #$81
 sta $d424
 bne sf3
sf2: lda #$80
 sta $d424
sf3: lda sqk                 ; Quieken
 bne sf4
 lda densi
 cmp #3
 bcc sf5
 lda nct
 eor $d012
 and #31
 bne sf5
 lda #6
 sta sqk
 lda nct
 and #15
 adc #120
 sta sqf
 lda #$10
 sta $d42b
 lda #$11
 sta $d42c
 lda #$32
 sta $d42d
 lda #$11
 sta $d42b
sf4: dec sqk
 bne :+
 lda #$10
 sta $d42b
 bne sf5
: ldx sqk
 lda sqf
 clc
 adc sqw,x
 sta $d428
sf5: lda evt                 ; Ereignis
 beq sf6
 cmp #1
 bne :+
 lda evl                     ; Platsch stoert nichts Wichtiges
 beq :+
 lda evs
 cmp #1
 beq :+
 lda #0
 sta evt
 beq sf6
: lda evt
 sta evs
 tax
 lda #0
 sta evt
 lda evdur,x
 sta evl
 lda #0
 sta $d432
 lda evad,x
 sta $d433
 lda evsr,x
 sta $d434
sf6: lda evl
 beq sf9
 dec evl
 beq sf8
 ldx evs
 lda evl
 cpx #1
 bne :+
 asl                         ; 1 Platsch: Rauschen faellt
 adc #14
 ldy #$81
 bne sf7
: cpx #2
 bne :+
 lsr                         ; 2 Hahn
 lsr
 and #15
 tax
 lda cock,x
 ldy #$21
 bne sf7
: cpx #3
 bne :+
 and #7
 asl
 asl
 adc #9                      ; 3 Holz bricht
 ldy #$81
 bne sf7
: cpx #4
 bne :+
 and #4                      ; 4 RUHE DA
 asl
 adc #12
 ldy #$21
 bne sf7
: lsr                        ; 5 geschafft
 lsr
 lsr
 and #7
 tax
 ldy wonn,x
 lda FLO,y
 sta $d42e
 lda FHI,y
 ldy #$11
sf7: sta $d42f
 sty $d432
sf9: rts
sf8: lda #$10
 sta $d432
 rts
trpm: .byte 255,31,31,15,15,15,7,7,7,3,3,3,3,1,1,1
trpf: .byte 0,20,24,28,32,36,40,46,52,58,64,72,80,88,96,104
sqw: .byte 0,40,25,12,6,0,0
evdur: .byte 0,9,60,20,40,63
evad: .byte 0,$08,$28,$08,$18,$28
evsr: .byte 0,$00,$a8,$84,$a6,$a8
cock: .byte 40,44,48,60,66,60,48,40,44,52,60,40,30,34,0,30
wonn: .byte 81,77,74,69,74,69,65,62
