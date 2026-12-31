; Sprachanalyse, komplett auf dem C64, 50 Bilder je Sekunde Aufnahme:
; Vorbetonung, Fenster, Autokorrelation 0-10, Levinson-Durbin, Spektrum an 128 Stellen, Gipfel = Formanten,
; dazu Tonhoehe aus der Differenzfunktion bei 4 kHz (quadrierte Unterschiede aus Tabellen), Nulldurchgaenge, Lautstaerke
.segment "ZEROPAGE":zeropage
fa_: .res 2                  ; 16x16
fb_: .res 2
fr_: .res 4
fs_: .res 1
ac: .res 4
ii: .res 1
jj: .res 1
kk: .res 1
ixl: .res 1
ixh: .res 1
sgn: .res 1
q1: .res 2
q2: .res 2
q3: .res 2
q4: .res 2
q5: .res 2
q6: .res 2
q7: .res 2
q8: .res 2
d0: .res 3
ea: .res 3
eb: .res 3
src: .res 3                  ; Lesestelle im REU
mxl: .res 1
mxh: .res 1
.segment "LOWBSS"
le: .res 2
lmax: .res 2
zc: .res 1
npk: .res 1
rr: .res 22                  ; R0-R10
aa: .res 22                  ; Praediktor Q12
bb: .res 22
en: .res 2
kq: .res 2
pv: .res 1
lag: .res 2
af: .res 2                   ; Bild der Analyse
an_n: .res 2
f1_: .res 4                  ; Formant: Lage (2), Pegel (2)
f2_: .res 4
f3_: .res 4
hi_: .res 4
lastf1: .res 2
lastf2: .res 2
lastf3: .res 2
vo: .res 1
pvo: .res 1
nvk: .res 1
smin: .res 1
.segment "CODE"
; fa_ * fb_ -> fr_ (32 Bit, mit Vorzeichen)
smul: lda fa_+1
 eor fb_+1
 sta fs_
 lda fa_+1
 bpl :+
 sec
 lda #0
 sbc fa_
 sta fa_
 lda #0
 sbc fa_+1
 sta fa_+1
: lda fb_+1
 bpl :+
 sec
 lda #0
 sbc fb_
 sta fb_
 lda #0
 sbc fb_+1
 sta fb_+1
: lda fa_
 ldy fb_
 jsr mul8
 stx fr_
 sta fr_+1
 lda fa_+1
 ldy fb_+1
 jsr mul8
 stx fr_+2
 sta fr_+3
 lda fa_
 ldy fb_+1
 jsr mul8
 jsr sm1
 lda fa_+1
 ldy fb_
 jsr mul8
 jsr sm1
 lda fs_
 bpl :+
 sec
 lda #0
 sbc fr_
 sta fr_
 lda #0
 sbc fr_+1
 sta fr_+1
 lda #0
 sbc fr_+2
 sta fr_+2
 lda #0
 sbc fr_+3
 sta fr_+3
: rts
sm1: tay
 clc
 txa
 adc fr_+1
 sta fr_+1
 tya
 adc fr_+2
 sta fr_+2
 bcc :+
 inc fr_+3
: rts
; 32*log2 der 32-Bit-Zahl fr_ -> A tief, Y hoch (0 bleibt 0)
lg32: ldx #24
 lda fr_+3
 bne lgb
 ldx #16
 lda fr_+2
 bne lga
 ldx #8
 lda fr_+1
 bne lg9
 ldx #0
 lda fr_
 bne lg8
 tay
 rts
lgb: ldy fr_+2
 jmp lgs
lga: ldy fr_+1
 jmp lgs
lg9: ldy fr_
 jmp lgs
lg8: ldy #0
lgs: sty t0
 cmp #$80
 bcs lgn
: dex
 asl t0
 rol
 bpl :-
lgn: tay                     ; Mantisse; X = Zweierpotenz (darf negativ sein)
 lda lg,y
 sta t0
 txa
 ldy #0
 cmp #$80
 bcc :+
 dey
: sty t1
 ldy #5
: asl
 rol t1
 dey
 bne :-
 clc
 adc t0
 pha
 lda t1
 adc #0
 tay
 pla
 rts
; ---- 324 Rohwerte ab Bildmitte-164 holen
fetchraw: LDW k_c,RAW
 LDW k_n,324
 lda src
 sta k_r
 lda src+1
 sta k_r+1
 lda src+2
 sta k_r+2
 jmp k_fetch
; Lautheit: Summe x^2 ueber 240 Werte -> le
energy: lda #0
 sta fr_
 sta fr_+1
 sta fr_+2
 sta fr_+3
 ldy #239
en1: lda RAW+44,y
 sec
 sbc #128
 bcs :+
 eor #$ff
 adc #1
: tax
 clc
 lda dpl,x
 adc fr_
 sta fr_
 lda dph,x
 adc fr_+1
 sta fr_+1
 bcc :+
 inc fr_+2
: dey
 cpy #$ff
 bne en1
 jsr lg32
 sta le
 sty le+1
 rts
; ================================================== ein Bild
frame: jsr energy
 lda #0
 sta npk
 sta pv
 sta zc
 sta mxl
 sta mxh
 ldy #159                    ; Nulldurchgaenge der mittleren 160 Werte
: lda RAW+43+41,y
 eor RAW+43+40,y
 bpl :+
 inc zc
: dey
 cpy #$ff
 bne :--
 ldx #0                      ; y = 16 x[n] - 15 x[n-1] = 16 (x[n]-x[n-1]) + x[n-1]
fr1: lda #0
 sta t1
 lda RAW+44,x
 sec
 sbc RAW+43,x
 bcs :+
 dec t1
: asl
 rol t1
 asl
 rol t1
 asl
 rol t1
 asl
 rol t1
 clc
 adc RAW+43,x
 bcc :+
 inc t1
: sec
 sbc #128
 bcs :+
 dec t1
: sta YL,x
 lda t1
 sta YH,x
 bpl :+                      ; Betrag, Maximum
 sec
 lda #0
 sbc YL,x
 sta t0
 lda #0
 sbc t1
 jmp :++
: ldy YL,x
 sty t0
: cmp mxh
 bcc :++
 bne :+
 ldy t0
 cpy mxl
 bcc :++
: sta mxh
 lda t0
 sta mxl
: inx
 cpx #240
 bne fr1
 lda mxh
 bne :+
 lda mxl
 cmp #20
 bcs :+
 jmp voice                   ; Stille
: jsr shifts                 ; A = Verschiebung
 tay
 lda #<YL
 ldx #240
 jsr norm
 ldx #0                      ; Fenster: Betrag * w, gerundet wie (p+128)>>8
fr3: stx ii
 ldy win,x
 lda YH,x
 bpl fr4
 eor #$ff
 clc
 adc #1
 jsr mul8
 cpx #$81                    ; -p: abrunden heisst hier (127+Rest) weg
 adc #0
 eor #$ff
 sec
 adc #0
 jmp fr5
fr4: jsr mul8
 cpx #$80
 adc #0
fr5: ldx ii
 eor #$80
 sta ZB+10,x
 inx
 cpx #240
 bne fr3
 ldx #9
 lda #$80
: sta ZB,x
 sta ZB+250,x
 dex
 bpl :-
 lda #0                      ; E = Summe z^2
 sta ea
 sta ea+1
 sta ea+2
 ldy #239
: lda ZB+10,y
 sec
 sbc #128
 bcs :+
 eor #$ff
 adc #1
: tax
 clc
 lda dpl,x
 adc ea
 sta ea
 lda dph,x
 adc ea+1
 sta ea+1
 bcc :+
 inc ea+2
: dey
 cpy #$ff
 bne :---
 lda ea+2                    ; Stellen bis Bit 22
 ora ea+1
 ora ea
 bne :+
 jmp voice
: lda ea
 sta d0
 lda ea+1
 sta d0+1
 lda ea+2
 sta d0+2
 ldx #0
: lda d0+2
 asl
 bmi :+
 asl d0
 rol d0+1
 rol d0+2
 inx
 bne :-
: stx jj                     ; Bit 6 von Byte 2 gesetzt = E < 2^23
 ldx #0
 jsr putr
 ldx #1
 stx kk
fr6: lda #<ZB
 clc
 adc kk
 sta ad1+1
 lda #249
 jsr dsum0
 lsr d0+2                    ; R = E - D/2
 ror d0+1
 ror d0
 sec
 lda ea
 sbc d0
 sta d0
 lda ea+1
 sbc d0+1
 sta d0+1
 lda ea+2
 sbc d0+2
 sta d0+2
 ldx jj
 beq :++
: asl d0
 rol d0+1
 rol d0+2
 dex
 bne :-
: lda kk
 asl
 tax
 jsr putr
 inc kk
 lda kk
 cmp #11
 bne fr6
 lda rr+1                    ; R0 * (1+1/512)
 lsr
 sec
 adc rr
 sta rr
 bcc :+
 inc rr+1
 bpl :+
 lda #$7f
 sta rr+1
 lda #$ff
 sta rr
: jsr levin
 jsr spect
 jsr peaks
 jmp voice
putr: lda d0+1
 sta rr,x
 lda d0+2
 sta rr+1,x
 rts
; Summe der quadrierten Unterschiede (ZB) - (ad1), Y = letzter Index -> d0
dsum0: tay
 lda #0
 sta d0
 sta d0+1
 sta d0+2
ds1: lda ZB,y
 sec
ad1: sbc ZB,y
 tax
 bcs ds2
 lda dnl,x                   ; C = 0
 adc d0
 sta d0
 lda dnh,x
 adc d0+1
 sta d0+1
 bcc :+
 inc d0+2
: dey
 cpy #$ff
 bne ds1
 rts
ds2: clc
 lda dpl,x
 adc d0
 sta d0
 lda dph,x
 adc d0+1
 sta d0+1
 bcc :+
 inc d0+2
: dey
 cpy #$ff
 bne ds1
 rts
; groesste Verschiebung, bei der mx noch unter 32768 bleibt
shifts: ldx #0
: lda mxh
 and #$40
 bne :+
 asl mxl
 rol mxh
 inx
 cpx #15
 bne :-
: txa
 rts
; YL/YH (X Werte) um Y Stellen nach links, gerundetes hohes Byte -> YH, begrenzt auf +-127
norm: sty t2
 stx t3
 ldx #0
no1: lda YH,x
 sta t1
 lda YL,x
 ldy t2
 beq :++
: asl
 rol t1
 dey
 bne :-
: asl                        ; +128 >> 8
 lda t1
 adc #0
 bvc :+
 lda #$7f
: cmp #$80
 bne :+
 lda #$81
: sta YH,x
 inx
 cpx t3
 bne no1
 rts
; ---------------------------------------------- Levinson-Durbin
levin: ldx #21
 lda #0
: sta aa,x
 dex
 bpl :-
 lda #$10
 sta aa+1
 lda rr
 sta en
 lda rr+1
 sta en+1
 lda #1
 sta ii
lv1: lda ii                  ; acc = R[i]<<12 + Summe a[j] R[i-j]
 asl
 tax
 lda #0
 sta ac
 sta ac+3
 lda rr,x
 sta ac+1
 lda rr+1,x
 sta ac+2
 bpl :+
 dec ac+3
: ldy #4
: asl ac+1
 rol ac+2
 rol ac+3
 dey
 bne :-
 lda #1
 sta jj
lv2: lda jj
 cmp ii
 beq lv3
 asl
 tax
 lda aa,x
 sta fa_
 lda aa+1,x
 sta fa_+1
 lda ii
 sec
 sbc jj
 asl
 tax
 lda rr,x
 sta fb_
 lda rr+1,x
 sta fb_+1
 jsr smul
 clc
 lda ac
 adc fr_
 sta ac
 lda ac+1
 adc fr_+1
 sta ac+1
 lda ac+2
 adc fr_+2
 sta ac+2
 lda ac+3
 adc fr_+3
 sta ac+3
 inc jj
 bne lv2
lv3: ldy #4                  ; >> 12
: lda ac+3
 cmp #$80
 ror ac+3
 ror ac+2
 ror ac+1
 dey
 bne :-
 lda ac+2
 sta sgn
 bpl :+
 sec
 lda #0
 sbc ac+1
 sta ac+1
 lda #0
 sbc ac+2
 sta ac+2
: lda ac+1                   ; hoechstens E-1
 cmp en
 lda ac+2
 sbc en+1
 bcc :+
 lda en
 sbc #1
 sta ac+1
 lda en+1
 sbc #0
 sta ac+2
: lda #0                     ; k = acc/E in Q15
 sta kq
 sta kq+1
 ldy #15
: asl ac+1
 rol ac+2
 lda ac+1
 sec
 sbc en
 tax
 lda ac+2
 sbc en+1
 bcc :+
 sta ac+2
 stx ac+1
: rol kq
 rol kq+1
 dey
 bne :--
 lda sgn
 bmi :+
 sec                         ; R positiv -> k negativ
 lda #0
 sbc kq
 sta kq
 lda #0
 sbc kq+1
 sta kq+1
: ldx #21
: lda aa,x
 sta bb,x
 dex
 bpl :-
 lda #1
 sta jj
lv4: lda jj                  ; a[j] += k a[i-j]
 cmp ii
 beq lv5
 lda ii
 sec
 sbc jj
 asl
 tax
 lda bb,x
 sta fa_
 lda bb+1,x
 sta fa_+1
 jsr mulk
 lda jj
 asl
 tax
 clc
 lda bb,x
 adc fr_+2
 sta aa,x
 lda bb+1,x
 adc fr_+3
 bvc lv6
 lda #$80
 ldy bb+1,x
 bmi lv6
 lda #$7f
lv6: sta aa+1,x
 inc jj
 bne lv4
lv5: lda ii
 asl
 tax
 lda kq
 sta aa,x
 lda kq+1
 ldy #3
: cmp #$80
 ror
 ror aa,x
 dey
 bne :-
 sta aa+1,x
 lda kq                      ; E -= k^2 E
 sta fa_
 lda kq+1
 sta fa_+1
 jsr mulk
 lda fr_+2
 sta fa_
 lda fr_+3
 sta fa_+1
 lda en
 sta fb_
 lda en+1
 sta fb_+1
 jsr smul
 asl fr_+1
 rol fr_+2
 rol fr_+3
 sec
 lda en
 sbc fr_+2
 sta en
 lda en+1
 sbc fr_+3
 sta en+1
 bne :+
 lda en
 cmp #8
 bcc lv9
: inc ii
 lda ii
 cmp #11
 beq lv9
 jmp lv1
lv9: rts
mulk: lda kq                 ; (kq * fa_) >> 15 -> fr_+2,3
 sta fb_
 lda kq+1
 sta fb_+1
 jsr smul
 asl fr_+1
 rol fr_+2
 rol fr_+3
 rts
; ---------------------------------------------- |A|^2 an 128 Stellen, als 32*log2 -> GL/GH (klein = Gipfel)
spect: ldx #0
 txa
: sta ACR,x
 sta ACR+$100,x
 inx
 bne :-
 lda #1
 sta kk
sp1: lda kk                  ; a' = (a + a*g/256) / 4
 asl
 tax
 lda aa,x
 sta fa_
 lda aa+1,x
 sta fa_+1
 ldy kk
 lda gam,y
 sta fb_
 lda #0
 sta fb_+1
 jsr smul
 lda kk
 asl
 tax
 clc
 lda aa,x
 adc fr_+1
 sta t0
 lda aa+1,x
 adc fr_+2
 cmp #$80
 ror
 ror t0
 cmp #$80
 ror
 ror t0
 sta sgn
 ora #0
 bpl :+                      ; Betrag
 sta t1
 sec
 lda #0
 sbc t0
 sta t0
 lda #0
 sbc t1
: sta t1
 lda t0                      ; Zeiger: q1-q4 fuer das tiefe, q5-q8 fuer das hohe Byte
 sta q1
 sta q3
 eor #$ff
 sta q2
 sta q4
 lda t1
 sta q5
 sta q7
 eor #$ff
 sta q6
 sta q8
 lda #>sql
 sta q1+1
 sta q5+1
 lda #>srl
 sta q2+1
 sta q6+1
 lda #>sqh
 sta q3+1
 sta q7+1
 lda #>srh
 sta q4+1
 sta q8+1
 lda kk
 sta ixl
 lda #0
 sta ixh
 lda kk                      ; gerade k: Bloecke 0-3, ungerade 4-7 (zu 64)
 and #1
 beq :+
 lda #1
: clc
 adc #>ACR
 sta sa0+2
 sta sa1+2
 sta sa2+2
 sta sa3+2
 sta sa4+2
 sta sa5+2
 sta sa6+2
 sta sa7+2
 sta sa8+2
 sta sa9+2
 sta sa10+2
 sta sa11+2
 sta sa12+2
 sta sa13+2
 sta sa14+2
 sta sa15+2
 ldx #0
sp2: jsr prod
 lda ixh
 lsr
 ror
 eor ixl
 eor sgn
 bmi sp3
 clc
 lda t2
sa0: adc ACR+0,x
sa1: sta ACR+0,x
 lda t3
sa2: adc ACR+64,x
sa3: sta ACR+64,x
 jmp sp4
sp3: sec
sa4: lda ACR+0,x
 sbc t2
sa5: sta ACR+0,x
sa6: lda ACR+64,x
 sbc t3
sa7: sta ACR+64,x
sp4: lda ixl                 ; Imaginaerteil: 128 Schritte zurueck
 sec
 sbc #128
 sta ixl
 bcs :+
 dec ixh
: jsr prod
 lda ixh
 lsr
 ror
 eor ixl
 eor sgn
 bmi sp5
 clc
 lda t2
sa8: adc ACR+128,x
sa9: sta ACR+128,x
 lda t3
sa10: adc ACR+192,x
sa11: sta ACR+192,x
 jmp sp8
sp5: sec
sa12: lda ACR+128,x
 sbc t2
sa13: sta ACR+128,x
sa14: lda ACR+192,x
 sbc t3
sa15: sta ACR+192,x
sp8: lda ixl                 ; +128 + 2k
 clc
 adc #128
 sta ixl
 bcc :+
 inc ixh
: lda kk
 asl
 adc ixl
 sta ixl
 bcc :+
 inc ixh
: inx
 cpx #64
 jne sp2
 inc kk
 lda kk
 cmp #11
 beq :+
 jmp sp1
: ldx #63                    ; je Stelle: gerade + ungerade und gerade - ungerade
sp9: stx ii
 clc
 lda ACR,x                   ; +a0 = 1024
 adc #0
 sta ac
 lda ACR+64,x
 adc #4
 sta ac+1
 lda ACR+128,x
 sta ac+2
 lda ACR+192,x
 sta ac+3
 clc
 lda ac
 adc ACR+256,x
 sta fa_
 lda ac+1
 adc ACR+320,x
 jsr sqf
 ldx ii
 clc
 lda ac+2
 adc ACR+384,x
 sta fa_
 lda ac+3
 adc ACR+448,x
 jsr sqadd
 ldx ii
 sta GL,x
 tya
 sta GH,x
 sec
 lda ac
 sbc ACR+256,x
 sta fa_
 lda ac+1
 sbc ACR+320,x
 jsr sqf
 ldx ii
 sec
 lda ac+2
 sbc ACR+384,x
 sta fa_
 lda ac+3
 sbc ACR+448,x
 jsr sqadd
 pha
 lda ii
 eor #127
 tax
 pla
 sta GL,x
 tya
 sta GH,x
 ldx ii
 dex
 bpl sp9
 rts
; (Betrag a' * CM[ixl]) >> 8 -> t2,t3; X bleibt
prod: ldy ixl
 lda cm,y
 tay
 lda (q1),y
 cmp (q2),y
 lda (q3),y
 sbc (q4),y
 sta t2
 lda (q5),y
 sec
 sbc (q6),y
 sta t3
 lda (q7),y
 sbc (q8),y
 tay
 clc
 lda t3
 adc t2
 sta t2
 bcc :+
 iny
: sty t3
 rts
; fa_/A quadrieren -> d0.. (32 Bit in ea/eb zwischengelagert)
sqf: sta fa_+1
 jsr sqs
 lda fr_
 sta p32
 lda fr_+1
 sta p32+1
 lda fr_+2
 sta p32+2
 lda fr_+3
 sta p32+3
 rts
sqadd: sta fa_+1
 jsr sqs
 clc
 lda fr_
 adc p32
 sta fr_
 lda fr_+1
 adc p32+1
 sta fr_+1
 lda fr_+2
 adc p32+2
 sta fr_+2
 lda fr_+3
 adc p32+3
 sta fr_+3
 jmp lg32
sqs: lda fa_+1
 bpl :+
 sec
 lda #0
 sbc fa_
 sta fa_
 lda #0
 sbc fa_+1
 sta fa_+1
: ldy fa_
 lda dpl,y
 sta fr_
 lda dph,y
 sta fr_+1
 ldx fa_+1
 lda dpl,x
 sta fr_+2
 lda dph,x
 sta fr_+3
 txa
 beq :+
 jsr mul8                    ; 2 * hoch * tief
 sta t0
 txa
 asl
 rol t0
 bcc :++
 inc fr_+3
 jmp :++
: rts
: clc
 adc fr_+1
 sta fr_+1
 lda t0
 adc fr_+2
 sta fr_+2
 bcc :+
 inc fr_+3
: rts
.segment "LOWBSS"
p32: .res 4
.segment "CODE"
; ---------------------------------------------- Gipfel
peaks: ldx #1
pk1: lda GL,x                ; G[i] <= G[i-1] und G[i] < G[i+1]
 sta t0
 lda GH,x
 sta t1
 sec
 lda GL-1,x
 sbc t0
 sta ac                      ; ac = G[i-1]-G[i]
 lda GH-1,x
 sbc t1
 sta ac+1
 jmi pk8
 sec
 lda GL+1,x
 sbc t0
 sta ac+2
 lda GH+1,x
 sbc t1
 sta ac+3
 jmi pk8
 ora ac+2
 jeq pk8
 stx ii
 clc                         ; Nenner
 lda ac
 adc ac+2
 sta fa_
 lda ac+1
 adc ac+3
 sta fa_+1
 sec                         ; Zaehler G[i-1]-G[i+1]
 lda ac
 sbc ac+2
 sta fb_
 lda ac+1
 sbc ac+3
 sta fb_+1
 sta sgn
 bpl :+
 sec
 lda #0
 sbc fb_
 sta fb_
 lda #0
 sbc fb_+1
 sta fb_+1
: ldx #4
 jsr quot
 ldx sgn
 bpl :+
 eor #$ff
 clc
 adc #1
: sta t2                     ; -4..4
 ldx npk
 cpx #20
 bcs pk9
 lda #0
 sta t3
 lda ii
 asl
 asl
 rol t3
 asl
 rol t3
 clc
 adc #4
 bcc :+
 inc t3
: ldy t2
 bpl :+
 dec t3
: clc
 adc t2
 sta PFL,x
 lda t3
 adc #0
 sta PFH,x
 ldy ii                      ; Pegel = -G - DE
 sec
 lda #0
 sbc t0
 sta PLL,x
 lda #0
 sbc t1
 sta PLH,x
 sec
 lda PLL,x
 sbc de,y
 sta PLL,x
 bcs :+
 dec PLH,x
: inc npk
 ldx ii
pk8: inx
 cpx #127
 beq pk9
 jmp pk1
pk9: rts
; (X * fb_ + fa_/2) / fa_ -> A (X = 4 oder 16, Ergebnis klein)
quot: stx t4
 lda #0
 sta t5
: lsr t4
 bcs :+
 asl fb_
 rol fb_+1
 bcc :-
: lda fa_+1
 lsr
 sta t5
 lda fa_
 ror
 clc
 adc fb_
 sta fb_
 lda t5
 adc fb_+1
 sta fb_+1
 ldx #0
: sec
 lda fb_
 sbc fa_
 tay
 lda fb_+1
 sbc fa_+1
 bcc :+
 sta fb_+1
 sty fb_
 inx
 cpx #17
 bne :-
: txa
 rts
; ---------------------------------------------- Tonhoehe
voice: lda #0
 sta mxl
 sta mxh
 sta ac
 sta ac+1
 sta ac+2
 ldx #0                      ; s = Summe von 5 Werten - 640, jeder zweite
 LDW ptr,RAW
vc1: ldy #0
 sty t1
 lda (ptr),y
 .repeat 4
 iny
 clc
 adc (ptr),y
 bcc :+
 inc t1
: .endrepeat
 sta YL,x
 sec
 lda t1
 sbc #>640
 sta t1                      ; 640 = $280
 lda YL,x
 sec
 sbc #<640
 sta YL,x
 bcs :+
 dec t1
: lda t1
 sta YH,x
 clc
 lda ac
 adc YL,x
 sta ac
 lda ac+1
 adc YH,x
 sta ac+1
 ldy #0
 lda t1
 bpl :+
 dey
: tya
 adc ac+2
 sta ac+2
 lda ptr
 clc
 adc #2
 sta ptr
 bcc :+
 inc ptr+1
: inx
 cpx #160
 bne vc1
 ldy #5                      ; Mittelwert = ((Summe>>5)*205)>>10
: lda ac+2
 cmp #$80
 ror ac+2
 ror ac+1
 ror ac
 dey
 bne :-
 lda ac
 sta fa_
 lda ac+1
 sta fa_+1
 LDW fb_,205
 jsr smul
 lda fr_+2
 cmp #$80
 ror
 ror fr_+1
 cmp #$80
 ror
 ror fr_+1
 sta fr_+2
 ldx #0
vc2: sec
 lda YL,x
 sbc fr_+1
 sta YL,x
 sta t0
 lda YH,x
 sbc fr_+2
 sta YH,x
 bpl :+
 sta t1
 sec
 lda #0
 sbc t0
 sta t0
 lda #0
 sbc t1
: cmp mxh
 bcc :++
 bne :+
 ldy t0
 cpy mxl
 bcc :++
: sta mxh
 lda t0
 sta mxl
: inx
 cpx #160
 bne vc2
 lda mxh
 bne :+
 lda mxl
 cmp #4
 bcs :+
 rts
: jsr shifts
 tay
 ldx #160
 jsr norm
 lda #0
 sta ea
 sta ea+1
 sta ea+2
 ldx #159
: lda YH,x
 eor #$80
 sta ZB,x
 lda YH,x
 bpl :+
 eor #$ff
 clc
 adc #1
: sta YH,x                   ; Betrag
 tay
 clc
 lda dpl,y
 adc ea
 sta ea
 lda dph,y
 adc ea+1
 sta ea+1
 bcc :+
 inc ea+2
: dex
 cpx #$ff
 bne :---
 ldx #2
: lda ea,x
 sta eb,x
 dex
 bpl :-
 ldx #1                      ; Verschiebungen 1-8 nur abziehen
 stx jj
: jsr edge
 inc jj
 lda jj
 cmp #9
 bne :-
vc3: jsr edge                ; jj = Verschiebung 9..60
 clc
 lda #<ZB
 adc jj
 sta ad1+1
 lda #159
 sec
 sbc jj
 jsr dsum0
 clc                         ; T = Ea + Eb
 lda ea
 adc eb
 sta fr_
 lda ea+1
 adc eb+1
 sta fr_+1
 lda ea+2
 adc eb+2
 sta fr_+2
 lda d0
 cmp fr_
 lda d0+1
 sbc fr_+1
 lda d0+2
 sbc fr_+2
 lda #0
 bcs vc4
 ldy #8                      ; (D<<8)/T
: asl d0
 rol d0+1
 rol d0+2
 bcs :+
 lda d0
 cmp fr_
 lda d0+1
 sbc fr_+1
 lda d0+2
 sbc fr_+2
 bcc :++
: sec
 lda d0
 sbc fr_
 sta d0
 lda d0+1
 sbc fr_+1
 sta d0+1
 lda d0+2
 sbc fr_+2
 sta d0+2
 sec
: rol t0
 dey
 bne :---
 lda t0
 eor #$ff
vc4: ldx jj
 sta QQ-9,x
 inc jj
 lda jj
 cmp #61
 bne vc3
 ldx #0                      ; groesster Wert (erster gewinnt)
 lda #0
 ldy #0
: cmp QQ,x
 bcs :+
 lda QQ,x
 txa
 tay
 lda QQ,x
: inx
 cpx #52
 bne :--
 sty ii
 sta t0                      ; Schwelle = b - b/8 - b/32
 lsr
 lsr
 lsr
 sta t1
 lsr
 lsr
 sta t2
 lda t0
 sec
 sbc t1
 sbc t2
 sta t1
 ldx #1
vc5: lda QQ,x
 cmp t1
 bcc :+
 beq :+
 cmp QQ-1,x
 bcc :+
 cmp QQ+1,x
 bcc :+
 stx ii
 bcs vc6
: inx
 cpx #51
 bne vc5
vc6: ldx ii
 lda QQ,x
 sta pv
 lda #0
 sta t2
 cpx #0
 beq vc7
 cpx #51
 beq vc7
 lda #0                      ; Parabel
 sta fa_+1
 lda QQ,x
 sec
 sbc QQ-1,x
 sta ac
 lda QQ,x
 sec
 sbc QQ+1,x
 bcs :+
 lda #0
: clc
 adc ac
 sta fa_
 rol fa_+1
 ora fa_+1
 beq vc7
 lda #0
 sta fb_+1
 sta sgn
 lda QQ+1,x
 sec
 sbc QQ-1,x
 bcs :+
 dec sgn
 eor #$ff
 adc #1
: sta fb_
 ldx #16
 jsr quot
 ldx sgn
 bpl :+
 eor #$ff
 clc
 adc #1
: sta t2
vc7: lda ii                  ; Periode = (i+9)*32 + d
 clc
 adc #9
 sta lag+1
 lda #0
 lsr lag+1
 ror
 lsr lag+1
 ror
 lsr lag+1
 ror
 ldx t2
 bpl :+
 dec lag+1
: clc
 adc t2
 sta lag
 bcc :+
 inc lag+1
: rts
edge: lda #160               ; Ea -= s[160-l]^2, Eb -= s[l-1]^2
 sec
 sbc jj
 tax
 ldy YH,x
 sec
 lda ea
 sbc dpl,y
 sta ea
 lda ea+1
 sbc dph,y
 sta ea+1
 bcs :+
 dec ea+2
: ldx jj
 ldy YH-1,x
 sec
 lda eb
 sbc dpl,y
 sta eb
 lda eb+1
 sbc dph,y
 sta eb+1
 bcs :+
 dec eb+2
: rts
; ---------------------------------------------- Verfolgung: Gipfel -> Sprachbild 8 Byte ab (ptr)
; naechster Gipfel ab X mit fa_ < f < fb_: C = 0 gefunden, X = Nummer
nextpk: cpx npk
 bcs np9
 lda fa_
 cmp PFL,x
 lda fa_+1
 sbc PFH,x
 bcs np1
 lda PFL,x
 cmp fb_
 lda PFH,x
 sbc fb_+1
 bcc np9
np1: inx
 bne nextpk
np9: rts
.macro GETPK dst             ; Gipfel X -> dst
 lda PFL,x
 sta dst
 lda PFH,x
 sta dst+1
 lda PLL,x
 sta dst+2
 lda PLH,x
 sta dst+3
.endmacro
.macro ADDK dst,src,k        ; dst = src + k (16 Bit)
 clc
 lda src
 adc #<(k)
 sta dst
 lda src+1
 adc #>(k)
 sta dst+1
.endmacro
.macro MAXW va,vb            ; va = max(va,vb), beide ohne Vorzeichen
 .local ok
 lda va
 cmp vb
 lda va+1
 sbc vb+1
 bcs ok
 lda vb
 sta va
 lda vb+1
 sta va+1
ok:
.endmacro
track1: lda #0
 sta vo
 ldy #7
: sta (ptr),y
 dey
 bpl :-
 sec                         ; dl = lmax - le
 lda lmax
 sbc le
 sta d0
 lda lmax+1
 sbc le+1
 sta d0+1
 bcs :+
 lda #0
 sta d0
 sta d0+1
: lsr
 bne tk1                     ; >= 512
 lda d0+1
 lsr
 lda d0
 ror
 cmp #213
 bcs tk1
 tax
 lda ltab,x
 ldy #7
 sta (ptr),y
tk1: lda npk
 bne tk2
 LDW f1_+2,0                 ; nichts gefunden: alte Lage
 ldx #1
: lda lastf1,x
 sta f1_,x
 lda lastf2,x
 sta f2_,x
 lda lastf3,x
 sta f3_,x
 dex
 bpl :-
 jmp tkout
tk2: LDW fa_,46               ; F1
 LDW fb_,256
 ldx #0
 jsr nextpk
 bcc :+
 lda lastf1
 sta f1_
 lda lastf1+1
 sta f1_+1
 LDW f1_+2,65536-106
 jmp tk4
: GETPK f1_
 lda f1_+1
 bne tk4
 lda f1_
 cmp #64
 bcs tk4
 inx                         ; Grundton statt Formant? dann den zweiten nehmen
 LDW fb_,230
 jsr nextpk
 bcs tk4
 sec                         ; Pegel zweiter > Pegel erster - 32?
 lda f1_+2
 sbc #32
 sta t0
 lda f1_+3
 sbc #0
 sta t1
 lda t0
 cmp PLL,x
 lda t1
 sbc PLH,x
 bpl tk4
 GETPK f1_
tk4: ADDK fa_,f1_,38          ; F2
 LDW fb_,691
 ldx #0
 jsr nextpk
 bcc tk5
 ADDK f2_,f1_,64
 MAXW f2_,lastf2
 ADDK f2_+2,f1_+2,65536-266
 jmp tk6
tk5: GETPK f2_
 inx
 LDW fb_,640
 jsr nextpk
 bcs tk6
 lda PLL,x                   ; zweiter mehr als 85 staerker?
 sec
 sbc #85
 sta t0
 lda PLH,x
 sbc #0
 sta t1
 sec
 lda f2_+2
 sbc t0
 lda f2_+3
 sbc t1
 bpl tk6
 GETPK f2_
tk6: ADDK fa_,f2_,51          ; F3
 LDW t0,435
 MAXW fa_,t0
 LDW fb_,973
 ldx #0
 jsr nextpk
 bcc :+
 ADDK f3_,f2_,77
 LDW t0,640
 MAXW f3_,t0
 ADDK f3_+2,f1_+2,65536-372
 jmp tk7
: GETPK f3_
tk7: lda pv                  ; stimmhaft?
 cmp #116
 bcc tk8
 lda zc
 cmp #56
 bcs tk8
 lda d0
 cmp #<361
 lda d0+1
 sbc #>361
 bcs tk8
 inc vo
 ldx #1
: lda f1_,x
 sta lastf1,x
 lda f2_,x
 sta lastf2,x
 lda f3_,x
 sta lastf3,x
 dex
 bpl :-
tk8: sec                     ; Pegel F2, F3 gegen F1
 lda f1_+2
 sbc f2_+2
 tax
 lda f1_+3
 sbc f2_+3
 jsr lev
 ldy #5
 sta (ptr),y
 sec
 lda f1_+2
 sbc f3_+2
 tax
 lda f1_+3
 sbc f3_+3
 jsr lev
 ldy #6
 sta (ptr),y
tkout: ldx f1_               ; Lagen auf die Einheiten der Sprachbilder: 4, 12, 16 Hz
 lda f1_+1
 ldy #250
 jsr scal8
 ldy #2
 sta (ptr),y
 ldx f2_
 lda f2_+1
 ldy #83
 jsr scal8
 ldy #3
 sta (ptr),y
 ldx f3_
 lda f3_+1
 ldy #63
 jsr scal8
 ldy #4
 sta (ptr),y
 lda vo
 beq tk9
 jmp tkpit
tk9: ldy #7                  ; stimmlos: Rauschen am staerksten Gipfel
 lda (ptr),y
 jeq tk99
 ldx npk
 jeq tk99
 ora #$70
 sta (ptr),y
 LDW hi_+2,$8000
 LDW hi_,768
 ldx #0
 LDW fa_,46
 LDW fb_,973
tk10: jsr nextpk
 bcs tk12
 stx t2
 lda PFL,x                   ; Pegel + DE (Stelle = f/8)
 sta t0
 lda PFH,x
 lsr
 ror t0
 lsr
 ror t0
 lsr
 ror t0
 ldy t0
 clc
 lda PLL,x
 adc de,y
 sta t0
 lda PLH,x
 adc #0
 sta t1
 sec
 lda hi_+2
 sbc t0
 lda hi_+3
 sbc t1
 bvc :+
 eor #$80
: bpl tk11
 lda PFL,x
 sta hi_
 lda PFH,x
 sta hi_+1
 lda t0
 sta hi_+2
 lda t1
 sta hi_+3
tk11: ldx t2
 inx
 bne tk10
tk12: ldy #20                ; Filterwert; sehr zischend: das Handy schneidet bei 4 kHz ab, also hoeher setzen
 lda zc
 cmp #81
 bcc :+
 lda hi_
 cmp #<718
 lda hi_+1
 sbc #>718
 bcc :+
 ldy #33
: ldx hi_
 lda hi_+1
 jsr scal8
 ldy #6
 sta (ptr),y
tk99: rts
; Tonhoehe: lag -> Halbton*256 aus Tafel mit Zwischenwert
tkpit: sec
 lda lag
 sbc #<280
 sta t0
 lda lag+1
 sbc #>280
 sta t1
 lda t0
 and #7
 sta t2
 lsr t1
 ror t0
 lsr t1
 ror t0
 lsr t1
 ror t0
 ldx t0
 sec
 lda pitl,x
 sbc pitl+1,x
 stx t3
 ldy t2
 jsr mul8
 sta t1
 txa
 ldy #3
: lsr t1
 ror
 dey
 bne :-
 sta t1
 ldx t3
 sec
 lda pitl,x
 sbc t1
 ldy #0
 sta (ptr),y
 lda pith,x
 sbc #0
 iny
 sta (ptr),y
 rts
; Pegelunterschied X/A (1/64 je Verdopplung) -> Byte
lev: cmp #$80
 bcs lev0
 lsr
 tay
 txa
 ror
 cpy #0
 bne lev1
 tax
 lda atab,x
 rts
lev0: lda #255
 rts
lev1: lda #0
 rts
; (X/A * Y) >> 8, hoechstens 255
scal8: sty t2
 pha
 txa
 jsr mul8
 sta t3
 pla
 ldy t2
 jsr mul8
 cmp #0
 bne :+
 txa
 clc
 adc t3
 bcc :++
: lda #255
: rts
; ================================================== ganze Aufnahme: k_alen Werte ab OFFO in Bank $20
analyze: jsr engstop
 jsr mulinit
 lda k_alen+2                ; Bilder = Laenge / 160
 sta fr_+2
 lda k_alen+1
 sta fr_+1
 lda k_alen
 sta fr_
 LDW an_n,0
az1: sec
 lda fr_
 sbc #160
 sta fr_
 lda fr_+1
 sbc #0
 sta fr_+1
 lda fr_+2
 sbc #0
 sta fr_+2
 bcc az2
 inc an_n
 bne :+
 inc an_n+1
: lda an_n
 cmp #<VMAX
 lda an_n+1
 sbc #>VMAX
 bcc az1
az2: lda #128                ; Stille davor und dahinter
 ldx #0
: sta YL,x
 inx
 bne :-
 LDW k_c,YL
 LDW k_n,256
 lda #$20
 sta k_r+2
 lda #0
 sta k_r
 sta k_r+1
 ldy #4
: tya
 pha
 jsr k_stash
 pla
 tay
 inc k_r+1
 dey
 bne :-
 clc
 lda k_alen
 sta k_r
 lda k_alen+1
 adc #>OFFO
 sta k_r+1
 lda k_alen+2
 adc #$20
 sta k_r+2
 jsr k_stash
 inc k_r+1
 bne :+
 inc k_r+2
: jsr k_stash
 LDW lmax,0                  ; 1. Durchgang: groesste Lautheit
 jsr srcstart
az3: jsr fetchraw
 jsr energy
 lda lmax
 cmp le
 lda lmax+1
 sbc le+1
 bcs :+
 lda le
 sta lmax
 lda le+1
 sta lmax+1
: jsr srcnext
 bcc az3
 LDW lastf1,128
 LDW lastf2,384
 LDW lastf3,640
 lda #0
 sta pvo
 sta nvk
 LDW ptr2,VOX
 lda #3
 sta phr
 lda an_n
 sta vn
 lda an_n+1
 sta vn+1
 jsr phlen
 jsr mapclear
 jsr srcstart                ; 2. Durchgang
az4: jsr fetchraw
 jsr frame
 lda ptr2
 sta ptr
 lda ptr2+1
 sta ptr+1
 jsr track1
 lda vo                      ; Einsatz einer Silbe: vier Bilder vorher beginnt der Mitlaut
 beq az5
 ldx pvo
 bne az5
 ldx nvk
 cpx #240
 bcs az5
 sec
 lda af
 sbc #4
 sta VMK,x
 lda af+1
 sbc #0
 sta VMK+1,x
 bcs :+
 lda #0
 sta VMK,x
 sta VMK+1,x
: lda #91                    ; Note als Silbentext
 sta VMK+2,x
 lda #0
 sta VMK+3,x
 txa
 clc
 adc #8
 sta nvk
az5: lda vo
 sta pvo
 ldx #7
az6: txa
 tay
 lda (ptr),y
 sta cf,x
 dex
 bpl az6
 jsr mapprog
 jsr listen
 jsr k_pump
 clc
 lda ptr2
 adc #8
 sta ptr2
 bcc :+
 inc ptr2+1
: jsr srcnext
 bcc az4
 ldx nvk
 lda #$ff
 sta VMK,x
 sta VMK+1,x
 jmp engstart
srcstart: LDW src,OFFO-84
 lda #$20
 sta src+2
 LDW af,0
 rts
srcnext: clc
 lda src
 adc #160
 sta src
 bcc :+
 inc src+1
 bne :+
 inc src+2
: inc af
 bne :+
 inc af+1
: lda af
 cmp an_n
 lda af+1
 sbc an_n+1
 rts
.segment "LOWBSS"
ptr2: .res 2
.segment "CODE"
