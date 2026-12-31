; ============================================================ Szene: Felder der Karte holen, drehen, in Waende, Boden-Vielecke und Figuren verwandeln
R_MAP=$010000                ; Karte (bis 64 KB)
CBUF=$B800
CDL=$C400                    ; Verzeichnis der Felder: Lage in der Karte, Laenge/8
CDH=$C800
CDN=$CC00
; Ecken
v_xl=low3+48
v_xh=v_xl+12
v_zl=v_xl+24
v_zh=v_xl+36                 ; low3 endet nach 96
.segment "BSS"
v_il: .res 12
v_ih: .res 12
v_sl: .res 12
v_sh: .res 12
v_p: .res 12                 ; 1 = projiziert
rs_n: .res 1                 ; Strassenstuecke
rs_d: .res 24*16             ; x0 z0 x1 z1 dx dz (je 16 Bit), halbe Breite, Gehweg
sg_z: .res 2                 ; naechstes Schild in Lesenaehe: Entfernung, Lage, Name
sg_rx: .res 2
sg_m: .res 1
sg_x: .res 1                 ; Bildspalte und Zeile des grossen Schildes, 255 = keins
sg_y: .res 1
.segment "ZEROPAGE"
px: .res 3                   ; Bruch, tief, hoch
py: .res 3
clock: .res 2                ; Bruch, Stand 0-255
FK: .res 2                    ; Faktor 0.16
D: .res 3
E: .res 3
V0: .res 3
V1: .res 3
W0: .res 2                   ; Bildspalten links/rechts
W1: .res 2
ea: .res 1                   ; Ecken-Nummern
eb: .res 1
ha: .res 1                   ; Hoehen
hb: .res 1
ua: .res 1
ub: .res 1
qc: .res 1
qk: .res 1
qs: .res 1
qf: .res 1
WW: .res 2
I0: .res 3
I1: .res 3
U0: .res 3
U1: .res 3
hp: .res 2                   ; Zeiger in den Feldpuffer
nh: .res 1
nr: .res 1
nq: .res 1
crx: .res 2                  ; Mitte des Hauses
crz: .res 2
nv: .res 1
rtop: .res 2
rbot: .res 2
vi: .res 1
hh: .res 1
rr: .res 1
hc: .res 1
rc: .res 1
ci: .res 1
cj: .res 1
cxl: .res 2
flags: .res 1
.segment "CODE"
.macro MOV16 v,w
 lda v
 sta w
 lda v+1
 sta w+1
.endmacro
; F als Faktor laden
.macro SETF
 lda FK
 SETM mA
 lda FK+1
 SETM mB
.endmacro
; E = D (24 Bit, Vorzeichen) * F >> 16
mulf: lda D+2
 sta t5
 bpl :+
 sec
 lda #0
 sbc D
 sta D
 lda #0
 sbc D+1
 sta D+1
 lda #0
 sbc D+2
 sta D+2
: ldy D                      ; d0*f1
 MUL mB
 sta E
 lda mlo
 sta t0                      ; Byte 1
 lda #0
 sta E+1
 sta E+2
 ldy D+1
 beq mf2
 MUL mA                      ; d1*f0
 tax
 clc
 lda mlo
 adc t0
 txa
 adc E
 sta E
 bcc :+
 inc E+1
: MUL mB                     ; d1*f1
 tax
 clc
 lda mlo
 adc E
 sta E
 txa
 adc E+1
 sta E+1
mf2: ldy D+2
 beq mf3
 MUL mA
 tax
 clc
 lda mlo
 adc E
 sta E
 txa
 adc E+1
 sta E+1
 bcc :+
 inc E+2
: MUL mB
 tax
 clc
 lda mlo
 adc E+1
 sta E+1
 txa
 adc E+2
 sta E+2
mf3: bit t5
 bpl :+
 sec
 lda #0
 sbc E
 sta E
 lda #0
 sbc E+1
 sta E+1
 lda #0
 sbc E+2
 sta E+2
: rts
; F = p1 / p2 (16 Bit, p1 < p2) als Bruch
div16: lda #0
 sta FK
 sta FK+1
 ldx #16
: asl p1
 rol p1+1
 bcs :+
 lda p1
 cmp p2
 lda p1+1
 sbc p2+1
 bcc :++
: lda p1
 sec
 sbc p2
 sta p1
 lda p1+1
 sbc p2+1
 sta p1+1
 sec
: rol FK
 rol FK+1
 dex
 bne :---
 SETF
 rts
; V0 += (V1-V0)*F   bzw.  V1 = V0+(V1-V0)*FK
.macro DIFF v0,v1
 sec
 lda v1
 sbc v0
 sta D
 lda v1+1
 sbc v0+1
 sta D+1
 lda v1+2
 sbc v0+2
 sta D+2
.endmacro
.macro LERP v0,v1,ziel
 DIFF v0,v1
 jsr mulf
 clc
 lda v0
 adc E
 sta ziel
 lda v0+1
 adc E+1
 sta ziel+1
 lda v0+2
 adc E+2
 sta ziel+2
.endmacro
; Ecke X projizieren (v_z >= NEAR)
proj: stx vi
 lda v_zl,x
 ldy v_zh,x
 tax
 tya
 jsr calciz
 ldx vi
 lda v_xl,x
 sta rxl
 lda v_xh,x
 sta rxh
 jsr calcsx
 ldx vi
 lda izl
 sta v_il,x
 lda izh
 sta v_ih,x
 lda sxl
 sta v_sl,x
 lda sxh
 sta v_sh,x
 lda #1
 sta v_p,x
 rts
; Ecke X pruefen und wenn moeglich projizieren
projt: lda #0
 sta v_p,x
 lda v_zh,x
 bmi :+
 bne proj
 lda v_zl,x
 cmp #NEAR
 bcs proj
: rts
; Kante ea->eb vorn abschneiden: verdeckte Ecke wird durch Ecke 10/11 ersetzt. C=1: ganz weg
nearclip: ldx ea
 ldy eb
 lda v_p,x
 bne nc1
 lda v_p,y
 bne nc2
 sec
 rts
nc1: lda v_p,y
 bne nc0
 lda #11                     ; hinten zu nah: von a aus
 jsr ncut
 lda #11
 sta eb
 lda ha
 ldx hb
 jsr nh8
 sta hb
 lda FK+1
 sta ub
nc0: clc
 rts
nc2: ldx eb                  ; vorn zu nah: von b aus
 ldy ea
 lda #10
 jsr ncut
 lda #10
 sta ea
 lda hb
 ldx ha
 jsr nh8
 sta ha
 lda FK+1
 eor #$ff
 sta ua
 clc
 rts
nh8: sta t0                  ; A + (X-A)*FK
 cpx t0
 beq :++
 bcc :+
 txa
 sbc t0
 tay
 MUL mB
 clc
 adc t0
 rts
: stx t1
 sec
 sbc t1
 tay
 MUL mB
 sta t1
 lda t0
 sec
 sbc t1
 rts
: txa
 rts
; X gute Ecke, Y schlechte, A Zielnummer: F = (z(X)-NEAR)/(z(X)-z(Y))
ncut: sta cj
 stx ci
 sty vi
 sec
 lda v_zl,x
 sbc v_zl,y
 sta p2
 lda v_zh,x
 sbc v_zh,y
 sta p2+1
 sec
 lda v_zl,x
 sbc #NEAR
 sta p1
 lda v_zh,x
 sbc #0
 sta p1+1
 jsr div16
 ldx ci
 ldy vi
 sec
 lda v_xl,y
 sbc v_xl,x
 sta D
 lda v_xh,y
 sbc v_xh,x
 sta D+1
 ldy #0
 bvc :+
 eor #$80
: ora #0
 bpl :+
 dey
: sty D+2
 jsr mulf
 ldx ci
 clc
 lda v_xl,x
 adc E
 sta t0
 lda v_xh,x
 adc E+1
 ldx cj
 sta v_xh,x
 lda t0
 sta v_xl,x
 lda #NEAR
 sta v_zl,x
 lda #0
 sta v_zh,x
 jmp proj
; ---------------- Wand von Ecke X nach Ecke Y, Hoehen ha hb (0,2 m), qc Farbe, qk Fenster, qs Zufall, qf Stockwerke
wand: stx ea
 sty eb
 lda #0
 sta ua
 lda #255
 sta ub
 lda v_p,x
 and v_p,y
 bne :+
 jsr nearclip
 bcs wax
 ldx ea
 ldy eb
: sec                        ; von vorn? s(a) < s(b)
 lda v_sl,y
 sbc v_sl,x
 sta WW
 lda v_sh,y
 sbc v_sh,x
 sta WW+1
 bmi wax
 ora WW
 beq wax
 lda v_sh,y                  ; b links vom Bild?
 bmi wax
 ora v_sl,y
 beq wax
 lda v_sh,x                  ; a rechts vom Bild?
 bmi :+
 bne wax
 lda v_sl,x
 cmp #160
 bcs wax
: lda qn
 cmp #QMAX
 bcc wa1
wax: rts
wa1: lda v_sl,x
 sta W0
 lda v_sh,x
 sta W0+1
 lda v_sl,y
 sta W1
 lda v_sh,y
 sta W1+1
 lda v_il,x                  ; Entfernung i0,i1
 sta I0
 lda v_ih,x
 sta I0+1
 lda v_il,y
 sta I1
 lda v_ih,y
 sta I1+1
 lda #0
 sta I0+2
 sta I1+2
 lda ha                      ; Oberkanten
 ldx #I0
 jsr oben
 lda E
 sta V0
 lda E+1
 sta V0+1
 lda E+2
 sta V0+2
 lda hb
 ldx #I1
 jsr oben
 lda E
 sta V1
 lda E+1
 sta V1+1
 lda E+2
 sta V1+2
 lda qk
 beq wa2
 lda ua                      ; u*iz
 SETM mA
 M168 mA,I0,U0
 lda ub
 SETM mA
 M168 mA,I1,U1
 lda #0
 sta U0+2
 sta U1+2
wa2: bit W0+1                ; links abschneiden
 jpl wa3
 sec
 lda #0
 sbc W0
 sta p1
 lda #0
 sbc W0+1
 sta p1+1
 MOV16 WW,p2
 jsr div16
 LERP I0,I1,I0
 LERP V0,V1,V0
 lda qk
 beq :+
 LERP U0,U1,U0
: lda #0
 sta W0
 sta W0+1
 MOV16 W1,WW
wa3: lda W1+1                ; rechts abschneiden
 bne :+
 lda W1
 cmp #161
 jcc wa4
: sec
 lda #160
 sbc W0
 sta p1
 lda #0
 sta p1+1
 MOV16 WW,p2
 jsr div16
 LERP I0,I1,I1
 LERP V0,V1,V1
 lda qk
 beq :+
 LERP U0,U1,U1
: lda #160
 sta W1
wa4: lda W1                  ; Steigungen: F = 65536/Breite
 sec
 sbc W0
 jeq wax2
 tax
 lda T_RL,x
 sta FK
 lda T_RH,x
 sta FK+1
 SETF
 ldx qn
 stx rq
 lda qk                      ; Dachteile bei gleicher Tiefe hinter die Mauern
 cmp #1
 lda I0
 bcs :+
 adc #0
 sbc #11
: php
 sta q_il,x
 plp
 lda I0+1
 bcs :+
 sbc #0
 bcs :+
 lda #0
: sta q_ih,x
 lda V0
 sta q_tf,x
 lda V0+1
 sta q_tl,x
 lda V0+2
 sta q_th,x
 lda qc
 sta q_c,x
 lda qk
 sta q_k,x
 lda qs
 sta q_sd,x
 lda qf
 sta q_nf,x
 ldy W1
 dey
 tya
 sta q_x1,x
 ldy W0                      ; in den Eimer der Startspalte
 lda bkt,y
 sta q_nx,x
 txa
 sta bkt,y
 inc qn
 DIFF I0,I1
 jsr mulf
 ldx rq
 lda E
 sta q_sil,x
 lda E+1
 sta q_sih,x
 DIFF V0,V1
 jsr mulf
 ldx rq
 lda E
 sta q_stf,x
 lda E+1
 sta q_stl,x
 lda E+2
 sta q_sth,x
 lda qk
 bne :+
wax2: rts
: DIFF U0,U1
 jsr mulf
 lda I0+1                    ; so weit schieben, bis das groessere iz das hoechste Bit fuellt
 cmp I1+1
 bcs :+
 lda I1+1
: ldy #0
 cmp #0
 beq :++
: asl
 bcs :+
 iny
 bne :-
: ldx rq
 cpy #8
 bcc :+
 ldy #7
: lda q_sil,x                ; Steigung von Z = Steigung von iz, gleich geschoben
 sta I1
 lda q_sih,x
 sta I1+1
 cpy #0
 beq wa6
wa5: asl U0
 rol U0+1
 asl E
 rol E+1
 asl I0
 rol I0+1
 asl I1
 rol I1+1
 dey
 bne wa5
wa6: lda U0
 sta q_ul,x
 lda U0+1
 sta q_uh,x
 lda E
 sta q_sul,x
 lda E+1
 sta q_suh,x
 lda I0
 sta q_zl,x
 lda I0+1
 sta q_zh,x
 lda I1
 sta q_szl,x
 lda I1+1
 sta q_szh,x
 rts
; X = Zeropage-Adresse von iz, A Hoehe (0,2 m): D = iz*|A-8|/8, E = Zeile*256 (24 Bit)
oben: sec
 sbc #8
 php
 bcs :+
 eor #$ff
 adc #1
: jsr hoch
 plp
 bcc :+
 lda #0
 sbc D
 sta E
 lda #HZ
 sbc D+1
 sta E+1
 lda #0
 sbc D+2
 sta E+2
 rts
: lda D
 sta E
 lda D+1
 adc #HZ
 sta E+1
 lda D+2
 adc #0
 sta E+2
 rts
hoch: SETM mA                ; D = iz*A/8
 ldy 0,x
 MUL mA
 sta D+1
 lda mlo
 sta D
 ldy 1,x
 MUL mA
 sta D+2
 clc
 lda mlo
 adc D+1
 sta D+1
 bcc :+
 inc D+2
: ldy #3
: lsr D+2
 ror D+1
 ror D
 dey
 bne :-
 rts
; ============================================================ Vielecke am Boden: Ecken g_ 0-3 (gegen den Uhrzeigersinn), Farbe qc
GN=130
.segment "BSS"
g_xl: .res 4
g_xh: .res 4
g_zl: .res 4
g_zh: .res 4
.segment "CODE"
poly: ldx #0
 stx nv
 lda #4                      ; Vielecke mit allen Ecken hinter uns verwerfen
 sta t0
: lda g_zh,x
 bmi :+
 bne po1
 lda g_zl,x
 cmp #GN
 bcs po1
: inx
 cpx #4
 bne :--
pox: rts
po1: lda pgn
 cmp #PGN
 bcs pox
 ldx #0
po2: stx ci
 ldy nv
 jsr gin
 bcc po3                     ; Ecke liegt davor: uebernehmen
 lda g_xl,x
 sta v_xl,y
 lda g_xh,x
 sta v_xh,y
 lda g_zl,x
 sta v_zl,y
 lda g_zh,x
 sta v_zh,y
 inc nv
 inx                         ; naechste auch?
 txa
 and #3
 tax
 jsr gin
 bcs po4
 txa
 tay
 ldx ci
 jsr gcut
 jmp po4
po3: inx
 txa
 and #3
 tax
 jsr gin
 bcc po4
 ldy ci
 jsr gcut
po4: ldx ci
 inx
 cpx #4
 bne po2
 ldx nv                      ; projizieren
 dex
: jsr proj
 dex
 bpl :-
 ldx #0                      ; Bildspalten auf 0-160 begrenzen: Spannweite
 lda #160
 sta W0
 stx W1
po5: lda v_sh,x
 bmi po6
 beq :+
 lda #160
 bne po7
: lda v_sl,x
 cmp #160
 bcc po7
 lda #160
 .byte $2c
po6: lda #0
po7: cmp W0
 bcs :+
 sta W0
: cmp W1
 bcc :+
 sta W1
: inx
 cpx nv
 bne po5
 lda W1
 sec
 sbc W0
 jeq pox
 jcc pox
 sta t0
 lda pgh+1
 cmp #>PGE
 jcs pox
 ldy pgn
 lda W0
 sta pg_x0,y
 lda W1
 sta pg_x1,y
 lda qc
 sta pg_c,y
 sec                         ; Zeiger so, dass Index = Bildspalte
 lda pgh
 sbc W0
 sta pg_tl,y
 sta rtop
 lda pgh+1
 sbc #0
 sta pg_th,y
 sta rtop+1
 clc
 lda rtop
 adc t0
 sta pg_bl,y
 sta rbot
 lda rtop+1
 adc #0
 sta pg_bh,y
 sta rbot+1
 asl t0
 lda #0
 rol
 tax
 clc
 lda pgh
 adc t0
 sta pgh
 txa
 adc pgh+1
 sta pgh+1
 inc pgn
 ldx #0                      ; Kanten
po8: stx ci
 inx
 cpx nv
 bne :+
 ldx #0
: stx cj
 ldy ci
 sec
 lda v_sl,x
 sbc v_sl,y
 sta WW
 lda v_sh,x
 sbc v_sh,y
 sta WW+1
 bmi :+
 ora WW
 beq po9
 MOV16 rbot,p4               ; nach rechts: untere Kante
 jmp :++
: sec
 lda #0
 sbc WW
 sta WW
 lda #0
 sbc WW+1
 sta WW+1
 MOV16 rtop,p4
 jmp gkante
: jsr gk1
 jmp po9
gkante: stx t0               ; tauschen: links nach rechts
 tya
 tax
 ldy t0
 jsr gk1
po9: ldx ci
 inx
 cpx nv
 bne po8
 rts
; Kante von Y nach X (s(Y) < s(X)), Breite WW, Ziel p4
gk1: lda v_sh,x
 bmi gkx
 ora v_sl,x
 beq gkx
 lda v_sh,y
 bmi :+
 bne gkx
 lda v_sl,y
 cmp #160
 bcc :+
gkx: rts
: lda v_sl,y
 sta W0
 lda v_sh,y
 sta W0+1
 lda v_sl,x
 sta W1
 lda v_sh,x
 sta W1+1
 lda v_il,y
 sta I0
 lda v_ih,y
 sta I0+1
 lda v_il,x
 sta I1
 lda v_ih,x
 sta I1+1
 lda #0
 sta I0+2
 sta I1+2
 bit W0+1
 bpl gk3
 sec
 lda #0
 sbc W0
 sta p1
 lda #0
 sbc W0+1
 sta p1+1
 MOV16 WW,p2
 jsr div16
 LERP I0,I1,I0
 lda #0
 sta W0
 sta W0+1
 MOV16 W1,WW
gk3: lda W1+1
 bne :+
 lda W1
 cmp #161
 bcc gk4
: sec
 lda #160
 sbc W0
 sta p1
 lda #0
 sta p1+1
 MOV16 WW,p2
 jsr div16
 LERP I0,I1,I1
 lda #160
 sta W1
gk4: lda W1
 sec
 sbc W0
 beq gkx2
 tax
 lda T_RL,x
 sta FK
 lda T_RH,x
 sta FK+1
 SETF
 DIFF I0,I1
 jsr mulf
 ldy W0
gk5: lda I0+1
 clc
 adc #HZ+1
 cmp #160
 bcc :+
 lda #160
: sta (p4),y
 clc
 lda I0
 adc E
 sta I0
 lda I0+1
 adc E+1
 sta I0+1
 iny
 cpy W1
 bne gk5
gkx2: rts
gin: lda g_zh,x              ; C=1: Ecke X weit genug vorn
 bmi :+
 bne :++
 lda g_zl,x
 cmp #GN
 rts
: clc
 rts
: sec
 rts
; Schnitt X (vorn) - Y (hinten) -> neue Ecke
gcut: stx cj
 sty vi
 sec
 lda g_zl,x
 sbc g_zl,y
 sta p2
 lda g_zh,x
 sbc g_zh,y
 sta p2+1
 sec
 lda g_zl,x
 sbc #GN
 sta p1
 lda g_zh,x
 sbc #0
 sta p1+1
 jsr div16
 ldx cj
 ldy vi
 sec
 lda g_xl,y
 sbc g_xl,x
 sta D
 lda g_xh,y
 sbc g_xh,x
 sta D+1
 ldy #0
 ora #0
 bpl :+
 dey
: sty D+2
 jsr mulf
 ldx cj
 ldy nv
 clc
 lda g_xl,x
 adc E
 sta v_xl,y
 lda g_xh,x
 adc E+1
 sta v_xh,y
 lda #GN
 sta v_zl,y
 lda #0
 sta v_zh,y
 inc nv
 rts
