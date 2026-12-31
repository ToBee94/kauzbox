; ============================================================ Rechnen: Quadrattabellen, Drehen, Kehrwert, Projektion
; Einheit 2,5 cm. Bild: Spalte = 80 + x*100/z, Zeile = Horizont - (Hoehe-64)*200/z. iz = 3276800/z = Zeilen*256 von Horizont bis Boden
T_IZL=VT+$600
T_IZH=VT+$700
T_SN=VT+$800
SQ1L=VT+$900
SQ1H=VT+$B00
SQ2L=VT+$D00
SQ2H=VT+$F00
T_RL=VT+$1100
T_RH=VT+$1200                ; bis VT+$1300
NEAR=56
.segment "ZEROPAGE"
spd: .res 1                  ; 1/16 Einheit je Bild
dt: .res 1                   ; vergangene Bilder
frl: .res 1
steer: .res 1                ; -31..31
road: .res 1                 ; 1 = auf der Strasse
thr: .res 1                  ; Zeitungswurf: Rest, 0 = keiner
hit: .res 1                  ; Hauswand
mS: .res 8                   ; Zeiger fuer sin, cos, zwei freie Faktoren
mC: .res 8
mA: .res 8
mB: .res 8
sgs: .res 1                  ; Vorzeichen sin/cos ($80 negativ)
sgc: .res 1
snv: .res 1                  ; Betraege
csv: .res 1
mlo: .res 1
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
dxl: .res 1                  ; Eingang der Drehung
dxh: .res 1
dyl: .res 1
dyh: .res 1
rxl: .res 1                  ; Ergebnis rechts / vorn
rxh: .res 1
rzl: .res 1
rzh: .res 1
sxs: .res 1
p1: .res 2
p2: .res 2
p3: .res 2
p4: .res 2
ang: .res 2
izl: .res 1
izh: .res 1
.segment "CODE"
; Faktor A in Zeigersatz p; danach MUL p mit Y = zweiter Faktor -> A hoch, mlo tief
.macro SETM p
 sta p
 sta p+2
 eor #$ff
 sta p+4
 sta p+6
.endmacro
.macro MUL p
 sec
 lda (p),y
 sbc (p+4),y
 sta mlo
 lda (p+2),y
 sbc (p+6),y
.endmacro
; Winkel A hoch X tief -> Betrag A, Vorzeichen Y ($80/0): sin
sin8: stx t0
 asl t0
 rol
 tax
 lda #0
 ror
 tay
 lda T_SN,x
 rts
setang: lda ang+1            ; ang -> sin/cos
 ldx ang
 jsr sin8
 sta snv
 sty sgs
 SETM mS
 lda ang+1
 clc
 adc #$40
 ldx ang
 jsr sin8
 sta csv
 sty sgc
 SETM mC
 rts
; 16x8 >> 8: v (2 zp) * p -> r (2)
.macro M168 p,v,r
 ldy v
 MUL p
 sta t0
 ldy v+1
 MUL p
 sta r+1
 clc
 lda mlo
 adc t0
 sta r
 bcc :+
 inc r+1
:
.endmacro
.macro ABS16 v,s             ; v = |v|, s Bit 7 = war negativ
 lda v+1
 sta s
 bpl :+
 sec
 lda #0
 sbc v
 sta v
 lda #0
 sbc v+1
 sta v+1
:
.endmacro
; dx,dy -> rx = dx*cos-dy*sin, rz = dx*sin+dy*cos
rot16: ABS16 dxl,sxs
 ABS16 dyl,t5
 M168 mC,dxl,p1
 M168 mS,dyl,p2
 M168 mS,dxl,p3
 M168 mC,dyl,p4
rotadd: lda sxs               ; +- p1 -+ p2
 eor sgc
 bmi :+
 lda p1
 sta rxl
 lda p1+1
 sta rxh
 jmp :++
: sec
 lda #0
 sbc p1
 sta rxl
 lda #0
 sbc p1+1
 sta rxh
: lda t5
 eor sgs
 bmi :+
 sec
 lda rxl
 sbc p2
 sta rxl
 lda rxh
 sbc p2+1
 sta rxh
 jmp :++
: clc
 lda rxl
 adc p2
 sta rxl
 lda rxh
 adc p2+1
 sta rxh
: lda sxs
 eor sgs
 bmi :+
 lda p3
 sta rzl
 lda p3+1
 sta rzh
 jmp :++
: sec
 lda #0
 sbc p3
 sta rzl
 lda #0
 sbc p3+1
 sta rzh
: lda t5
 eor sgc
 bmi :+
 clc
 lda rzl
 adc p4
 sta rzl
 lda rzh
 adc p4+1
 sta rzh
 rts
: sec
 lda rzl
 sbc p4
 sta rzl
 lda rzh
 sbc p4+1
 sta rzh
 rts
; kleine Ecke dxl,dyl (8 Bit mit Vorzeichen, Einheit 16) -> rx,rz
.macro M8S p,v,r             ; v*p >> 4
 ldy v
 MUL p
 lsr
 ror mlo
 lsr
 ror mlo
 lsr
 ror mlo
 lsr
 ror mlo
 sta r+1
 lda mlo
 sta r
.endmacro
rot8: lda dxl
 sta sxs
 bpl :+
 eor #$ff
 clc
 adc #1
 sta dxl
: lda dyl
 sta t5
 bpl :+
 eor #$ff
 clc
 adc #1
 sta dyl
: M8S mC,dxl,p1
 M8S mS,dyl,p2
 M8S mS,dxl,p3
 M8S mC,dyl,p4
 jmp rotadd
; Kehrwert: A hoch, X tief (z > 0) -> Tabellenwert t2:t1, Verschiebung t3 = n
recip: stx t1
 ldy #0
 cmp #0
 bne :+
 lda t1
 stx t1
 ldy #0
 sty t1
 ldy #8
: cmp #$80
 bcs :++
: iny
 asl t1
 rol
 bpl :-
: sty t3
 asl t1                      ; Index = Bits 14-7
 rol
 tay
 lda T_IZL,y
 sta t1
 lda T_IZH,y
 sta t2
 rts
; z (A hoch, X tief) >= NEAR -> izh:izl
calciz: jsr recip
 lda t3
 sec
 sbc #8
 beq ci9
 bcs ci2
 tay
 lda t2
: lsr
 ror t1
 iny
 bne :-
 sta izh
 lda t1
 sta izl
 rts
ci2: tay
 lda t2
: asl t1
 rol
 dey
 bne :-
 sta izh
 lda t1
 sta izl
 rts
ci9: lda t2
 sta izh
 lda t1
 sta izl
 rts
; (X-Wert rx * iz) >> 15 + 80 -> sxl:sxh (16 Bit mit Vorzeichen)
.segment "ZEROPAGE"
sxl: .res 1
sxh: .res 1
.segment "CODE"
calcsx: lda rxh
 sta t4
 bpl :+
 sec
 lda #0
 sbc rxl
 sta t0
 lda #0
 sbc rxh
 jmp :++
: ldy rxl
 sty t0
: asl t0
 rol                         ; |x|*2
 SETM mA                     ; hoch
 lda t0
 SETM mB                     ; tief
 ldy izl
 MUL mA
 sta t1
 lda mlo
 sta t2
 ldy izh
 MUL mB
 tax
 clc
 lda mlo
 adc t2                      ; nur fuer den Uebertrag
 txa
 adc t1
 sta t1
 lda #0
 rol
 sta t2
 MUL mA                      ; Y = izh
 tax
 clc
 lda mlo
 adc t1
 sta sxl
 txa
 adc t2
 sta sxh
 lda t4
 bpl :+
 sec
 lda #80
 sbc sxl
 sta sxl
 lda #0
 sbc sxh
 sta sxh
 rts
: clc
 lda sxl
 adc #80
 sta sxl
 bcc :+
 inc sxh
: rts
