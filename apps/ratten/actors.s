; Pfeifer, Katzen, Waechter, Sprites, Anzeige
events: jsr k_evget          ; Handy: Art 1 = Melodie 0-4
 bcc ev9
 lda k_ev+1
 cmp #1
 bne events
 ldx k_ev
 cpx #16
 bcs events
 lda k_ev+3
 cmp #5
 bcs events
 ldy pst+1,x
 bne events
 sta pph+1,x
 jmp events
ev9: rts
pipers: lda k_joy            ; 0 = Joystick
 sta pbu
 beq :+
 lda #1
 sta usedj
: ldx #15                    ; Handys kommen und gehen
pi1: lda k_np,x
 cmp pon+1,x
 beq pi2
 sta pon+1,x
 lda #0
 sta pph+1,x
 sta pst+1,x
 lda pxl                     ; neuer Pfeifer steht beim ersten
 sta pxl+1,x
 lda pxh
 sta pxh+1,x
 lda pyy
 sta pyy+1,x
pi2: lda k_pcol,x
 sta pco+1,x
 lda k_pj,x
 sta pbu+1,x
 dex
 bpl pi1
 ldy #7                      ; Joystick gelb; gibt es ein gelbes Handy, dann weiss
 lda k_np
 beq :+
 ldy #1
: sty pco
 lda #1
 sta pon
 lda usedj                   ; mit Handys und ohne Joystick bleibt der erste Pfeifer daheim
 bne :+
 ldx #15
pi3: lda k_np,x
 bne pi4
 dex
 bpl pi3
 bmi :+
pi4: lda #0
 sta pon
: ldx #NP-1
pi5: stx ko
 lda pon,x
 jeq pi8
 lda pst,x
 beq :+
 dec pst,x
 jmp pi8
: lda pbu,x
 and #15
 sta t4
 lda pbu,x
 lsr
 lsr
 lsr
 lsr
 and #1
 sta pld,x
 cpx #0
 bne pi6
 tay                         ; Joystick: Feuer + Richtung waehlt die Melodie
 beq pi6
 ldy t4
 lda jph,y
 beq :+
 sta pph
: lda pph
 bne :+
 lda #1
 sta pph
: lda #0
 sta t4
pi6: lda t4
 beq pi8
 inc pan,x
 lsr
 bcc :+
 lda #255
 jsr movey
: ldx ko
 lda t4
 and #2
 beq :+
 lda #1
 jsr movey
: ldx ko
 lda t4
 and #4
 beq :+
 lda #1
 sta pfa,x
 lda #255
 jsr movex
: ldx ko
 lda t4
 and #8
 beq pi8
 lda #0
 sta pfa,x
 lda #1
 jsr movex
pi8: ldx ko
 dex
 jpl pi5
 rts
jph: .byte 0,1,4,0,2,2,2,0,3,3,3,0,0,0,0,0
; begehbar? t0/t1 = x, Y = Zeile -> Z=1 ja
walk: lda t1
 lsr
 lda t0
 ror
 lsr
 lsr
 ora CLO,y
 sta p
 lda CHI,y
 ora #>MT
 sta p+1
 ldy #0
 lda (p),y
 and #$ef-$10+$01            ; Gasse (0/1) und Bruecke (16) sind frei
 and #$e0
 rts
; Kasten: x-3..x+3, y-2..y+2 bei tx0/tx1, tyy
box: ldx #3
bx1: clc
 lda t2
 adc bxx,x
 sta t0
 lda t3
 adc bxh,x
 sta t1
 lda tyy
 clc
 adc bxy,x
 tay
 jsr walk
 bne bx9
 dex
 bpl bx1
 lda #0
bx9: rts
bxx: .byte 253,3,253,3
bxh: .byte 255,0,255,0
bxy: .byte 254,254,2,2
.segment "LOWBSS"
tyy: .res 1
mvd: .res 1
.segment "CODE"
movex: sta mvd
 ldx ko
 clc
 adc pxl,x
 sta t2
 ldy #0
 lda mvd
 bpl :+
 dey
: tya
 adc pxh,x
 sta t3
 lda pyy,x
 sta tyy
 jsr box
 bne mx1
 ldx ko
 lda t2
 sta pxl,x
 lda t3
 sta pxh,x
 rts
mx1: ldx ko                  ; haengt an einer Ecke: zur Zellmitte schieben
 lda t4
 and #3
 bne mx9
 lda pyy,x
 and #$f8
 ora #4
 sta tyy
 cmp pyy,x
 beq mx3
 jsr box
 bne mx9
 ldx ko
 lda tyy
 cmp pyy,x
 bcc :+
 inc pyy,x
 rts
: dec pyy,x
mx9: rts
mx3: lda pyy,x               ; genau in der Mitte: Nachbarzeile frei?
 rts
movey: sta mvd
 ldx ko
 clc
 adc pyy,x
 sta tyy
 lda pxl,x
 sta t2
 lda pxh,x
 sta t3
 jsr box
 bne my1
 ldx ko
 lda tyy
 sta pyy,x
 rts
my1: lda t4
 and #12
 bne mx9
 ldx ko
 lda pxl,x
 and #$f8
 ora #4
 cmp pxl,x
 beq mx9
 sta t2
 jsr box
 bne mx9
 ldx ko
 lda t2
 cmp pxl,x
 bcc :+
 inc pxl,x
 rts
: dec pxl,x
 rts
; ------------------------------------------------------------ Katzen und Waechter
enemies: ldx #NE-1
en1: stx ko
 lda ekd,x
 jeq en9
 lda ecd,x
 beq :+
 dec ecd,x
: cpx #0
 lda ekd,x
 cmp #2                      ; Waechter laeuft halb so schnell, ausser er hoert etwas
 bne en2
 lda eal,x
 bne :+
 lda fram
 and #1
 jne en9
: lda fram
 and #3
 cmp #3
 jeq en9
en2: lda exl,x
 and #7
 cmp #4
 bne en5
 lda eyy,x
 and #7
 cmp #4
 bne en5
 jsr think
en5: ldx ko
 lda edi,x
 lsr
 tay
 clc
 lda eyy,x
 adc e4y,y
 sta eyy,x
 lda exl,x
 clc
 adc e4x,y
 sta exl,x
 lda exh,x
 adc e4h,y
 sta exh,x
 lda ekd,x
 cmp #2
 bne en9
 lda ecd,x
 bne en9
 ldy #NP-1                   ; Pfeifer erwischt?
en6: lda pon,y
 beq en7
 lda pst,y
 bne en7
 sec
 lda pyy,y
 sbc eyy,x
 clc
 adc #8
 cmp #17
 bcs en7
 lda pxl,y
 sec
 sbc exl,x
 sta t0
 lda pxh,y
 sbc exh,x
 sta t1
 lda t0
 clc
 adc #8
 bcc :+
 inc t1
: ldx t1
 bne en8
 cmp #17
 bcs en8
 ldx ko
 lda #110
 sta pst,y
 lda #0
 sta pph,y
 sta pld,y
 lda #200
 sta ecd,x
 lda #0
 sta eal,x
 lda #4
 sta evt
en8: ldx ko
en7: dey
 bpl en6
en9: ldx ko
 dex
 jpl en1
 rts
e4x: .byte 0,1,0,255
e4h: .byte 0,0,0,255
e4y: .byte 255,0,1,0
; neue Richtung in der Zellmitte: der Musik nach, sonst weiter oder zufaellig
think: lda exh,x
 lsr
 lda exl,x
 ror
 lsr
 lsr
 sta t0
 ldy eyy,x
 ora CLO,y
 sec
 sbc #65
 sta p
 sta q
 lda CHI,y
 ora #>MD
 sbc #0
 sta p+1
 sec
 sbc #>(MD-MT)
 sta q+1
 lda #0
 sta eal,x
 lda ecd,x
 bne th5
 ldy #65
 lda (p),y
 cmp #15
 bcs th5
 sta t1
 clc
 lda p+1
 adc #>(MO-MD)
 sta pt+1
 lda p
 sta pt
 lda (pt),y
 tay
 lda ekd,x
 cmp #1                      ; Katzen kommen nur zu lauter Musik
 beq thl
 lda t1
 cmp #7                      ; Waechter: nah auch leises Spiel, fern nur lautes
 bcc :+
thl: lda pld,y
 beq th5
: lda pph,y
 beq th5
 lda #1
 sta eal,x
 ldx #3                      ; kleinste Entfernung ringsum
th1: ldy e4o,x
 lda (p),y
 cmp t1
 bcs th2
 lda (q),y
 and #$e0
 bne th2
 txa
 asl
 ldx ko
 sta edi,x
 rts
th2: dex
 bpl th1
th5: jsr rand
 and #7
 beq th6
 ldx ko
 lda edi,x                   ; geradeaus
 lsr
 tax
 ldy e4o,x
 lda (q),y
 and #$e0
 beq th9
th6: lda #10
 sta t2
th7: jsr rand
 and #6
 sta t1
 ldx ko
 eor #4
 cmp edi,x
 beq th8
 lda t1
 lsr
 tax
 ldy e4o,x
 lda (q),y
 and #$e0
 bne th8
th10: ldx ko
 lda t1
 sta edi,x
th9: rts
th8: dec t2
 bne th7
 ldx ko
 lda edi,x
 eor #4
 sta t1
 jmp th10
e4o: .byte 1,66,129,64
; ------------------------------------------------------------ Wasser bewegen: je Bild ein Viertel der Zellen
water: lda fram
 and #3
 tax
wa1: cpx wcnt
 bcs wa9
 lda WLL,x
 sta q
 lda WLH,x
 sta q+1
 ldy #7
: lda (q),y
 asl
 adc #0
 sta (q),y
 dey
 cpy #2
 bne :-
 inx
 inx
 inx
 inx
 bne wa1
wa9: rts
; Rattendichte um den lautesten Pfeifer (5x5 Zellen) -> densi 0-15
density: lda fram
 and #3
 cmp #1
 bne wa9
 ldx #0
: lda pon,x
 beq :+
 lda pph,x
 bne de1
: inx
 cpx #NP
 bne :--
 lda densi
 beq :+
 dec densi
: rts
de1: lda pxh,x
 lsr
 lda pxl,x
 ror
 and #$fc
 sec
 sbc #8
 bcs :+
 lda #0
: cmp #136
 bcc :+
 lda #136
: asl
 sta q
 lda #0
 rol
 sta q+1
 lda pyy,x
 sec
 sbc #16
 bcs :+
 lda #0
: cmp #143
 bcc :+
 lda #143
: tay
 lda BLO,y
 clc
 adc q
 sta q
 lda BHI,y
 adc q+1
 sta q+1
 lda #0
 sta t0
 sta t1
 ldx #5
 stx t2
de2: ldy #39
de3: lda (q),y
 tax
 lda POP,x
 clc
 adc t0
 sta t0
 bcc :+
 inc t1
: dey
 bpl de3
 lda q
 clc
 adc #<320
 sta q
 lda q+1
 adc #>320
 sta q+1
 dec t2
 bne de2
 lda t0                      ; 0-1600 -> 0-15
 asl
 rol t1
 lda t1
 asl
 cmp #16
 bcc :+
 lda #15
: sta densi
 rts
splashes: ldx #3
: lda splt,x
 beq :+
 dec splt,x
: dex
 bpl :--
 rts
; ------------------------------------------------------------ Spriteliste bauen: Feinde, Pfeifer, Platscher
; t0/t1 = x, A = y (Fuesse), X = Bild, Y = Farbe
.macro ADDSPR
 jsr addspr
.endmacro
sprites: lda snew             ; letzte Liste noch nicht abgeholt
 beq :+
 rts
: lda #0
 sta tn
 ldx #NE-1
sp_1: stx ko
 lda ekd,x
 beq sp_2
 lda exl,x
 sta t0
 lda exh,x
 sta t1
 lda edi,x                   ; Blick: nach links bei 6, sonst gemerkt
 cmp #6
 bne :+
 lda #1
 bne :++
: lda #0
: sta t2
 lda fram
 lsr
 lsr
 lsr
 and #1
 asl
 ora t2
 ldy ekd,x
 cpy #1
 beq :+
 clc
 adc #4
 ldy #14
 .byte $2c
: ldy #8
 clc
 adc #4
 sta t2
 lda eyy,x
 ldx t2
 jsr addspr
sp_2: ldx ko
 dex
 bpl sp_1
 ldx #NP-1
sp_3: stx ko
 lda pon,x
 beq sp_6
 lda pxl,x
 sta t0
 lda pxh,x
 sta t1
 lda pan,x
 lsr
 lsr
 and #2
 ora pfa,x
 sta t2
 ldy pco,x
 lda pst,x                   ; erschrocken: blinkt
 beq :+
 and #4
 beq :+
 ldy #15
: lda pyy,x
 ldx t2
 jsr addspr
 ldx ko
 lda pph,x                   ; Note ueber dem Kopf
 beq sp_6
 lda pst,x
 bne sp_6
 lda pld,x
 bne :+
 lda fram
 and #32
 beq sp_6
: lda fram
 lsr
 lsr
 and #7
 sta t2
 lda pyy,x
 sec
 sbc #14
 sbc t2
 bcc sp_6
 pha
 lda pph,x
 tay
 lda phc,y
 tay
 pla
 ldx #18
 jsr addspr
sp_6: ldx ko
 dex
 bpl sp_3
 ldx #3
sp_7: stx ko
 lda splt,x
 beq sp_8
 lsr
 lsr
 and #3
 sta t2
 lda #2
 sec
 sbc t2
 asl
 adc #12
 sta t2
 lda splx,x
 sta t0
 lda splh,x
 sta t1
 lda sply,x
 clc
 adc #4
 ldy #3
 ldx t2
 jsr addspr
sp_8: ldx ko
 dex
 bpl sp_7
; nach y ordnen (Einfuegen)
 ldx #0
so1: cpx tn
 beq so9
 lda ty,x
 sta t0
 stx t1
 txa
 tay
so2: dey
 bmi so3
 lda sord,y
 sta t2
 tax
 lda ty,x
 cmp t0
 bcc so3
 beq so3
 lda t2
 sta sord+1,y
 jmp so2
so3: iny
 lda t1
 sta sord,y
 ldx t1
 inx
 bne so1
so9: lda slist               ; in die unsichtbare Liste schreiben
 eor #32
 tay
 ldx #0
so4: cpx tn
 beq so5
 stx t0
 lda sord,x
 tax
 lda ty,x
 sta sy,y
 lda txl,x
 sta sx,y
 lda txh,x
 sta sxh,y
 lda tp,x
 sta sp_,y
 lda tc,x
 sta sc,y
 iny
 ldx t0
 inx
 bne so4
so5: stx snewn
 lda #1
 sta snew
 rts
phc: .byte 0,7,10,8,3
addspr: stx t3
 ldx tn
 cpx #31
 bcs as9
 clc
 adc #33
 sta ty,x
 lda t0
 adc #12                     ; +24-12
 sta txl,x
 lda t1
 adc #0
 sta txh,x
 lda t3
 clc
 adc #16
 sta tp,x
 tya
 sta tc,x
 inc tn
as9: rts
; ------------------------------------------------------------ Raster-IRQ: Spriteliste auf 8 Sprites verteilen, Klang
irq: lda mi
 cmp mend
 beq irtop
 jmp irmux
irtop: lda snew
 beq :+
 lda slist
 eor #32
 sta slist
 lda snewn
 sta snum
 lda #0
 sta snew
: lda slist
 sta mi
 clc
 adc snum
 sta mend
 lda snum
 cmp #8
 bcc :+
 lda #8
: tax
 lda enb,x
 sta $d015
 lda #0
 sta shad
 stx mz+5
: lda mz+5
 beq :+
 ldx mi
 jsr put
 inc mi
 dec mz+5
 bne :-
: jsr sndtick
 lda mi
 cmp mend
 beq irlast
 jsr mxline
 sta $d012
 jmp k_irqdef
irlast: lda #$fb
 sta $d012
 jmp k_irqdef
irmux: jsr mxline
 sec
 sbc $d012
 beq :+
 bmi :+
 cmp #2
 bcc :+
 clc                         ; noch nicht so weit
 adc $d012
 sta $d012
 jmp k_irqx
: ldx mi
 jsr put
 inc mi
 lda mi
 cmp mend
 bne irmux
 lda #$fb
 sta $d012
 jmp k_irqx
mxline: ldx mi               ; Zeile, ab der Sprite mi-8 fertig ist
 lda sy-8,x
 clc
 adc #21
 cmp #$fa
 bcc :+
 lda #$fa
: rts
put: lda slist                ; Eintrag X -> Hardware-Sprite (X & 7)
 txa
 and #7
 tay
 lda enb1,y
 sta mz
 lda sp_,x
 sta SCR+$3f8,y
 lda sc,x
 sta $d027,y
 lda sxh,x
 beq :+
 lda shad
 ora mz
 bne :++
: lda mz
 eor #$ff
 and shad
: sta shad
 sta $d010
 tya
 asl
 tay
 lda sx,x
 sta $d000,y
 lda sy,x
 sta $d001,y
 rts
enb: .byte 0,1,3,7,15,31,63,127,255
enb1: .byte 1,2,4,8,16,32,64,128
; ------------------------------------------------------------ Zeitbalken: Zeile 24, 38 Zellen; der Mond wird zur Sonne
timebar: dec tcnt
 bne tb9
 lda tper
 sta tcnt
 lda tpos+1
 sta t1
 lda tpos
 lsr t1
 ror
 lsr
 lsr
 tax                         ; Zelle
 inx
 lda tpos
 and #7
 tay
 lda tbm,y
 sta t0
 stx t2
 lda BC8L,x
 sta q
 lda BC8H,x
 sta q+1
 ldy #5
: lda t0
 sta (q),y
 dey
 cpy #1
 bne :-
 lda tbc,x
 sta SCR+24*40,x
 inc tpos
 bne :+
 inc tpos+1
: lda t2                     ; Morgengrauen
 ldy #0
 cmp #26
 bcc :+
 ldy #11
 cmp #35
 bcc :+
 ldy #4
: sty dawn
 lda tpos+1
 beq tb9
 lda tpos
 cmp #<304
 bcc tb9
 lda #2
 sta stat
tb9: rts
tbm: .byte $80,$c0,$e0,$f0,$f8,$fc,$fe,$ff
tbc: .byte 0
 .repeat 12
 .byte $60
 .endrepeat
 .repeat 8
 .byte $e0
 .endrepeat
 .repeat 6
 .byte $40
 .endrepeat
 .repeat 5
 .byte $a0
 .endrepeat
 .repeat 4
 .byte $80
 .endrepeat
 .repeat 4
 .byte $70
 .endrepeat
BC8L: .repeat 40,i
 .byte <(BMP+24*320+i*8)
.endrepeat
BC8H: .repeat 40,i
 .byte >(BMP+24*320+i*8)
.endrepeat
; ------------------------------------------------------------ Zahlen und Melodie unten, Stand an die Handys
hud: lda drl
 cmp dlast
 bne hu1
 lda drh
 cmp dlast+1
 beq hu2
hu1: lda drl
 sta dlast
 lda drh
 sta dlast+1
 lda drl
 ldx drh
 jsr k_dec
 ldx #23
 ldy #7
 jsr k_bmprint
 lda drh
 cmp goh
 bcc hu2
 bne :+
 lda drl
 cmp gol
 bcc hu2
: lda #1
 sta stat
hu2: lda pph
 cmp hudt
 beq hu3
 sta hudt
 tax
 lda phn,x
 sta k_s
 lda phn2,x
 sta k_s+1
 ldx #23
 ldy #26
 jsr k_bmprint
 ldx hudt
 lda phc,x
 asl
 asl
 asl
 asl
 ldx #13
: sta SCR+23*40+26,x
 dex
 bpl :-
hu3: lda gdirty
 beq :+
 jsr gnawmap
: lda fram                   ; alle 32 Bilder ein Handy
 lsr
 bcs hu9
 and #15
 tax
 lda k_np,x
 beq hu9
 lda psl+1,x
 sta k_sbuf+2
 lda psh+1,x
 sta k_sbuf+3
 lda pph+1,x
 sta k_sbuf+4
 lda drl
 sta k_sbuf+5
 lda drh
 sta k_sbuf+6
 lda gol
 sta k_sbuf+7
 lda goh
 sta k_sbuf+8
 lda tpos+1
 lsr
 lda tpos
 ror
 sta k_sbuf+9
 lda pst+1,x
 sta k_sbuf+10
 lda level
 sta k_sbuf+11
 lda #1
 ldy #10
 jmp k_send
hu9: rts
phn: .byte <ph0,<ph1,<ph2,<ph3,<ph4
phn2: .byte >ph0,>ph1,>ph2,>ph3,>ph4
ph0: .byte "FL\TE SCHWEIGT",$ff
ph1: .byte 91," FOLGT MIR   ",$ff
ph2: .byte 91," HAUT AB     ",$ff
ph3: .byte 91," NAGT        ",$ff
ph4: .byte 91," STILLHALTEN ",$ff
