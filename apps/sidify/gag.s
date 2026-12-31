; Gag: Der Eulenruf wird zum Beat, die Buchstaben des Logos huepfen im Takt.
.import au_init
gst: .byte 0                 ; Bild seit Gag-Beginn, 0 = noch nicht begonnen
gx: .byte 0
gy: .byte 0
gsp: .byte 0
glet: .byte "KAUZBAU STUDIOS"
g9: clc
 rts
app_gag: lda ig_phase
 cmp #3
 bne g9
 lda gst
 bne gg1
 jsr au_init                 ; Musik aus, die SIDs gehoeren jetzt uns (vicset im Vorraum stellt alles wieder her)
 sei
 lda #<k_irqdef
 sta k_irqv
 lda #>k_irqdef
 sta k_irqv+1
 cli
 jsr k_sidoff
 lda #$0f
 sta $d418
 sta $d438
 ldx #14                     ; Logo gegen fuenf Sprites tauschen
 lda #0
: sta $cc00+15*40+12,x
 dex
 bpl :-
 ldx #4
: txa
 clc
 adc #4
 sta $cffa,x
 lda #7
 sta $d029,x
 txa
 asl
 tay
 lda gsx,x
 sta $d004,y
 lda #157
 sta $d005,y
 dex
 bpl :-
 jsr gdraw
 lda #$7f
 sta $d015
gg1: inc gst
 jsr gdraw
 jsr gsound
 ldx #0                      ; Augen: zu bei der Snare
 lda gst
 sec
 sbc #48+24
 bcc :+
 cmp #144
 bcs :+
: lda gst
 cmp #48
 bcc :+
 sbc #48
: sec
: sbc #48
 bcs :-
 adc #48
 cmp #24
 bcc :+
 cmp #29
 bcs :+
 ldx #3
: stx $cff8
 stx $cff9
 lda gst
 cmp #241
 jcc g9
 lda #0
 sta gst
 sec
 rts
gsx: .byte 120,144,168,192,216
gdraw: lda #0
 tax
: sta $c100,x
 sta $c140,x
 inx
 bne :-
 ldx #14
gd1: stx gx
 lda glet,x
 beq gd9
 sta gd3+1
 lda #0
 sta gd3+2
 asl gd3+1
 rol gd3+2
 asl gd3+1
 rol gd3+2
 asl gd3+1
 rol gd3+2
 lda gd3+2
 ora #$e0
 sta gd3+2
 jsr ghop                    ; A = Hoehe 0-13
 sta gy
 lda #13
 sec
 sbc gy
 sta gy
 asl
 adc gy                      ; Zeile * 3
 sta gy
 lda gx
 ldy #$ff
: iny
 sec
 sbc #3
 bcs :-
 adc #3                      ; Spalte im Sprite, Y = Sprite
 clc
 adc gy
 clc
 adc gso,y
 sta gd4+1
 lda #$c1
 cpy #4
 bcc :+
 lda #$c2
: sta gd4+2
 ldx #0
gd3: lda $e000,x
gd4: sta $c100
 lda gd4+1
 clc
 adc #3
 sta gd4+1
 inx
 cpx #8
 bne gd3
gd9: ldx gx
 dex
 bpl gd1
 rts
gso: .byte 0,64,128,192,0
; Hoehe des Buchstabens gx: gerade auf den Schlag, ungerade dazwischen, im letzten Takt als Welle
ghop: lda gst
 cmp #48
 bcc gh0
 cmp #192
 bcs gh2
 lda gx
 and #1
 beq :+
 lda #12
: clc
 adc gst
gh1: cmp #24
 bcc :+
 sbc #24
 bcs gh1
: tax
 lda ghop1,x
 rts
gh2: sbc #192                ; Welle
 sta gy
 lda gx
 asl
 eor #$ff
 sec
 adc gy
 bcc gh0
 cmp #24
 bcs gh1
 tax
 lda ghop1,x
 rts
gh0: lda #0
 rts
ghop1: .byte 0,4,7,9,11,12,12,11,9,7,4,0,0,0,0,0,0,0,0,0,0,0,0,0
; ---- Ton: erst der Ruf (hu, hu-huuu), dann derselbe Ruf im Takt mit Schlagzeug
gsound: lda gst
 cmp #48
 bcs gs4
 ldx #2
: cmp gcall,x
 beq gs2
 dex
 bpl :-
 ldx #2
: cmp gcalo,x
 beq gs3
 dex
 bpl :-
 jmp gglide
gs2: lda #$1a                ; Ruf beginnt
 jmp ghoot
gs3: lda #$10
 sta $d404
 sta $d424
 rts
gcall: .byte 2,16,28
gcalo: .byte 10,24,44
ghoot: sta gsp
 lda #$33
 sta $d405
 sta $d425
 lda #$a8
 sta $d406
 sta $d426
 lda #$11
 sta $d404
 sta $d424
gglide: lda gsp              ; leicht fallend, zweiter SID schwebt dagegen
 sta $d401
 sta $d421
 lda gst
 and #7
 asl
 asl
 asl
 asl
 sta $d400
 eor #$ff
 sta $d420
 rts
gs4: sbc #48                 ; Schritt = 6 Bilder
 ldx #$ff
: inx
 sec
 sbc #6
 bcs :-
 adc #6
 sta gy
 txa
 and #7
 tax
 lda gy
 bne gs6
 lda gpat,x
 beq :+
 jsr ghoot                   ; Ruf in Stuecken
: lda gdru,x
 beq gs9
 tay
 lda #0
 sta $d413
 lda gdsr-1,y
 sta $d414
 lda #$81
 sta $d412
 lda gdfh-1,y
 sta $d40f
 rts
gs6: cmp #3
 bne :+
 lda #$10
 sta $d404
 sta $d424
: lda gdru,x
 cmp #1
 bne gs7
 ldy gy                      ; Kick faellt
 lda gkic,y
 sta $d40f
 lda #$11
 sta $d412
 rts
gs7: lda gy
 cmp #2
 bne gs9
 lda #$80
 sta $d412
gs9: rts
gpat: .byte $1a,0,0,$1a,0,$1f,$27,0
gdru: .byte 1,3,3,3,2,3,1,3
gdsr: .byte $f6,$c8,$73
gdfh: .byte $30,$40,$e0
gkic: .byte 0,$12,$0a,$07,$05,$04
