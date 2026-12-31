; ============================================================ Handys: gemalte Wesen annehmen, pruefen, reihum zuechten
; Ereignisse: 10 Wesen (34 Byte: Punkte, Verbindungen, x8, y8, v16), 11 Rennen starten
; zum Handy: 1 Stand (Gen lo,hi, Weite lo,hi, Platz, Anzahl), 2 Ergebnis (Platz, Weite lo,hi, Anzahl), 3 angenommen/abgelehnt
.segment "DATA"
phsp: .res 17                 ; Art vorhanden (16 = eigenes Wesen)
k_pnew16: .res 1
pnb: .res 8
 .byte $ff
rtry: .res 1
phgen: .res 1                 ; Generationen seit dem Wechsel
bstl: .res 17                 ; beste Weiten aller Arten (fuer die Rangliste auf dem Handy)
bsth: .res 17
.segment "CODE"
pnamep: asl                   ; Name von Handy A -> pnb
 asl
 asl
 tax
 ldy #0
: lda k_pname,x
 sta pnb,y
 inx
 iny
 cpy #8
 bne :-
 rts
okcol: tax                    ; auf Schwarz lesbare Farbe
 lda ocol,x
 rts
ocol: .byte 1,1,10,3,4,5,14,7,8,8,10,12,12,13,14,15
spcount: ldx #15              ; Zahl der Handywesen -> A
 lda #0
: ldy phsp,x
 beq :+
 clc
 adc #1
: dex
 bpl :--
 cmp #0
 rts
netin: jsr k_players
 lda #0
 ldx #15
: ora k_pnew,x
 dex
 bpl :-
 sta k_pnew16
 ldx #15                      ; Handy weg: Wesen weg
: lda phsp,x
 beq :+
 lda k_np,x
 bne :+
 sta phsp,x
: dex
 bpl :--
ne1: jsr k_evget
 bcc ne9
 lda k_ev+1
 cmp #11
 bne :+
 lda mode
 bne ne1
 jsr spcount
 beq ne1
 lda spini
 beq ne1
 lda #1
 sta mode
 jmp ne1
: cmp #10
 bne ne1
 jsr newphone
 jmp ne1
ne9: rts
newphone: lda k_ev
 cmp #16
 bcs np9
 lda mode                     ; nur waehrend der Zucht und Auswahl
 cmp #1
 beq np8
 lda k_ev+2
 cmp #34
 bne np8
 jsr vbody
 bcc np8
 lda cursp                    ; eigenes Wesen sichern
 cmp #16
 bne :+
 lda spbody
 beq np1
: jsr spsave
np1: lda k_ev
 sta cursp
 tax
 lda #1
 sta phsp,x
 ldx #63
 lda #0
: sta spbody,x
 dex
 bpl :-
 ldx #33
: lda k_ev+3,x
 sta spbody,x
 dex
 bpl :-
 lda #255
 sta spbody+46
 jsr spinit
 lda #0
 sta phgen
 sta foson
 lda mode
 bne :+
 jsr viewsp
 jmp np2
: lda #0                      ; aus der Auswahl in die Zucht
 sta mode
np2: lda #1
 .byte $2c
np8: lda #0
 sta k_sbuf+2
 ldx k_ev
 ldy #1
 lda #3
 jmp k_send
np9: rts
; Koerper in k_ev+3 pruefen -> C=1 gut
vbody: lda k_ev+3
 cmp #3
 jcc vbx
 cmp #9
 jcs vbx
 lda k_ev+4
 cmp #2
 jcc vbx
 cmp #17
 jcs vbx
 ldx #15                      ; Punkte 0-63
: lda k_ev+5,x
 cmp #64
 bcs vbx
 dex
 bpl :-
 lda #0
 sta t2                       ; Muskeln
 sta di
 ldx #7                       ; Zusammenhang: Gruppe je Punkt
: txa
 sta vgrp,x
 dex
 bpl :-
vb1: ldx di
 lda k_ev+21,x
 bmi vbx
 sta t3
 and #7
 sta t0
 lda t3
 lsr
 lsr
 lsr
 and #7
 sta t1
 cmp t0
 beq vbx
 cmp k_ev+3
 bcs vbx
 lda t0
 cmp k_ev+3
 bcs vbx
 bit t3
 bvc :+
 inc t2
: ldx t0                      ; Laenge 4-62 je Achse
 ldy t1
 lda k_ev+5,x
 sec
 sbc k_ev+5,y
 jsr vabs
 sta qx
 lda k_ev+13,x
 sec
 sbc k_ev+13,y
 jsr vabs
 sta qy
 tay
 ldx qx
 clc                          ; dx*dx+dy*dy <= 3900
 lda sqa,x
 adc sqa,y
 sta dxl
 lda sqb,x
 adc sqb,y
 cmp #16
 bcs vbx
 cmp #0
 bne :+
 lda dxl
 cmp #9
 bcs :+
vbx: clc
 rts
: ldy t0                      ; Gruppen verschmelzen
 lda vgrp,y
 sta dxl
 ldy t1
 lda vgrp,y
 sta dxh
 ldx #7
: lda vgrp,x
 cmp dxh
 bne :+
 lda dxl
 sta vgrp,x
: dex
 bpl :--
 inc di
 lda di
 cmp k_ev+4
 jne vb1
 lda t2
 beq vbx
 cmp #9
 bcs vbx
 ldx k_ev+3                   ; alle Punkte in einer Gruppe?
 dex
: lda vgrp,x
 cmp vgrp
 bne vbx
 dex
 bne :-
 sec
 rts
.segment "DATA"
vgrp: .res 8
.segment "CODE"
vabs: bcs :+
 eor #255
 adc #1
: rts
; nach jeder Generation: Stand melden, nach zwei Generationen zum naechsten Wesen
nextsp: ldx cursp
 lda spbest
 sta bstl,x
 lda spbest+1
 sta bsth,x
 cpx #16
 bcs :+
 jsr psend
: jsr spcount
 bne :+
 lda cursp                    ; nur das eigene; falls das Handy ging: zurueck
 cmp #16
 beq :++
 lda phsp+16
 beq :++
 lda #16
 bne ns2
: inc phgen
 lda phgen
 cmp #2
 bcs ns1
: rts
ns1: lda #0
 sta phgen
 ldx cursp
: inx
 cpx #17
 bcc :+
 ldx #0
: lda phsp,x
 beq :--
 txa
 cmp cursp
 beq :---
ns2: pha
 jsr spsave
 pla
 sta cursp
 jsr spload
 lda #0
 sta evs
 sta foson
 jmp viewsp
viewsp: lda spbody            ; Anzeige auf die neue Art
 bne :+
 rts
: jsr findhead
 jsr newchamp
 jsr newchall
 lda #2
 sta gdirty
 rts
psend: lda spgen
 sta k_sbuf+2
 lda spgen+1
 sta k_sbuf+3
 lda spbest
 sta k_sbuf+4
 lda spbest+1
 sta k_sbuf+5
 ldx #0                       ; Platz und Anzahl
 stx t0
 stx t1
ps1: lda phsp,x
 beq ps2
 inc t1
 ldy cursp
 lda bstl,y
 cmp bstl,x
 lda bsth,y
 sbc bsth,x
 bcs ps2
 inc t0
ps2: inx
 cpx #17
 bne ps1
 ldx t0
 inx
 stx k_sbuf+6
 lda t1
 sta k_sbuf+7
 ldx cursp
 ldy #6
 lda #1
 jmp k_send
; Rennergebnis an alle Teilnehmer
rsend: lda #0
 sta di
rn1: ldx di
 lda rsl,x
 bmi rn2
 sta t0
 lda rpl,x
 clc
 adc #1
 sta k_sbuf+2
 lda rdl,x
 sta k_sbuf+3
 lda rdh,x
 sta k_sbuf+4
 lda rn
 sta k_sbuf+5
 lda #12
 sta rtry
rnt: ldx t0
 ldy #4
 lda #2
 jsr k_send
 bcc rn2
 lda k_net
 cmp #2
 bne rn2
 jsr k_pump
 dec rtry
 bne rnt
rn2: inc di
 lda di
 cmp rn
 bne rn1
 rts
