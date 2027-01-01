; Ablauf einer Runde, Anzeige, Sprites, Tabelle, Siegerbild
.segment "CODE"
playround: lda round          ; 0 Sumo 1 Bombe 2 Stuehle
: cmp #3
 bcc :+
 sbc #3
 bcs :-
: sta game
 jsr roster
 jsr place
 lda #1
 sta hon
 lda #0
 sta phase
 sta flash
 ldx #3
: sta fxt,x
 dex
 bpl :-
 ldx #2
 lda #255
: sta bh,x
 dex
 bpl :-
 ldx game
 beq :+
 dex
 beq :++
 jsr chair_i
 lda #0                      ; waehrend der Karte laeuft keine Uhr
 beq :+++
: jsr sumo_i
 jmp :++
: jsr bomb_i
: ldx game
 inx
 stx mus
 lda #200                    ; Karte und Vorzaehlen
 sta tcd
pr1: jsr frame
 jsr rulecard
 lda tcd
 cmp #150
 beq :+
 cmp #100
 beq :+
 cmp #50
 bne :++
: lda #6
 sta ev2
: dec tcd
 bne pr1
 lda #10
 sta ev2
pr2: jsr input_
 jsr physics
 jsr bounds
 jsr collide
 jsr bounds
 ldx game
 beq :+
 dex
 beq :++
 jsr chairs
 jmp :+++
: jsr sumo
 jmp :++
: jsr bomb
: jsr fallers
 jsr frame
 lda phase
 bne pr3
 lda aliv
 cmp #2
 bcs pr2
pr3: ldx #15                 ; Rundensieger: alle, die uebrig sind
 lda #255
 sta winr
pr4: lda st,x
 beq pr5
 cmp #2
 bcc :+
 cmp #4
 bne pr5
: lda #1
 sta plc,x
 stx winr
pr5: dex
 bpl pr4
 jsr points
 lda #11
 sta ev2
 lda #0
 sta mus
 lda #150
 sta tcd
pr6: jsr physics             ; Auslaufen
 jsr bounds
 jsr collide
 jsr bounds
 jsr fallers
 jsr frame
 jsr winbanner
 ldx winr                    ; der Sieger huepft
 bmi :+
 lda #0
 sta jb,x
: dec tcd
 bne pr6
 ldx #2
 lda #255
: sta bh,x
 dex
 bpl :-
 rts
tcd: .byte 0
hon: .byte 0
winr: .byte 0
; Bild aufbauen: warten+tauschen, aufraeumen, zeichnen, Anzeige
frame: jsr step
 jsr sprites
 jsr restore
 jsr drawall
 jsr hud
 lda frm                     ; Stand an ein Handy
 and #15
 tax
 lda kind,x
 cmp #1
 bne fr9
 lda frm
 and #16
 bne fr9
 lda game
 sta k_sbuf+2
 lda st,x
 sta k_sbuf+3
 lda sco,x
 sta k_sbuf+4
 lda plc,x
 sta k_sbuf+5
 lda #0
 sta t0
 ldy #2
fr1: txa
 cmp bh,y
 bne :+
 inc t0
: dey
 bpl fr1
 lda t0
 sta k_sbuf+6
 lda round
 sta k_sbuf+7
 lda self,x
 sta k_sbuf+8
 lda nround
 sta k_sbuf+9
 lda foto,x
 sta k_sbuf+10
 lda bots
 sta k_sbuf+11
 lda #1
 ldy #10
 jmp k_send
fr9: rts
points: ldx #15
: ldy plc,x
 lda kind,x
 bne :+
 tay
: lda ptab,y
 sta gain,x
 clc
 adc sco,x
 sta sco,x
 dex
 bpl :--
 rts
ptab: .byte 0,10,8,6,5,4,3,2,1,0,0,0,0,0,0,0,0
; ------------------------------------------------------------ Kopfzeile
hud: lda hon
 jeq hu9
 ldx hb
 lda hudd,x
 beq hu9
 lda #0
 sta hudd,x
lda #$ff
 sta tst
 lda #$17
 sta tcol
 lda #$aa
 sta tst
 ldx game
 jsr gname
 ldx #0
 ldy #1
 jsr tx
 lda #$ff
 sta tst
 LDW k_s,thud
 ldx #0
 ldy #31
 jsr tx
 lda aliv
 ldx #0
 jsr k_dec
 LDW k_s,k_num+3
 ldx #0
 ldy #36
 jsr tx
 lda #' '
 sta txt
 sta txt+1
 LDW k_s,thr
 ldx #0
 ldy #15
 jsr tx
 lda round
 clc
 adc #1
 ldx #0
 jsr k_dec
 LDW k_s,k_num+3
 ldx #0
 ldy #20
 jsr tx
hu9: rts
gname: lda gnl,x
 sta k_s
 lda gnh,x
 sta k_s+1
 rts
; ------------------------------------------------------------ Regelkarte
band: sta t1                 ; A Zeile, X Hoehe: schwarzes Band ueber die ganze Breite
 stx t3
 lda #0
 sta t0
 lda #40
 sta t2
 jmp bar
rulecard: lda tcd              ; im letzten Augenblick sieht man, wo man steht
 cmp #50
 jcc rc1
 lda #9
 ldx #7
 jsr band
 ldx game
 lda gcol,x
 sta tcol
 lda #$aa
 sta tst
 ldx game
 jsr gname
 ldx #10
 jsr cbig
 lda #$ff
 sta tst
 lda #$bf
 sta tcol
 ldx game
 lda gr1l,x
 sta k_s
 lda gr1h,x
 sta k_s+1
 ldx #13
 jsr ctx
 ldx game
 lda gr2l,x
 sta k_s
 lda gr2h,x
 sta k_s+1
 ldx #14
 jsr ctx
rc1: lda tcd
 cmp #150
 bcs rc9
 ldx #'1'
 cmp #50
 bcc :+
 inx
 cmp #100
 bcc :+
 inx
: stx tcnt
 lda #18
 sta t0
 lda #5
 sta t1
 lda #4
 sta t2
 lda #4
 sta t3
 jsr bar
 LDW k_s,tcnt
 lda #$27
 sta tcol
 lda #$aa
 sta tst
 ldx #6
 jsr cbig
rc9: rts
tcnt: .byte "3",$ff
winbanner: lda #10
 ldx #5
 jsr band
 lda #$ff
 sta tst
 lda #$bf
 sta tcol
 ldx winr
 bpl :+
 LDW k_s,tnobody
 ldx #12
 jmp ctx
: jsr name
 ldx winr
 lda RAMP,x
 sta tcol
 lda #$aa
 sta tst
 ldx #11
 jsr cbig
 lda #$ff
 sta tst
 ldx game
 lda gwl,x
 sta k_s
 lda gwh,x
 sta k_s+1
 ldx #13
 jmp ctx
; Name von Platz X nach txt, k_s = txt
name: lda kind,x
 cmp #1
 beq nm1
 txa
 asl
 asl
 asl
 tay
 ldx #0
: lda botn,y
 sta txt,x
 iny
 inx
 cpx #8
 bne :-
 beq nm2
nm1: txa
 asl
 asl
 asl
 tay
 ldx #0
: lda k_pname,y
 sta txt,x
 iny
 inx
 cpx #8
 bne :-
nm2: ldx #8                  ; Leerzeichen hinten weg
: dex
 beq :+
 lda txt,x
 beq :-
: inx
 lda #$ff
 sta txt,x
 LDW k_s,txt
 rts
; ------------------------------------------------------------ Sprites: Bomben 0-2, Pfeil 3, Effekte 4-7
sprites: lda #0
 sta t0                      ; Freigabe
 sta t1                      ; hohe Bits
 ldx #2
sp1: lda bh,x
 bmi sp3
 tay
 lda frm
 lsr
 lsr
 and #1
 ora #16
 sta $43f8,x
 sta $83f8,x
 lda #2
 sta t2
 lda bth,x
 bne :+
 lda btl,x
 cmp #100
 bcs :+
 and #4
 beq :+
 lda #7
 sta t2
: lda t2
 sta $d027,x
 lda ym,y
 clc
 adc #36
 sta t3
 lda xm,y
 jsr putspr
sp3: dex
 bpl sp1
 ldx #15                     ; Pfeil ueber dem Joystickspieler
: lda kind,x
 cmp #2
 bne :+
 lda st,x
 cmp #1
 beq sp4
: dex
 bpl :--
 bmi sp5
sp4: lda usedj
 beq sp5
 lda tcd
 bne :+                      ; beim Vorzaehlen und danach ab und zu
 lda frm
 and #$c0
 bne sp5
: txa
 tay
 ldx #3
 lda #20
 sta $43fb
 sta $83fb
 lda #2
 sta $d02a
 lda frm
 lsr
 lsr
 and #3
 clc
 adc #34
 adc ym,y
 sta t3
 lda xm,y
 jsr putspr
sp5: ldx #3
sp6: lda fxt,x
 beq sp9
 dec fxt,x
 lda fxk,x
 cmp #2
 bne :+
 lda fxt,x                   ; Rumms: zwei Bilder im Wechsel
 lsr
 lsr
 and #1
 ora #18
 bne :++
: lda #21
: sta $43fc,x
 sta $83fc,x
 ldy #7
 lda fxk,x
 cmp #2
 beq :+
 ldy #14
: tya
 sta $d02b,x
 lda fxy,x
 clc
 adc #56
 sta t3
 lda fxx,x
 inx
 inx
 inx
 inx
 jsr putspr
 dex
 dex
 dex
 dex
sp9: dex
 bpl sp6
 lda t0
 sta $d015
 lda t1
 sta $d010
 lda flash
 beq :+
 dec flash
 lda flash
 and #3
 tay
 lda flc,y
: sta $d020
 rts
flc: .byte 0,2,7,2
; Sprite X an A (Doppelpunkte des Gesichts), Zeile t3
putspr: clc
 adc #16
 asl
 pha
 bcc :+
 lda sbit,x
 ora t1
 sta t1
: lda sbit,x
 ora t0
 sta t0
 txa
 asl
 tay
 pla
 sta $d000,y
 lda t3
 sta $d001,y
 rts
sbit: .byte 1,2,4,8,16,32,64,128
; ------------------------------------------------------------ Tabelle und Menue: 4 x 4 Felder zu 10 x 6 Zellen
; ord2: Reihenfolge; t = 0 Menue, 1 Zwischenstand
.segment "LOWBSS"
or2: .res 16
tmode: .res 1
tix: .res 1
.segment "CODE"
grid: sta tmode
 lda #0
 sta hon
 ldx #15
: txa
 sta or2,x
 dex
 bpl :-
 lda tmode
 beq gr2
 ldx #1                      ; nach Punkten ordnen; leere Plaetze ans Ende
so1: stx t0
 lda or2,x
 sta t1
 jsr val
 sta t2
 ldx t0
so2: dex
 bmi so3
 stx t3
 lda or2,x
 jsr val
 ldx t3
 cmp t2
 bcs so3
 lda or2,x
 sta or2+1,x
 jmp so2
so3: inx
 lda t1
 sta or2,x
 ldx t0
 inx
 cpx #16
 bne so1
gr2: jsr step                ; in den verdeckten Puffer malen
 jsr clearall
 lda #1
 jsr floor
 lda #0
 sta $d015
 sta $d020
 lda #0
 sta tix
gr3: ldx tix
 lda or2,x
 tax
 stx fi
 lda kind,x
 bne :+
 lda tmode                   ; freie Plaetze im Menue
 jne gr8
 LDW k_s,tfrei
 lda #$cb
 sta tcol
 lda #$55
 sta tst
 jsr gpos
 lda t0
 clc
 adc #1
 tay
 ldx t1
 inx
 inx
 inx
 jsr tx
 jmp gr8
: jsr name
 ldx fi
 lda RAMP,x
 sta tcol
 lda #$aa
 sta tst
 jsr gpos
 lda t0
 clc
 adc #1
 tay
 ldx t1
 jsr tx
 ldx fi
 lda tmode
 beq gr7
 lda sco,x                   ; Punkte gross, Zuwachs klein
 ldx #0
 jsr k_dec
 jsr skip0
 lda #$bf
 sta tcol
 lda #$ff
 sta tst
 jsr gpos
 lda t0
 clc
 adc #6
 tay
 ldx t1
 inx
 inx
 jsr bigtx
 ldx fi
 lda gain,x
 beq gr8
 ldx #0
 jsr k_dec
 jsr skip0
 ldy #0
 lda #'+'
 sta txt
: lda (k_s),y
 sta txt+1,y
 bmi :+
 iny
 bne :-
: LDW k_s,txt
 lda #$5d
 sta tcol
 lda #$aa
 sta tst
 jsr gpos
 lda t0
 clc
 adc #6
 tay
 ldx t1
 inx
 inx
 inx
 inx
 jsr tx
 jmp gr8
gr7: ldy kind,x              ; Menue: wer ist das
 lda foto,x
 beq :+
 ldy #4
:
 lda kdl-1,y
 sta k_s
 lda kdh-1,y
 sta k_s+1
 lda #$cb
 sta tcol
 lda #$55
 sta tst
 jsr gpos
 lda t0
 clc
 adc #6
 tay
 ldx t1
 inx
 inx
 inx
 jsr tx
gr8: inc tix
 lda tix
 cmp #16
 jne gr3
 rts
; Feld tix -> t0 Spalte, t1 Zeile
gpos: lda tix
 and #3
 tay
 lda gpx,y
 sta t0
 lda tix
 lsr
 lsr
 tay
 lda gpy,y
 sta t1
 lda tmode                   ; hoechstens 8: Tabelle in die Mitte
 beq :+
 lda nact
 cmp #9
 bcs :+
 lda t1
 adc #5
 sta t1
:
 ldx fi
 rts
gpx: .byte 0,10,20,30
gpy: .byte 1,7,13,19
val: tax                     ; Sortierwert: Punkte+1, leer 0
 lda kind,x
 beq :+
 lda sco,x
 clc
 adc #1
: rts
skip0: ldy #0                ; k_num ohne fuehrende Leerzeichen -> k_s
: lda k_num,y
 bne :+
 iny
 bne :-
: tya
 clc
 adc #<k_num
 sta k_s
 lda #>k_num
 adc #0
 sta k_s+1
 rts
; Gesichter auf ihre Felder, leicht wippend
gfaces: ldx #15
: lda #0
 sta st,x
 dex
 bpl :-
 lda #0
 sta tix
gf1: ldx tix
 lda or2,x
 tax
 lda kind,x
 beq gf2
 lda #1
 sta st,x
 lda #40
 sta rows_,x
 stx fi
 jsr gpos
 lda t1
 clc
 adc #1
 asl
 asl
 asl
 sta ym,x
 lda t0
 asl
 asl
 sta t2
 lda tix
 asl
 asl
 asl
 adc frm
 and #63
 tay
 lda bob,y
 lsr
 clc
 adc t2
 sta xm,x
gf2: inc tix
 lda tix
 cmp #16
 bne gf1
 rts
bob: .res 40,0
 .byte 0,1,1,2,2,3,3,3,4,4,4,4,4,3,3,3,2,2,1,1,0,0,0,0
; warten auf Feuer: C=1 gedrueckt
fire: lda k_new
 ldx #15
: ora k_pnew,x
 dex
 bpl :-
 and #$30
 cmp #1
 rts
table: lda #1
 jsr grid
 lda #$aa
 sta tst
 lda #$27
 sta tcol
 LDW k_s,ttab
 ldx #0
 jsr ctx
 jsr commit
 lda #12
 sta ev2
 lda #4
 sta mus
 LDW tim,300
tb1: jsr gfaces
 jsr frame
 jsr fire
 bcs :+
 lda tim
 bne :++
 dec tim+1
 bpl :++
: rts
: dec tim
 jmp tb1
menu: lda #4
 sta mus
 lda #0
 sta cdn
 sta hon
mn0: jsr roster
 lda #0
 jsr grid
 jsr title
 lda #$ff
 sta tst
 LDW k_s,tmen2
 ldx #0
 ldy #18
 jsr tx
 lda nround
 clc
 adc #'0'
 sta tnr+3
 lda #$aa
 sta tst
 LDW k_s,tnr
 ldx #0
 ldy #27
 jsr tx
 LDW k_s,tban                ; C64-Spieler
 lda bots
 cmp #8
 beq :+
 LDW k_s,tbaus
: ldx #0
 ldy #32
 jsr tx
 jsr commit
 ldx #15
: jsr kval
 sta kold,x
 dex
 bpl :-
mn1: jsr gfaces
 jsr frame
 lda tdn
 beq :+
 dec tdn
 jsr title
: jsr fire                    ; Feuer startet, aber nicht mitten in ein Selfie hinein
 ror t6
 jsr nfoto
 lda cdn
 bne mn5
 bit t6
 bpl mn7
 lda t5
 beq mn9
 lda #60
 sta cdn
 bne mn6
mn5: lda t5                   ; alle fertig
 beq mn9
 dec cdf
 bne mn7
 dec cdn
 beq mn9
mn6: lda #50
 sta cdf
 lda #2
 sta tdn
 lda cdn                     ; Rest auch aufs Handy
 jsr mnsec
mn7:
 lda k_key                   ; C = C64-Spieler an oder aus
 cmp #'C'|$80
 bne :+
 jsr botsw
 jmp mn0
:
 lda k_new
 and #1
 beq :+
 lda nround
 cmp #9
 beq mn3
 adc #3
 sta nround
 jmp mn0
: lda k_new
 and #2
 beq mn3
 lda nround
 cmp #3
 beq mn3
 sbc #3
 sta nround
 jmp mn0
mn3: lda frm                 ; hat sich die Runde geaendert?
 and #15
 jne mn1
 jsr roster
 ldx #15
: jsr kval
 cmp kold,x
 jne mn0
 dex
 bpl :-
 jmi mn1
mn9: lda #0                  ; es geht los, auch fuer die mit offener Kamera
 sta cdn
mnsec: sta k_sbuf+2
 lda #2
 ldx #255
 ldy #1
 jmp k_send
kval: lda foto,x
 asl
 asl
 ora kind,x
 rts
nfoto: ldx #15                ; t5 = wie viele Handys noch fotografieren
 lda #0
 sta t5
: lda kind,x
 cmp #1
 bne :+
 lda foto,x
 beq :+
 inc t5
: dex
 bpl :--
 rts
title: lda #$aa
 sta tst
 lda #$27
 sta tcol
 LDW k_s,tmen
 lda cdn
 beq :++
 ldx #'0'-1                  ; zwei Stellen
 sec
: inx
 sbc #10
 bcs :-
 adc #10+'0'
 sta twar+13
 stx twar+12
 LDW k_s,twar
: ldx #0
 ldy #1
 jmp tx
.segment "LOWBSS"
kold: .res 16
.segment "CODE"
; ------------------------------------------------------------ Siegerbild
winner: lda #1               ; ordnet nach Punkten
 jsr grid
 jsr clearall
 lda or2
 sta winr
 tax
 ora #>FACE
 sta s0+1
 lda #0
 sta s0
 lda #0                      ; Gesicht dreifach: Spalte 2-16, Zeile 7-21
 sta t0                      ; x 0-19
wi1: lda #0
 sta t1                      ; y 0-39
wi2: lda t0                  ; Farbe holen: Byte x/4*40+y
 lsr
 lsr
 tay
 lda m40,y
 clc
 adc t1
 tay
 lda (s0),y
 sta t2
 lda t0
 and #3
 tay
: cpy #3
 beq :+
 lsr t2
 lsr t2
 iny
 bne :-
: lda t2
 and #3
 beq wi4
 sta t2
 lda t1                      ; 3x3 Punkte bei (8+3x, 56+3y)
 asl
 adc t1
 adc #56
 sta t4
 lda #3
 sta t6
wi3: lda t0
 asl
 adc t0
 adc #8
 ldx t4
 jsr plot3
 inc t4
 dec t6
 bne wi3
wi4: inc t1
 lda t1
 cmp #40
 bne wi2
 inc t0
 lda t0
 cmp #20
 bne wi1
 ldx winr
 lda RAMP,x
 sta t3
 ldx #7                      ; Farben 15 x 15 Zellen
wi5: lda RSL,x
 sta p
 lda RSH,x
 clc
 adc sch
 sta p+1
 ldy #2
 lda t3
: sta (p),y
 iny
 cpy #17
 bne :-
 inx
 cpx #22
 bne wi5
 lda #$aa
 sta tst
 lda #$27
 sta tcol
 LDW k_s,twi1
 ldx #1
 jsr cbig
 ldx winr
 jsr name
 ldx winr
 lda RAMP,x
 sta tcol
 ldx #7
 ldy #20
 jsr bigtx
 ldx winr
 lda sco,x
 ldx #0
 jsr k_dec
 jsr skip0
 lda #$ff
 sta tst
 lda #$bf
 sta tcol
 ldx #10
 ldy #20
 jsr tx
 LDW k_s,tpkt
 ldx #10
 ldy #24
 jsr tx
 LDW k_s,twi2
 ldx #4
 jsr ctx
 ldx #15                     ; der Letzte
: ldy or2,x
 lda kind,y
 bne :+
 dex
 bne :-
: tya
 tax
 stx t6
 jsr name
 ldx t6
 lda RAMP,x
 sta tcol
 lda #$aa
 sta tst
 ldx #20
 ldy #20
 jsr tx
 lda #$cb
 sta tcol
 lda #$aa
 sta tst
 LDW k_s,twi3
 ldx #19
 ldy #20
 jsr tx
 LDW k_s,twi4
 ldx #21
 ldy #20
 jsr tx
 jsr commit
 lda #13
 sta ev2
 lda #4
 sta mus
 ldx #7                      ; Konfetti
: jsr rand
 sta cfx,x
 txa
 asl
 asl
 asl
 asl
 asl
 sta cfy,x
 dex
 bpl :-
 LDW tim,900
wi6: ldx #15                 ; zweiter und dritter wippen mit
 lda #0
: sta st,x
 dex
 bpl :-
 ldx #1
wi7: ldy or2,x
 lda kind,y
 beq :+
 lda #1
 sta st,y
 lda #40
 sta rows_,y
 lda wix-1,x
 sta xm,y
 txa
 pha
 asl
 asl
 asl
 asl
 adc frm
 and #63
 tax
 lda bob,x
 clc
 adc #100
 sta ym,y
 pla
 tax
: inx
 cpx #3
 bne wi7
 jsr step
 jsr confetti
 jsr restore
 jsr drawall
 lda tim
 bne :+
 dec tim+1
: dec tim
 lda tim+1
 cmp #3
 bcs wi6                     ; erst ein wenig feiern lassen
 ora tim
 beq :+
 jsr fire
 bcc wi6
: lda #0
 sta $d015
 rts
wix: .byte 88,116
m40: .byte 0,40,80,120,160
; drei Doppelpunkte der Farbe t2 bei Spalte A, Zeile X
plot3: sta t5
 txa
 pha
 lsr
 lsr
 lsr
 tax
 lda RBL,x
 sta p
 lda RBH,x
 clc
 adc bmh
 sta p+1
 pla
 and #7
 sta m1
 lda #3
 sta m2
pt1: lda t5
 and #3
 tay
 ldx t2
 lda t5
 and #$fc
 asl
 sta q
 lda #0
 rol
 clc
 adc p+1
 sta q+1
 lda q
 clc
 adc p
 sta q
 bcc :+
 inc q+1
: tya
 clc
 adc pto,x
 tax
 lda ptm,x
 ldy m1
 ora (q),y
 sta (q),y
 inc t5
 dec m2
 bne pt1
 rts
pto: .byte 0,0,4,8
ptm: .byte $40,$10,$04,$01,$80,$20,$08,$02,$c0,$30,$0c,$03
.segment "LOWBSS"
cfx: .res 8
cfy: .res 8
.segment "CODE"
confetti: lda #0
 sta t1
 ldx #7
cf1: txa
 and #1
 ora #22
 sta $43f8,x
 sta $83f8,x
 lda frm
 lsr
 lsr
 lsr
 and #1
 sta t2
 txa
 clc
 adc t2
 and #7
 tay
 lda cfc,y
 sta $d027,x
 inc cfy,x
 txa
 and #1
 clc
 adc cfy,x
 sta cfy,x
 txa
 asl
 tay
 lda cfy,x
 sta $d001,y
 lda cfx,x
 and #$f8
 lsr
 clc
 adc cfo,x
 asl
 sta $d000,y
 bcc :+
 lda sbit,x
 ora t1
 sta t1
: dex
 bpl cf1
 lda t1
 sta $d010
 lda #255
 sta $d015
 rts
cfc: .byte 7,13,10,14,3,8,4,5
cfo: .byte 8,24,40,12,30,44,20,36
; ------------------------------------------------------------ Texte
gcol: .byte $e3,$2a,$87
gnl: .byte <gn0,<gn1,<gn2
gnh: .byte >gn0,>gn1,>gn2
gn0: .byte "EISSCHOLLE",$ff
gn1: .byte "BOMBE",$ff
gn2: .byte "ST]HLETANZ",$ff
gr1l: .byte <ga0,<gb0,<gc0
gr1h: .byte >ga0,>gb0,>gc0
gr2l: .byte <ga1_,<gb1,<gc1
gr2h: .byte >ga1_,>gb1,>gc1
ga0: .byte "SCHUBS DIE ANDEREN INS WASSER.",$ff
ga1_: .byte "FEUER = ANLAUF. DAS EIS SCHMILZT.",$ff
gb0: .byte "BER]HRE JEMANDEN, DANN HAT ER SIE.",$ff
gb1: .byte "WER SIE BEIM KNALL HAT, IST RAUS.",$ff
gc0: .byte "MUSIK AUS? AUF EINEN STUHL!",$ff
gc1: .byte "ES SIND ZU WENIGE. NAT]RLICH.",$ff
gwl: .byte <gw0,<gw1,<gw2
gwh: .byte >gw0,>gw1,>gw2
gw0: .byte "STEHT NOCH UND FRIERT.",$ff
gw1: .byte "HAT NOCH ALLE HAARE.",$ff
gw2: .byte "SITZT. DAS KANN NICHT JEDER.",$ff
tnobody: .byte "NIEMAND GEWINNT. TYPISCH.",$ff
thud: .byte "NOCH",$ff
thr: .byte "RUNDE",$ff
ttab: .byte "ZWISCHENSTAND DER IDIOTEN",$ff
tmen: .byte "SIXTEEN IDIOTS ",$ff
twar: .byte "FOTOS: NOCH 60 ",$ff
tmen2: .byte "RUNDEN",$ff
tban: .byte "C: C64 ",$ff
tbaus: .byte "C: LEER",$ff
tfrei: .byte "FREI",$ff
tnr: .byte 86,87," 6",$ff
twi1: .byte "OBERIDIOT",$ff
twi2: .byte "DIE JURY IST SICH EINIG:",$ff
tpkt: .byte "PUNKTE",$ff
twi3: .byte "LETZTER PLATZ:",$ff
twi4: .byte "AUCH EIN TITEL.",$ff
kdl: .byte <kd_1,<kd_2,<kd_3,<kd_4
kdh: .byte >kd_1,>kd_2,>kd_3,>kd_4
kd_1: .byte 90,"HDY",$ff
kd_2: .byte "JOY",$ff
kd_3: .byte "C64",$ff
kd_4: .byte "FOTO",$ff
botn: .byte "HORST",0,0,0,"GERDA",0,0,0,"UWE",0,0,0,0,0,"KALLE",0,0,0,"INGE",0,0,0,0,"ROSI",0,0,0,0,"DIETER",0,0,"HELGA",0,0,0
 .byte "BERND",0,0,0,"ERWIN",0,0,0,"TRUDE",0,0,0,"EGON",0,0,0,0,"ELKE",0,0,0,0,"OTTO",0,0,0,0,"PEPPO",0,0,0,"KAUZ",0,0,0,0
