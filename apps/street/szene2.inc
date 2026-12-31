; ============================================================ Karte durchgehen
.segment "ZEROPAGE"
scx: .res 1
scy: .res 1
zi: .res 1
f_r: .res 1                  ; Figur: halbe Breite, Art
f_k: .res 1
f_h: .res 1
f_s: .res 1
.segment "CODE"
szene: lda #0
 sta qn
 sta pgn
 sta rs_n
 sta pgh
 lda #255
 sta sg_z+1
 lda #>PGH
 sta pgh+1
 ldx #159
 lda #$ff
: sta bkt,x
 dex
 cpx #$ff
 bne :-
 jsr setang
 jsr mond
 lda #0
 sta zi
sz1: ldx zi                  ; Felder von nah nach fern (Reihenfolge liegt hinter der Attributtabelle)
 lda ATT+128,x
 and #15
 sec
 sbc #4
 sta scx
 lda ATT+128,x
 lsr
 lsr
 lsr
 lsr
 sec
 sbc #4
 sta scy
 jsr feld
 inc zi
 lda zi
 and #15
 bne :+
 jsr k_pump
: lda zi
 cmp #81
 bne sz1
 jsr figuren
 jsr gschild
 jsr strassen
 jmp wostrasse
; Mitte des Feldes A (0-31) minus Spieler
.macro FMITTE p,d
 asl
 asl
 sec
 sbc #62
 sta t0
 sec
 lda #0
 sbc p+1
 sta d
 lda t0
 sbc p+2
 sta d+1
.endmacro
.macro FNUM p,s,z
 lda p+2
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc s
 clc
 adc #16
 cmp #32
 bcs fex
 sta z
.endmacro
; Feld scx,scy relativ zum Spieler
fex: rts
feld: FNUM px,scx,ci
 FNUM py,scy,cj
 lsr                         ; Nummer = y*32+x
 lsr
 lsr
 sta p4+1
 lda cj
 asl
 asl
 asl
 asl
 asl
 ora ci
 tay
 lda p4+1
 clc
 adc #>CDN
 sta p1+1
 lda #0
 sta p1
 lda (p1),y
 beq fex
 sta nh                      ; Laenge/8
 lda p1+1
 sbc #>(CDN-CDL)-1           ; C=0
 sta p1+1
 lda (p1),y
 sta cxl
 lda p1+1
 clc
 adc #>(CDH-CDL)
 sta p1+1
 lda (p1),y
 sta cxl+1
 lda ci
 FMITTE px,dxl
 lda cj
 FMITTE py,dyl
 jsr rot16
 lda scx                     ; Nachbarfelder immer
 clc
 adc #1
 cmp #3
 bcs :+
 lda scy
 clc
 adc #1
 cmp #3
 bcc fe2
: lda #6
 jsr sicht
 jcs fex
fe2: LDW $df02,CBUF
 lda cxl
 sta $df04
 lda cxl+1
 sta $df05
 lda mbank
 sta $df06
 lda #0
 sta t0
 lda nh
 asl
 asl
 rol t0
 asl
 rol t0
 sta $df07
 lda t0
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 lda #$b1
 sta $df01
 LDW hp,CBUF+8
 lda CBUF+4
 sta nh
 lda CBUF+5
 sta nr
 lda CBUF+6
 sta nq
fe3: lda nh
 beq fe4
 dec nh
 jsr haus
 lda #24
 jsr hpadd
 jmp fe3
fe4: lda nr
 beq fe5
 dec nr
 jsr strasse
 lda #16
 jsr hpadd
 jmp fe4
fe5: lda nq
 beq :+
 dec nq
 jsr punkt
 lda #8
 jsr hpadd
 jmp fe5
: rts
hpadd: clc
 adc hp
 sta hp
 bcc :+
 inc hp+1
: rts
; rx,rz im Blick? A = Spielraum (6,4 m). C=1: nein
sicht: sta t0
 lda rzh
 bmi si8
 cmp #18
 bcs si9
 lsr
 lsr
 lsr
 sta t1
 lda rzh
 sec
 sbc t1
 clc
 adc t0
 sta t1
 lda rxh
 bpl :+
 eor #$ff
: cmp t1
 rts
si8: clc
 adc t0
 bcc si9
 clc
 rts
si9: sec
 rts
; Lage aus dem Satz (hp) minus Spieler -> gedreht rx,rz
relpos: ldy #0
relpy: sec
 lda (hp),y
 sbc px+1
 sta dxl
 iny
 lda (hp),y
 sbc px+2
 sta dxh
 iny
 sec
 lda (hp),y
 sbc py+1
 sta dyl
 iny
 lda (hp),y
 sbc py+2
 sta dyh
 jmp rot16
; ---------------- Haus
hausx: rts
haus: jsr relpos
 lda #5
 jsr sicht
 bcs hausx
 MOV16 rxl,crx
 MOV16 rzl,crz
 ldy #4
 lda (hp),y
 sta nv
 lda #0
 sta vi
ha1: lda vi
 asl
 adc #12
 tay
 lda (hp),y
 sta dxl
 iny
 lda (hp),y
 sta dyl
 jsr rot8
 ldx vi
 clc
 lda rxl
 adc crx
 sta v_xl,x
 lda rxh
 adc crx+1
 sta v_xh,x
 clc
 lda rzl
 adc crz
 sta v_zl,x
 lda rzh
 adc crz+1
 sta v_zh,x
 jsr projt
 ldx vi
 inx
 stx vi
 cpx nv
 bne ha1
 ldy #5
 lda (hp),y
 sta hh
 iny
 lda (hp),y
 sta rr
 iny
 lda (hp),y
 sta flags
 iny                         ; Farbe: Material*8+Helligkeit
 lda (hp),y
 asl
 asl
 asl
 ora #4
 sta hc
 iny
 lda (hp),y
 sta qs
 and #1
 tax
 lda dachc,x
 sta rc
 lda crz+1                   ; fern dunkler
 cmp #8
 bcc :+
 dec hc
 dec rc
: lda hh                     ; Stockwerke = h/14
 sec
 sbc #5
 ldx #0
: inx
 sbc #14
 bcs :-
 stx qf
 lda flags
 lsr
 jcs giebel
 lda #0
 sta cj
ha2: ldx cj                  ; Flachdach: nur Waende
 txa
 tay
 iny
 cpy nv
 bne :+
 ldy #0
: jsr mauer
 inc cj
 lda cj
 cmp nv
 bne ha2
 rts
; Mauer X->Y mit Fenstern, Seite X bestimmt die Helligkeit
mauer: lda hh
 sta ha
 sta hb
 txa
 and #1
 beq :+
 lda #2
: sta t0
 lda hc
 sec
 sbc t0
 sta qc
 stx t0
 txa
 asl
 asl
 asl
 asl
 eor qs
 sta qs
 jsr nfen
 stx t0
 jsr mwand
 rts
mwand: lda cj
 pha
 jsr wand
 pla
 sta cj
 rts
; Fensterzahl aus der Wandlaenge (Ecken X,Y): qk = 1..8
nfen: stx t0
 sty t1
 tya
 asl
 adc #12
 tay
 lda (hp),y
 sta t2
 iny
 lda (hp),y
 sta t3
 lda t0
 asl
 adc #12
 tay
 sec
 lda (hp),y
 sbc t2
 bcs :+
 eor #$ff
 adc #1
: sta t2
 iny
 sec
 lda (hp),y
 sbc t3
 bcs :+
 eor #$ff
 adc #1
: cmp t2                     ; max + min/2
 bcs :+
 lsr
 adc t2
 bcc :++
: lsr t2
 clc
 adc t2
: lsr
 lsr
 lsr
 bne :+
 lda #1
: cmp #9
 bcc :+
 lda #8
: sta qk
 ldx t0
 ldy t1
 rts
giebel: ldx #1               ; Mitte der Giebelseiten: 4 = (1+2)/2, 5 = (3+0)/2
 ldy #2
 lda #4
 jsr mitte
 ldx #3
 ldy #0
 lda #5
 jsr mitte
 ldx #0
 ldy #1
 jsr mauer
 ldx #2
 ldy #3
 jsr mauer
 lda hh
 clc
 adc rr
 sta rr                      ; Firsthoehe
 lda hc
 sec
 sbc #2
 sta qc
 lda #1
 sta qk
 ldx #1                      ; Giebel vorn: 1-4-2, 3-5-0
 ldy #4
 jsr gauf
 ldx #3
 ldy #5
 jsr gauf
 ldx #4
 ldy #2
 jsr gab
 ldx #5
 ldy #0
 jsr gab
 lda rc                      ; Dach: hinterer Giebel und First
 sta qc
 lda #0
 sta qk
 ldx #2
 ldy #4
 jsr gauf
 ldx #0
 ldy #5
 jsr gauf
 ldx #4
 ldy #1
 jsr gab
 ldx #5
 ldy #3
 jsr gab
 lda rr
 sta ha
 sta hb
 ldx #5
 ldy #4
 jsr mwand
 ldx #4
 ldy #5
 jmp mwand
gauf: lda hh
 sta ha
 lda rr
 sta hb
 jmp mwand
gab: lda rr
 sta ha
 lda hh
 sta hb
 jmp mwand
; Ecke A = Mitte von X und Y
mitte: sta vi
 clc
 lda v_xl,x
 adc v_xl,y
 sta t0
 lda v_xh,x
 adc v_xh,y
 sta t1
 clc
 lda v_zl,x
 adc v_zl,y
 sta t2
 lda v_zh,x
 adc v_zh,y
 ldx vi
 cmp #$80
 ror
 sta v_zh,x
 lda t2
 ror
 sta v_zl,x
 lda t1
 cmp #$80
 ror
 sta v_xh,x
 lda t0
 ror
 sta v_xl,x
 jmp projt
dachc: .byte C_DACH,C_DACH2
; ---------------- Strassenstueck merken: Anfang, Ende, Richtung (gedreht)
strasse: ldx rs_n
 cpx #24
 bcs :+
 jsr relpos
 MOV16 rxl,crx
 MOV16 rzl,crz
 ldy #4
 jsr relpy
 lda rzh                     ; beide hinten?
 and crz+1
 bpl st1
: rts
st1: lda rs_n
 asl
 asl
 asl
 asl
 tax
 bcc :+
 lda #>(rs_d+256)
 .byte $2c
: lda #>rs_d
 sta p1+1
 stx p1
 lda #<rs_d
 clc
 adc p1
 sta p1
 bcc :+
 inc p1+1
: ldy #0
 lda crx
 sta (p1),y
 iny
 lda crx+1
 sta (p1),y
 iny
 lda crz
 sta (p1),y
 iny
 lda crz+1
 sta (p1),y
 iny
 lda rxl
 sta (p1),y
 iny
 lda rxh
 sta (p1),y
 iny
 lda rzl
 sta (p1),y
 iny
 lda rzh
 sta (p1),y
 MOV16 p1,cxl
 ldy #8
 lda (hp),y
 sta dxl
 iny
 lda (hp),y
 sta dyl
 jsr rot8
 ldy #8
 lda rxl
 sta (cxl),y
 iny
 lda rxh
 sta (cxl),y
 iny
 lda rzl
 sta (cxl),y
 iny
 lda rzh
 sta (cxl),y
 ldy #10
 lda (hp),y
 pha
 iny
 lda (hp),y
 ldy #13
 sta (cxl),y
 dey
 pla
 sta (cxl),y
 ldy #12
 lda (hp),y
 ldy #14
 sta (cxl),y
 inc rs_n
 rts
; stehen wir (fast) im Haus? Alle Kanten gegen den Uhrzeigersinn, Einheit 0,8 m, 1,6 m Abstand
wandtest: lda crx+1
 clc
 adc #4
 cmp #8
 bcs wt9
 lda crz+1
 clc
 adc #4
 cmp #8
 bcs wt9
 ldx nv
 dex
wt1: jsr w32
 sta crx                     ; b (Vorgaenger der Reihe nach rueckwaerts: a = naechste)
 sty crz
 stx t4
 inx
 cpx nv
 bcc :+
 ldx #0
: jsr w32                    ; Kante t4 -> X
 sec
 sbc crx
 sta p1                      ; ex
 tya
 sec
 sbc crz
 sta p1+1                    ; ez
 ldy crx
 jsr smul                    ; ez*ax
 sta p2+1
 lda mlo
 sta p2
 lda p1
 ldy crz
 jsr smul                    ; ex*az
 sta t0
 sec
 lda p2
 sbc mlo
 sta p2
 lda p2+1
 sbc t0
 sta p2+1
 lda p1
 bpl :+
 eor #$ff
: sta t0
 lda p1+1
 bpl :+
 eor #$ff
: clc
 adc t0
 asl
 adc p2
 lda p2+1
 adc #0
 bmi wt9                     ; ausserhalb
 ldx t4
 dex
 bpl wt1
 inc hit
wt9: rts
w32: lda v_zh,x              ; Ecke X /32 -> A (x), Y (z)
 sta t1
 lda v_zl,x
 asl
 rol t1
 asl
 rol t1
 asl
 rol t1
 ldy t1
 lda v_xh,x
 sta t1
 lda v_xl,x
 asl
 rol t1
 asl
 rol t1
 asl
 rol t1
 lda t1
 rts
; A*Y mit Vorzeichen -> A:mlo
smul: sty t1
 pha
 eor t1
 sta t2
 pla
 bpl :+
 eor #$ff
 clc
 adc #1
: SETM mA
 lda t1
 bpl :+
 eor #$ff
 clc
 adc #1
: tay
 MUL mA
 bit t2
 bpl :+
 tay
 sec
 lda #0
 sbc mlo
 sta mlo
 sty t1
 lda #0
 sbc t1
: rts
; auf welcher Strasse sind wir? Abstand quer zur Richtung, Einheit 0,4 m
wostrasse: lda #0
 sta road
 sta rr
 lda #255
 sta strb
ws1: jsr rsptr
 jcs ws9
 ldy #9                      ; Richtung /16
 jsr h16
 sta p3
 ldy #11
 jsr h16
 sta p3+1
 ldy #1
 jsr h16
 jcs ws8
 sta p4
 ldy #3
 jsr h16
 jcs ws8
 sta p4+1
 ldy p3+1                    ; laengs: P0*d <= 0
 jsr smul
 sta t4
 lda p4
 ldy p3
 jsr smul
 clc
 adc t4
 cmp #2
 bmi :+
 bpl ws8
: ldy #5                     ; P1*d >= 0
 jsr h16
 bcs :+
 ldy p3
 jsr smul
 sta t4
 ldy #7
 jsr h16
 bcs :+
 ldy p3+1
 jsr smul
 clc
 adc t4
 cmp #<-2
 bmi ws8
: lda p4+1                   ; quer: z0*dx-x0*dz
 ldy p3
 jsr smul
 sta p2+1
 lda mlo
 sta p2
 lda p4
 ldy p3+1
 jsr smul
 sta t4
 sec
 lda p2
 sbc mlo
 sta p2
 lda p2+1
 sbc t4
 bpl :+
 eor #$ff
: asl p2
 rol                         ; /128
 bcs ws8
 cmp strb
 bcs ws8
 sta t4
 ldy #12
 lda (hp),y
 lsr
 lsr
 clc
 adc #2
 cmp t4
 bcc ws8
 lda t4
 sta strb
 lda #1
 sta road
 ldy #14
 lda (hp),y
 sta strn
ws8: inc rr
 jmp ws1
ws9: rts
h16: lda (hp),y              ; 16-Bit-Wert (hohes Byte bei Y) /16 -> A; C=1: passt nicht
 sta t1
 dey
 lda (hp),y
 ldx #4
: asl
 rol t1
 dex
 bne :-
 iny
 lda (hp),y
 cmp #$f8
 bcs :+
 cmp #$08
 lda t1
 rts
: lda t1
 clc
 rts
; alle Strassen: erst Gehwege, dann Fahrbahnen, dann Striche und Lichtkegel
strassen: lda #0
 sta rr
ss1: jsr rsptr
 bcs ss2
 ldy #13
 lda (hp),y
 beq :+
 lda #C_GEHWEG
 sta qc
 ldy #12
 lda (hp),y
 clc
 adc #18
 lsr
 jsr band
: inc rr
 bne ss1
ss2: lda #0
 sta rr
ss3: jsr rsptr
 bcs ss4
 lda #C_STRASSE
 sta qc
 ldy #12
 lda (hp),y
 lsr
 jsr band
 inc rr
 bne ss3
ss4: lda #0
 sta rr
ss5: jsr rsptr
 bcs ss6
 ldy #12
 lda (hp),y
 cmp #26
 bcc :+
 jsr striche
: inc rr
 bne ss5
ss6: rts
rsptr: lda rr
 cmp rs_n
 bcs :+
 sta hp
 lda #0
 sta hp+1
 ldx #4
rp1: asl hp
 rol hp+1
 dex
 bne rp1
 clc
 lda hp
 adc #<rs_d
 sta hp
 lda hp+1
 adc #>rs_d
 sta hp+1
 clc
: rts
; Betrag und Vorzeichen, Richtung (hp+8) * A / 256 -> crx, crz
skal: SETM mA
 ldy #8
 jsr sk1
 lda p1
 sta crx
 lda p1+1
 sta crx+1
 ldy #10
 jsr sk1
 lda p1
 sta crz
 lda p1+1
 sta crz+1
 rts
sk1: lda (hp),y
 sta p2
 iny
 lda (hp),y
 sta p2+1
sk2: ABS16 p2,sxs
 M168 mA,p2,p1
 lda sxs
 bpl :+
 sec
 lda #0
 sbc p1
 sta p1
 lda #0
 sbc p1+1
 sta p1+1
: rts
; Band der halben Breite A (8 cm): Ecken P0-n, P1-n, P1+n, P0+n; n = (-dz,dx). Enden um die halbe Breite verlaengert
band: jsr skal
 ldy #0                      ; Verlaengerung: Q0 = P0-d*3/4 usw. (d hat die Laenge der halben Breite)
 sec
 lda (hp),y
 sbc crx
 sta q0
 iny
 lda (hp),y
 sbc crx+1
 sta q0+1
 iny
 sec
 lda (hp),y
 sbc crz
 sta q0+2
 iny
 lda (hp),y
 sbc crz+1
 sta q0+3
 iny
 clc
 lda (hp),y
 adc crx
 sta q0+4
 iny
 lda (hp),y
 adc crx+1
 sta q0+5
 iny
 clc
 lda (hp),y
 adc crz
 sta q0+6
 iny
 lda (hp),y
 adc crz+1
 sta q0+7
viereck: ldx #0              ; q0 = zwei Punkte, crx/crz = Richtung*Breite
 ldy #0
 jsr vkm
 ldy #4
 ldx #1
 jsr vkm
 ldy #4
 ldx #2
 jsr vkp
 ldy #0
 ldx #3
 jsr vkp
 jmp poly
vkm: clc                     ; -n = (dz,-dx)
 lda q0,y
 adc crz
 sta g_xl,x
 lda q0+1,y
 adc crz+1
 sta g_xh,x
 sec
 lda q0+2,y
 sbc crx
 sta g_zl,x
 lda q0+3,y
 sbc crx+1
 sta g_zh,x
 rts
vkp: sec
 lda q0,y
 sbc crz
 sta g_xl,x
 lda q0+1,y
 sbc crz+1
 sta g_xh,x
 clc
 lda q0+2,y
 adc crx
 sta g_zl,x
 lda q0+3,y
 adc crx+1
 sta g_zh,x
 rts
.segment "BSS"
q0: .res 8
.segment "CODE"
; Mittelstriche: alle 4 m ein 1,6 m langer Strich
striche: lda #20             ; Schritt: 160 Einheiten entlang der Richtung (Laenge 2032)
 jsr skal
 MOV16 crx,stx1
 MOV16 crz,stz1
 lda #8                      ; Strichlaenge
 jsr skal
 MOV16 crx,stx2
 MOV16 crz,stz2
 lda #1                      ; halbe Breite 10 cm
 jsr skal
 ldy #3
: lda (hp),y
 sta q0,y
 dey
 bpl :-
 lda #0
 sta hc
sr1: lda pgn
 cmp #40
 jcs sr9
 lda q0+3                    ; vor uns und naeher als 40 m?
 bmi sr2
 cmp #7
 bcs sr2
 clc
 lda q0
 adc stx2
 sta q0+4
 lda q0+1
 adc stx2+1
 sta q0+5
 clc
 lda q0+2
 adc stz2
 sta q0+6
 lda q0+3
 adc stz2+1
 sta q0+7
 lda #C_STRICH
 sta qc
 jsr viereck
sr2: clc
 lda q0
 adc stx1
 sta q0
 lda q0+1
 adc stx1+1
 sta q0+1
 clc
 lda q0+2
 adc stz1
 sta q0+2
 lda q0+3
 adc stz1+1
 sta q0+3
 inc hc
 lda hc
 cmp #9                      ; Stuecke sind bis 36 m lang
 bcs sr9
 sec                         ; Ende erreicht? (P1-Q)*d < 0
 ldy #4
 lda (hp),y
 sbc q0
 iny
 lda (hp),y
 sbc q0+1
 eor stx1+1
 sta t0
 ldy #6
 sec
 lda (hp),y
 sbc q0+2
 iny
 lda (hp),y
 sbc q0+3
 eor stz1+1
 and t0
 jpl sr1
sr9: rts
.segment "BSS"
stx1: .res 2
stz1: .res 2
stx2: .res 2
stz2: .res 2
.segment "CODE"
; ============================================================ Punkte: Baum, Laterne, Schild, Tanne
punkt: jsr relpos
 ldy #4
 lda (hp),y
 tax
 lda pkr,x
 sta f_r
 lda pkk,x
 sta f_k
 lda pkh,x
 sta f_h
 lda #0
 sta f_s
 cpx #1
 bne pu2
 ldy #6                      ; Laterne an?
 lda clock+1
 cmp (hp),y
 bcc pu2
 inc f_s
 lda rzh
 bmi pu9
 cmp #7
 bcs pu2
 jsr kegel
pu2: cpx #2
 jne figneu
 lda rzh                     ; Schild in Lesenaehe? Das naechste wird gross
 bmi pu9
 cmp #3
 jcs figneu
 lda #0
 jsr sicht
 jcs figneu
 lda rzl
 cmp sg_z
 lda rzh
 sbc sg_z+1
 jcs figneu
 lda rzl
 sta sg_z
 lda rzh
 sta sg_z+1
 lda rxl
 sta sg_rx
 lda rxh
 sta sg_rx+1
 ldy #5
 lda (hp),y
 sta sg_m
pu9: rts
; nach allen Feldern: das grosse Schild
gschild: lda #255
 sta sg_x
 lda sg_z+1
 cmp #3
 bcs pu9
 sta rzh
 lda sg_z
 sta rzl
 lda sg_rx
 sta rxl
 lda sg_rx+1
 sta rxh
 lda #$86
 sta f_k
 lda #13
 sta f_h
 lda #1
 sta f_r
 jsr figneu
 bcs pu9
 lda sxh
 bne gs9
 lda sxl
 cmp #18
 bcc gs9
 cmp #142
 bcs gs9
 sta sg_x
 lda q_tl,x
 sta sg_y
 cmp #12
 bcs gs9
 lda #255
 sta sg_x
gs9: rts
;         Baum Laterne Schild Tanne Kind Hund Pfeil
pkr: .byte 88, 36,     18,    62,   40,  26,  30
pkk: .byte $80,$82,    $83,   $81,  $85, $85, $85
pkh: .byte 21, 24,     13,    5,    8,   4,   20
; neue Figur an rx,rz: f_r halbe Breite, f_k Art, f_h Hoehe (0,2 m), f_s Zusatz. C=1: nicht im Bild, sonst X = Nummer
fno: sec
 rts
figneu: lda qn
 cmp #QMAX+16
 bcs fno
 lda rzh
 bmi fno
 bne :+
 lda rzl
 cmp #90
 bcc fno
: lda #2
 jsr sicht
 bcs fno
 ldx rzl
 lda rzh
 jsr calciz
 jsr calcsx
 MOV16 izl,I0
 lda f_r                     ; halbe Breite in Punkten = R*iz/32768
 SETM mA
 M168 mA,I0,p1
 asl p1
 lda p1+1
 rol
 ldx f_k
 cpx #$86
 bne *+4
 lda #18
 cmp #79
 bcc :+
 lda #79
: cmp #1
 bcs :+
 lda #1
: sta t4
 asl
 tax
 lda T_RL,x
 sta FK
 lda T_RH,x
 sta FK+1
 lda #0
 sta U0
 sta U0+1
 sec                         ; links
 lda sxl
 sbc t4
 sta W0
 lda sxh
 sbc #0
 sta W0+1
 clc
 lda sxl
 adc t4
 sta W1
 lda sxh
 adc #0
 sta W1+1
 jmi fno
 ora W1
 jeq fno
 lda W0+1
 bmi :+
 jne fno
 lda W0
 cmp #160
 jcs fno
 bcc fg2
: SETF                       ; links angeschnitten: u0 = -W0 * Schritt
 lda #0
 sec
 sbc W0
 tay
 MUL mA
 sta U0
 lda mlo
 pha
 MUL mB
 clc
 adc #0
 sta U0+1
 lda mlo
 adc U0
 sta U0
 bcc :+
 inc U0+1
: ldx U0
 ldy U0+1
 pla
 sta U0
 stx U0+1
 lda #0
 sta W0
fg2: lda W1+1
 bne :+
 lda W1
 cmp #161
 bcc :++
: lda #160
 sta W1
: ldx qn
 inc qn
 stx rq
 lda f_h
 pha
 ldx #I0
 pla
 jsr oben
 ldx rq
 lda E+2
 bpl :+
 lda #0
 sta E+1
: lda E+1
 sta q_tl,x
 lda I0
 sta q_il,x
 lda I0+1
 sta q_ih,x
 clc
 adc #HZ+1
 cmp #160
 bcc :+
 lda #160
: sta q_zl,x
 lda #0
 sta q_sil,x
 sta q_sih,x
 lda FK
 sta q_sul,x
 lda FK+1
 sta q_suh,x
 lda U0
 sta q_ul,x
 lda U0+1
 sta q_uh,x
 lda f_k
 sta q_k,x
 lda f_s
 sta q_sd,x
 ldy W1
 dey
 tya
 sta q_x1,x
 ldy W0
 lda bkt,y
 sta q_nx,x
 txa
 sta bkt,y
 lda f_k                     ; Groesse
 and #7
 tay
 lda fgg,y
 beq fg3
 ldx #I0
 jsr hoch
 ldx rq
 lda D+2
 beq :+
 lda #255
 bne :++
: lda D+1
 bne :+
 lda #1
: sta q_tf,x
 clc
 rts
fg3: ldy I0+1                ; Bild: 32 Zeilen auf iz Zeilen (Hund: halb)
 lda f_s
 cmp #2
 bne :+
 tya
 lsr
 tay
: lda T_RL,y
 sta t0
 lda T_RH,y
 lsr
 ror t0
 lsr
 ror t0
 lsr
 ror t0
 sta q_szh,x
 lda t0
 sta q_szl,x
 clc
 rts
fgg: .byte 11,30,2,2,0,0,2,2
; Lichtkegel unter der Laterne: Ellipse als Vieleck-Spalten
kegel: lda rzh
 bne :+
 rts
: lda pgn
 cmp #PGN
 bcs kg9
 stx kgx
 MOV16 rxl,crx
 MOV16 rzl,crz
 ldx #3                      ; Raute mit 3 m (wirkt gerastert wie ein Kreis)
: clc
 lda crx
 adc kgxl,x
 sta g_xl,x
 lda crx+1
 adc kgxh,x
 sta g_xh,x
 clc
 lda crz
 adc kgzl,x
 sta g_zl,x
 lda crz+1
 adc kgzh,x
 sta g_zh,x
 dex
 bpl :-
 lda #C_LICHT
 sta qc
 jsr poly
 MOV16 crx,rxl
 MOV16 crz,rzl
 ldx kgx
kg9: rts
kgx: .byte 0
kgxl: .byte <-130,0,130,0
kgxh: .byte >-130,0,0,0
kgzl: .byte 0,<-120,0,120
kgzh: .byte 0,>-120,0,0
; Mond: Winkel fest am Himmel
mond: sec
 lda #<9000
 sbc ang
 sta t0
 lda #>9000
 sbc ang+1
 sta t1
 ; Winkel/65536*2pi*100 = Winkel/104 -> etwa Winkel*2.45/256
 clc
 adc #10
 cmp #20
 bcs mo9
 lda t1
 sta t2
 lda t0
 asl
 rol t2                      ; *2
 lda t1
 cmp #$80
 ror
 clc
 adc t2                      ; *2.5
 clc
 adc #80
 sec
 sbc #8
 cmp #143
 bcs mo9
 tay
 ldx qn
 inc qn
 lda bkt,y
 sta q_nx,x
 txa
 sta bkt,y
 tya
 clc
 adc #16
 sta q_x1,x
 lda #0
 sta q_il,x
 sta q_ih,x
 sta q_sil,x
 sta q_sih,x
 sta q_ul,x
 lda #7
 sta q_uh,x
 lda #<(65535/17)
 sta q_sul,x
 lda #>(65535/17)
 sta q_suh,x
 lda #$84
 sta q_k,x
 lda #22
 sta q_tl,x
 lda #15
 sta q_tf,x
mo9: rts
