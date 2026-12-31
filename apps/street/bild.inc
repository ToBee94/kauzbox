; ============================================================ Spaltenbild: Waende von vorn nach hinten, Boden als Vielecke, Figuren danach von hinten nach vorn
HZ=70                        ; Horizontzeile
TW=$D000                     ; 8 Seiten Fenstermuster (unter dem I/O-Bereich, nur bei $01=$34)
CI=$D800                     ; Halbkreis: sqrt(1-u^2)*255, u=-1..1
HA=$D900                     ; Zufall
LEAF=$DA00                   ; Laub, 2 Seiten: hell, dunkel
TEX=$BC00                    ; Figuren 16x32, spaltenweise, 512 Byte je Bild
QMAX=110                     ; Waende; dazu 16 Plaetze fuer Figuren
QB=$AC00
q_x1=QB
q_il=QB+128
q_ih=QB+128*2
q_sil=QB+128*3
q_sih=QB+128*4
q_tf=QB+128*5
q_tl=QB+128*6
q_th=QB+128*7
q_stf=QB+128*8
q_stl=QB+128*9
q_sth=QB+128*10
q_ul=QB+128*11
q_uh=QB+128*12
q_sul=QB+128*13
q_suh=QB+128*14
q_zl=QB+128*15
q_zh=QB+128*16
q_szl=QB+128*17
q_szh=QB+128*18
q_c=QB+128*19
q_k=QB+128*20                ; 0 glatt, 1-8 Fensterzahl, $80+ Figur
q_sd=QB+128*21
q_nf=QB+128*22
q_nx=QB+128*23
bkt=low4                     ; 160: erste Wand je Startspalte
act=low4+$a0                 ; 32
bgr=low4+$100                ; 160: Himmel und Wiese
stq=low4+$1a0                ; Stapel der Figuren
stc=low4+$1c0
PGN=48
pg_x0=low0
pg_x1=low0+48
pg_tl=low1
pg_th=low1+48
pg_bl=low2
pg_bh=low2+48
pg_c=low3
PGH=$9600
PGE=$AC00-320
.segment "ZEROPAGE"
qn: .res 1
pgn: .res 1
pgh: .res 2
na: .res 1
cx: .res 1
clip: .res 1
gtop: .res 1
first: .res 1
ns: .res 1
ri: .res 1
rq: .res 1
wtop: .res 1
wbot: .res 1
wk: .res 1
wcode: .res 1
wp: .res 2
b1: .res 2
b2: .res 2
b3: .res 2
nfl: .res 1
lit: .res 1
sg_ok: .res 1
mbank: .res 1
hsh: .res 1
.segment "CODE"
; ---------------- ganzes Bild
render: lda #$34
 sta 1
 lda #0
 sta na
 sta cx
 sta cp
 lda #1
 sta cp+1
rc0: lda cx
 and #3
 bne rc1
 lda #1
 sta cp+1
 ldx #79
: lda bgr,x
 sta col0,x
 sta col1,x
 sta col2,x
 sta col3,x
 lda bgr+80,x
 sta col0+80,x
 sta col1+80,x
 sta col2+80,x
 sta col3+80,x
 dex
 bpl :-
rc1: inc cp+1
 ldx cx                      ; neue Waende dieser Spalte
 ldy bkt,x
 bmi rc3
 ldx na
: cpx #31
 bcs :+
 tya
 sta act,x
 inx
: lda q_nx,y
 tay
 bpl :--
 stx na
rc3: ldx #1                  ; nach Naehe sortieren (fast immer schon sortiert)
rs1: cpx na
 bcs rs9
 ldy act,x
 lda q_ih,y
 sta t0
 lda q_il,y
 sta t1
 sty t2
 stx t3
rs2: ldy act-1,x
 lda q_ih,y
 cmp t0
 bcc rs3
 bne rs4
 lda q_il,y
 cmp t1
 bcs rs4
rs3: tya
 sta act,x
 dex
 bne rs2
rs4: lda t2
 sta act,x
 ldx t3
 inx
 bne rs1
rs9: lda #1
 sta first
 lda #160
 sta clip
 lda #HZ
 sta gtop
 lda #0
 sta ns
 sta ri
rw1: ldx ri
 cpx na
 bcs rw9
 ldy act,x
 lda q_k,y
 bpl rw2
 ldx ns                      ; Figur: spaeter, mit der jetzigen Deckung
 tya
 sta stq,x
 lda clip
 sta stc,x
 inc ns
rwn: inc ri
 bne rw1
rw2: sta wk
 lda q_th,y                  ; Oberkante
 beq :+
 bpl rwn
 lda #0
 beq :++
: lda q_tl,y
: sta wtop
 lda first
 beq :++
 lda #0
 sta first
 lda q_ih,y
 clc
 adc #HZ+1
 bcs :+
 cmp #160
 bcc *+4
: lda #160
 sta gtop
 sta clip
: lda clip
 sta wbot
 sec
 sbc wtop
 beq rwn
 bcc rwn
 tax
 sty rq
 lda q_c,y
 sta wcode
 ldy wbot
 dey
 jsr fill
 lda wk
 beq :+
 jsr windows
: lda wtop
 sta clip
 beq rw9
 jmp rwn
rw9: lda gtop                ; Boden
 cmp #159
 bcs rg9
 ldx pgn
 beq rg9
 stx t3
 ldx #0
rg1: lda cx
 cmp pg_x0,x
 bcc rgn
 cmp pg_x1,x
 bcs rgn
 lda pg_tl,x
 sta p1
 lda pg_th,x
 sta p1+1
 lda pg_bl,x
 sta p2
 lda pg_bh,x
 sta p2+1
 ldy cx
 lda (p1),y
 cmp gtop
 bcs :+
 lda gtop
: sta t0
 lda (p2),y
 tay
 sec
 sbc t0
 beq rgn
 bcc rgn
 dey
 stx t1
 sta t2
 lda pg_c,x
 ldx t2
 jsr fill
 ldx t1
rgn: inx
 cpx t3
 bcc rg1
rg9: ldx cx                  ; Sterne
 lda starx
 clc
 adc cx
 tay
 lda HA,y
 cmp starn
 bcs :+
 lda HA+1,y
 and #63
 cmp clip
 bcs :+
 tay
 lda #C_STAR
 sta (cp),y
: ldx ns
 beq ru0
rb1: dec ns
 ldx ns
 lda stc,x
 sta clip
 beq :+
 lda stq,x
 tay
 sty rq
 jsr figur
: ldx ns
 bne rb1
ru0: ldx #0                  ; weiterruecken, Fertige entfernen
 stx t0
ru1: cpx na
 bcs ru9
 ldy act,x
 lda q_x1,y
 cmp cx
 beq ru8
 clc
 lda q_il,y
 adc q_sil,y
 sta q_il,y
 lda q_ih,y
 adc q_sih,y
 sta q_ih,y
 lda q_k,y
 beq ru3
 clc
 lda q_ul,y
 adc q_sul,y
 sta q_ul,y
 lda q_uh,y
 adc q_suh,y
 sta q_uh,y
 lda q_k,y
 bmi ru5
 clc
 lda q_zl,y
 adc q_szl,y
 sta q_zl,y
 lda q_zh,y
 adc q_szh,y
 sta q_zh,y
ru3: clc
 lda q_tf,y
 adc q_stf,y
 sta q_tf,y
 lda q_tl,y
 adc q_stl,y
 sta q_tl,y
 lda q_th,y
 adc q_sth,y
 sta q_th,y
ru5: tya
 ldy t0
 sta act,y
 inc t0
ru8: inx
 bne ru1
ru9: lda t0
 sta na
 lda cx
 and #3
 cmp #3
 bne :+
 lda cx
 lsr
 lsr
 tax
 jsr blit4
: inc cx
 lda cx
 cmp #160
 beq :+
 jmp rc0
: lda #$35
 sta 1
 rts
; ---------------- Fenster einer Wandspalte
windows: ldy rq
 lda q_uh,y                  ; u = U/Z ueber die Kehrwerttabelle
 cmp q_zh,y
 bcc :+
 lda #255
 bne wi0
: sta t0
 lda q_zh,y
 tax
 lda t0
 SETM mA
 ldy T_RL,x
 MUL mA
 sta t1
 ldy T_RH,x
 MUL mA
 clc
 lda mlo
 adc t1
wi0: tay
 lda #0
 sta wp
 lda wk
 clc
 adc #>TW-1
 sta wp+1
 lda (wp),y
 bne :+
 rts
: sta t4                     ; Fensternummer 1-8, +$80 Tuer
 ldy rq
 and #7
 tax
 lda q_sd,y
 clc
 adc mul37,x
 sta hsh
 lda q_nf,y
 sta nfl
 lda q_ih,y                  ; b1 = iz*.75, b2 = iz*.4375 (Unterkante), b3 = iz*1.75
 sta b2+1
 sta t1
 lda q_il,y
 sta b2
 sta t0
 lsr b2+1
 ror b2
 lda b2+1
 lsr
 sta b1+1
 lda b2
 ror
 clc
 adc b2
 sta b1
 lda b1+1
 adc b2+1
 sta b1+1
 clc
 lda b1
 adc t0
 sta b3
 lda b1+1
 adc t1
 sta b3+1
 lda t1
 cmp #90
 bcc :+
 lda #1
 sta nfl
: lda b2                     ; .5 - .0625
 sta t2
 lda b2+1
 lsr
 ror t2
 lsr
 ror t2
 lsr
 ror t2
 sta t3
 sec
 lda b2
 sbc t2
 sta b2
 lda b2+1
 sbc t3
 sta b2+1
wi1: lda b2+1                ; Zeilen relativ zum Horizont
 cmp #128
 bcc :+
 adc #HZ-1
 bcs :++
 rts                         ; schon ueber dem Bild
: adc #HZ
: cmp wbot
 bcc :+
 lda wbot
: sta t2                     ; Ende (ausschliesslich)
 sec
 lda b2
 sbc b1
 lda b2+1
 sbc b1+1
 cmp #128
 bcc :+
 adc #HZ-1
 bcs :++
 lda #0
 beq :++
: adc #HZ
: cmp wtop
 bcs :+
 lda wtop
: sta t3
 lda t4
 bpl wi3
 and #$7f                    ; Tuer: bis zum Boden
 sta t4
 ldx rq
 lda q_ih,x
 clc
 adc #HZ+1
 bcs :+
 cmp wbot
 bcc :++
: lda wbot
: sta t2
 lda wcode
 and #$f8
 ora #1
 bne wi4
wi3: ldx hsh
 lda wcode
 and #$f8
 tay
 lda HA,x
 cmp lit
 tya
 bcs wi4
 ora #7
wi4: sta t5
 lda t2
 sec
 sbc t3
 beq :+
 bcc :+
 tax
 ldy t2
 dey
 lda t5
 jsr fill
: dec nfl
 beq wi9
 lda hsh
 clc
 adc #11
 sta hsh
 sec
 lda b2
 sbc b3
 sta b2
 lda b2+1
 sbc b3+1
 sta b2+1
 bvs wi9
 jmp wi1
wi9: rts
mul37: .repeat 8,i
 .byte (i*37)&255
 .endrepeat
starx: .byte 0
starn: .byte 0
; ---------------- Figur Y = rq, Deckung clip
; A = Zeile oben, t1 = Zeile unten (ausschliesslich), Code t5 -> begrenzt fuellen
strich: sta t0
 lda t1
 cmp clip
 bcc :+
 lda clip
: sec
 sbc t0
 beq :+
 bcc :+
 tax
 clc
 adc t0
 tay
 dey
 lda t5
 jmp fill
: rts
figur: lda q_uh,y
 sta t4
 lda q_zl,y
 sta t1
 lda q_k,y
 and #7
 asl
 tax
 lda figt+1,x
 pha
 lda figt,x
 pha
 rts
figt: .word fbaum-1,ftanne-1,flampe-1,fschild-1,fmond-1,ftex-1,fgross-1
stamm: lda t4                ; Pfosten in der Mitte? C=1
 cmp #116
 bcc :+
 cmp #140
 bcc :++
 clc
: clc
 rts
: sec
 rts
fbaum: jsr stamm
 bcc :+
 lda #C_STAMM
 sta t5
 lda q_tl,y
 jsr strich
: ldx t4
 ldy rq
 lda q_tf,y
 SETM mA
 lda CI,x
 tay
 MUL mA
 sta t3                      ; halbe Hoehe
 ldy rq
 clc
 adc q_tl,y
 bcs :+
 cmp clip
 bcc :++
: lda clip
: sta t1
 lda q_tl,y
 sec
 sbc t3
 bcs :+
 lda #0
: sta t0
 lda t3
 lsr
 lsr
 sta t3
 lda q_tl,y
 sec
 sbc t3
 sta t2                      ; ab hier dunkel
laub: lda t1
 sec
 sbc t0
 bcs :+
 rts
: beq lb9
 lda t4
 lsr
 lsr
 tax
 lda HA,x
 and #63
 sta wp
 sta p1
 lda #>LEAF
 sta wp+1
 lda #>LEAF+1
 sta p1+1
 ldy t1
 dey
lb1: cpy t2
 bcc lb2
 lda (p1),y
 sta (cp),y
 cpy t0
 beq lb9
 dey
 jmp lb1
lb2: lda (wp),y
 sta (cp),y
 cpy t0
 beq lb9
 dey
 jmp lb2
lb9: rts
ftanne: jsr stamm
 bcc :+
 lda #C_STAMM
 sta t5
 lda q_tl,y
 jsr strich
: ldy rq
 lda q_tf,y
 SETM mA
 lda t4                      ; Dreieck
 bpl :+
 eor #$ff
: asl
 tay
 MUL mA
 sta t3
 ldy rq
 lda q_tl,y
 cmp clip
 bcc :+
 lda clip
: sta t1
 lda q_tl,y
 sec
 sbc t3
 bcs :+
 lda #0
: sta t0
 lda t4
 cmp #110
 lda #0
 bcs :+
 lda #255
: sta t2
 jmp laub
flampe: jsr stamm
 bcc :+
 lda #C_MAST
 sta t5
 lda q_tl,y
 jsr strich
 ldy rq
: lda q_sd,y
 beq fl5
 ldx t4                      ; Lichthof
 lda q_tf,y
 asl
 asl
 bcc :+
 lda #255
: SETM mA
 lda CI,x
 tay
 MUL mA
 sta t3
 ldy rq
 clc
 adc q_tl,y
 bcs :+
 cmp clip
 bcc :++
: lda clip
: sta t1
 lda q_tl,y
 sec
 sbc t3
 bcs :+
 lda #0
: sta t0
 eor cx
 lsr
 bcc :+
 inc t0
: ldy t0
: cpy t1
 bcs fl5
 lda #C_GLUT
 sta (cp),y
 iny
 iny
 bne :-
fl5: lda t4                  ; Kopf
 cmp #88
 bcc fl9
 cmp #168
 bcs fl9
 ldy rq
 ldx #C_MAST
 lda q_sd,y
 beq :+
 ldx #C_GLUT
: stx t5
 lda q_tl,y
 clc
 adc q_tf,y
 sta t1
 lda q_tl,y
 jmp strich
fl9: rts
fschild: jsr stamm
 bcc :+
 lda #C_MAST
 sta t5
 lda q_tl,y
 jsr strich
 ldy rq
: lda #C_SCHILD
 sta t5
 lda q_tl,y
 clc
 adc q_tf,y
 sta t1
 lda q_tl,y
 jmp strich
fmond: ldx t4
 lda q_tf,y
 SETM mA
 lda CI,x
 tay
 MUL mA
 sta t3
 ldy rq
 clc
 adc q_tl,y
 sta t1
 lda #C_MOND
 sta t5
 lda q_tl,y
 sec
 sbc t3
 jmp strich
; grosses Schild: schwarze Tafel, davor liegen die Sprites mit ausgestanzter Schrift
fgross: jsr stamm
 bcc :+
 lda #C_MAST
 sta t5
 lda q_tl,y
 jsr strich
 ldy rq                      ; lesbar nur, wenn nichts davor steht
 lda q_tl,y
 clc
 adc #9
 cmp clip
 bcs :+
 lda #1
 sta sg_ok
: lda #C_SCHWARZ
 sta t5
 lda q_tl,y
 clc
 adc #9
 sta t1
 lda q_tl,y
 jmp strich
ftex: lda q_sd,y             ; Bild 0-3, 512 Byte
 asl
 adc #>TEX
 sta wp+1
 lda t4
 lsr
 lsr
 lsr
 lsr
 cmp #8
 bcc :+
 inc wp+1
 and #7
: asl
 asl
 asl
 asl
 asl
 sta wp
 lda q_szl,y
 sta p1
 lda q_szh,y
 sta p1+1
 lda q_c,y
 sta t5
 lda q_tl,y
 sta t0
 lda #0
 sta t2
 sta t3
ft1: lda t0
 cmp clip
 bcs ft9
 ldy t3
 cpy #32
 bcs ft9
 lda (wp),y
 beq ft2
 bpl :+
 lda t5
: ldy t0
 sta (cp),y
ft2: inc t0
 clc
 lda t2
 adc p1
 sta t2
 lda t3
 adc p1+1
 sta t3
 bcc ft1
ft9: rts
