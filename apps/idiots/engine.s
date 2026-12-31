; Zeichenmaschine: Hintergrund aus dem REU zuruecklegen, Gesichter schieben und stanzen, Text
.segment "CODE"
RBL: .repeat 26,i
 .byte <(i*320)
.endrepeat
RBH: .repeat 26,i
 .byte >(i*320)
.endrepeat
RSL: .repeat 26,i
 .byte <(i*40)
.endrepeat
RSH: .repeat 26,i
 .byte >(i*40)
.endrepeat
; zehn Bilder entpacken: REU $020000 + Nummer * $4000, je 8000 Bitmap + 1000 Farben
unpack: lda #0
 sta t6
up1: ldx t6
 lda PICL,x
 clc
 adc #<over
 sta s0
 lda PICH,x
 adc #>over
 sta s0+1
 LDW d0,$a000
up2: ldy #0
 lda (s0),y
 inc s0
 bne :+
 inc s0+1
: tax
 bmi up4
 inx
up3: lda (s0),y
 sta (d0),y
 iny
 dex
 bne up3
 tya
 clc
 adc s0
 sta s0
 bcc up6
 inc s0+1
 bne up6
up4: and #$7f
 clc
 adc #3
 tax
 lda (s0),y
 sta t0
 iny
 lda (s0),y
 sta t1
 lda d0
 sec
 sbc t0
 sta q
 lda d0+1
 sbc t1
 sta q+1
 lda s0
 clc
 adc #2
 sta s0
 bcc :+
 inc s0+1
: ldy #0
: lda (q),y
 sta (d0),y
 iny
 dex
 bne :-
up6: tya
 clc
 adc d0
 sta d0
 bcc :+
 inc d0+1
: lda d0+1
 cmp #>($a000+9000)
 bne up2
 lda d0
 cmp #<($a000+9000)
 bne up2
 lda t6
 jsr picadr
 LDW k_c,$a000
 LDW k_n,9000
 jsr k_stash
 inc t6
 lda t6
 cmp #10
 jne up1
 rts
picadr: pha                  ; A Bild -> k_r
 and #3
 lsr
 ror
 ror
 sta k_r+1
 pla
 lsr
 lsr
 clc
 adc #2
 sta k_r+2
 lda #0
 sta k_r
 rts
; Bild A als Hintergrund: Farben ins RAM, beide Puffer ganz neu
setpic: sta mpic
 jsr picadr
 lda #<8000
 sta k_r
 lda k_r+1
 clc
 adc #>8000
 sta k_r+1
 LDW k_c,BGC
 LDW k_n,1000
 jsr k_fetch
 lda #1
 sta full
 sta full+1
 rts
; Bodenfarbe A ins Farb-RAM, Kopfzeile bleibt weiss
floor: ldx #0
: sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $db00,x
 inx
 bne :-
 ldx #39
 lda #1
: sta $d800,x
 dex
 bpl :-
 rts
; ------------------------------------------------------------ verdeckten Puffer aufraeumen
restore: ldx hb
 lda full,x
 beq rs2
 lda #0
 sta full,x
 sta dcn,x
 lda #1
 sta hudd,x
 lda mpic
 jsr picadr
 lda #0
 sta k_c
 lda bmh
 sta k_c+1
 LDW k_n,8000
 jsr k_fetch
 lda mpic
 jsr picadr
 lda #<8000
 sta k_r
 lda k_r+1
 clc
 adc #>8000
 sta k_r+1
 lda #0
 sta k_c
 lda sch
 sta k_c+1
 LDW k_n,1000
 jmp k_fetch
rs2: lda mpic
 jsr picadr
 ldx hb
 lda dcn,x
 sta t5
 lda #0
 sta dcn,x
 txa
 beq :+
 lda #24
: sta t4
rs3: lda t5
 bne :+
 rts
: ldx t4
 lda dr,x
 sta t0
 lda dh,x
 sta t1
rs4: ldx t0
 cpx #25
 jcs rs6
 ldy t4
 lda dc,y
 asl
 asl
 sta t2
 lda #0
 asl t2
 rol
 sta t3
 lda t2
 clc
 adc RBL,x
 sta $df02
 sta $df04
 lda t3
 adc RBH,x
 pha
 clc
 adc bmh
 sta $df03
 pla
 clc
 adc k_r+1
 sta $df05
 lda k_r+2
 sta $df06
 lda dw,y
 asl
 asl
 asl
 sta $df07
 lda #0
 rol
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 lda #$91
 sta $df01
 lda RSL,x                   ; Farben
 clc
 adc dc,y
 sta p
 sta q
 lda RSH,x
 adc #0
 pha
 adc sch
 sta p+1
 pla
 clc
 adc #>BGC
 sta q+1
 lda dw,y
 tay
 dey
: lda (q),y
 sta (p),y
 dey
 bpl :-
 inc t0
 dec t1
 jne rs4
rs6: inc t4
 dec t5
 jmp rs3
; Schmutz merken: Spalte t0, Zeile t1, Breite t2, Hoehe t3
dirty: ldx hb
 lda dcn,x
 cmp #24
 bcs di9
 inc dcn,x
 cpx #0
 beq :+
 clc
 adc #24
: tax
 lda t0
 sta dc,x
 lda t1
 sta dr,x
 lda t2
 sta dw,x
 lda t3
 sta dh,x
di9: rts
; ------------------------------------------------------------ Gesicht X zeichnen
drawface: stx fi
 lda rows_,x
 bne :+
 rts
: lda xm,x
 sta bx
 lsr
 lsr
 sta t0
 lda ym,x
 sta by
 lsr
 lsr
 lsr
 sta t1
 lda #6
 sta t2
 sta t3
 jsr dirty
 lda fi
 ora #>FACE
 sta df1+2
 sta df2+2
 sta df6+2
 lda #256-40
 sta df4+1
 sta df5+1
 lda fi
 clc
 adc #>FACE-1
 sta df4+2
 sta df5+2
 lda bx
 and #3
 bne dfs
 ldy #199
df6: lda FACE,y
 sta SBUF,y
 dey
 cpy #255
 bne df6
 ldy #239
 lda #0
: sta SBUF,y
 dey
 cpy #199
 bne :-
 beq dfb
dfs: clc
 adc #>SHT-1
 sta df1b+2
 sta df2b+2
 adc #3
 sta df4b+2
 sta df5b+2
 ldy #39
df1: ldx FACE,y
df1b: lda SHT,x
 sta SBUF,y
 dey
 bpl df1
 ldy #40
df2: ldx FACE,y
df2b: lda SHT,x
df4: ldx FACE-40,y
df4b: ora SHT+$300,x
 sta SBUF,y
 iny
 cpy #200
 bne df2
df5: ldx FACE-40,y
df5b: lda SHT+$300,x
 sta SBUF,y
 iny
 cpy #240
 bne df5
 beq dfb
dfb: lda bx                  ; stanzen
 and #3
 clc
 adc #>MSK
 sta dfm+2
 ldx t1
 lda bx
 and #$fc
 asl
 sta t4
 lda #0
 rol
 sta t5
 lda RBL,x
 clc
 adc t4
 sta d0
 lda RBH,x
 adc t5
 clc
 adc bmh
 sta d0+1
 lda #0
 sta t6
df7: lda d0
 sta p
 lda d0+1
 sta p+1
 ldx fi
 lda rows_,x
 sta t5
 lda by
 and #7
 tay
 ldx t6
df8: lda (p),y
dfm: and MSK,x
 ora SBUF,x
 sta (p),y
 inx
 iny
 cpy #8
 bne df9
 ldy #0
 lda p
 clc
 adc #<320
 sta p
 lda p+1
 adc #>320
 sta p+1
df9: dec t5
 bne df8
 lda d0
 clc
 adc #8
 sta d0
 bcc :+
 inc d0+1
: lda t6
 clc
 adc #40
 sta t6
 cmp #240
 bne df7
; Farben der bedeckten Zellen
 lda bx
 and #3
 tax
 lda dfx,x
 sta t4
 lda by
 and #7
 asl
 sta t5
 asl
 adc t5
 adc t4
 sta t4                      ; Zeile in TCOV
 ldx t1
 lda t0
 clc
 adc RSL,x
 sta p
 lda RSH,x
 adc sch
 sta p+1
 ldx fi
 lda rows_,x                 ; Zellzeilen
 clc
 adc #7
 sta t5
 lda by
 and #7
 clc
 adc t5
 lsr
 lsr
 lsr
 sta t5
 lda RAMP,x
 sta t6
dfc: ldx t4
 lda TCOV,x
 sta t3
 ldy #0
dfd: lsr t3
 bcc :+
 lda t6
 sta (p),y
: iny
 lda t3
 bne dfd
 inc t4
 lda p
 clc
 adc #40
 sta p
 bcc :+
 inc p+1
: dec t5
 bne dfc
 rts
dfx: .byte 0,48,96,144
; alle zeichnen, hinten zuerst
drawall:
 ldx #1
da1: lda ord,x
 sta t0
 tay
 lda ym,y
 sta t1
 stx t2
da2: dex
 bmi da3
 ldy ord,x
 lda t1
 cmp ym,y
 bcs da3
 tya
 sta ord+1,x
 jmp da2
da3: inx
 lda t0
 sta ord,x
 ldx t2
 inx
 cpx #16
 bne da1
 lda #0
 sta dn
da4: ldx dn
 lda ord,x
 tax
 lda st,x
 beq :+
 cmp #5
 beq :+
 jsr drawface
: inc dn
 lda dn
 cmp #16
 bne da4
 rts
; ------------------------------------------------------------ Text in den verdeckten Puffer
; tx: X Zeile, Y Spalte, k_s Text, tst Maske ($ff Stufe 3, $aa 2, $55 1), tcol Schirmbyte
txadr: stx trow
 sty tcl
 tya
 asl
 asl
 sta t0
 lda #0
 asl t0
 rol
 sta t1
 lda RBL,x
 clc
 adc t0
 sta p
 lda RBH,x
 adc t1
 clc
 adc bmh
 sta p+1
 lda RSL,x
 clc
 adc tcl
 sta d0
 lda RSH,x
 adc sch
 sta d0+1
 rts
glyph: sta q                 ; A Zeichen -> q
 lda #0
 asl q
 rol
 asl q
 rol
 asl q
 rol
 adc #$e0
 sta q+1
 rts
tx: jsr txadr
 lda #0
 sta lin
tx1: ldy lin
 lda (k_s),y
 bmi tx9
 jsr glyph
 ldy #7
: lda (q),y
 and tst
 sta (p),y
 dey
 bpl :-
 ldy lin
 lda tcol
 sta (d0),y
 lda p
 clc
 adc #8
 sta p
 bcc :+
 inc p+1
: inc lin
 bne tx1
tx9: rts
; doppelt gross, 2x2 Zellen je Zeichen
bigtx: jsr txadr
 lda #0
 sta lin
bt1: ldy lin
 lda (k_s),y
 bmi tx9
 jsr glyph
 lda p
 clc
 adc #<320
 sta s0
 lda p+1
 adc #>320
 sta s0+1
 ldx #0
bt2: stx t0                  ; Glyphenzeile
 txa
 and #3
 asl
 sta t1
 txa
 tay
 lda (q),y
 and tst
 sta t2
 lsr
 lsr
 lsr
 lsr
 tay
 lda dbl,y
 ldy t1
 cpx #4
 bcs :+
 sta (p),y
 iny
 sta (p),y
 bcc :++
: sta (s0),y
 iny
 sta (s0),y
: lda t2
 and #15
 tay
 lda dbl,y
 pha
 lda t1
 clc
 adc #8
 tay
 pla
 cpx #4
 bcs :+
 sta (p),y
 iny
 sta (p),y
 bcc :++
: sta (s0),y
 iny
 sta (s0),y
: inx
 cpx #8
 bne bt2
 lda lin
 asl
 tay
 lda tcol
 sta (d0),y
 iny
 sta (d0),y
 tya
 clc
 adc #39
 tay
 lda tcol
 sta (d0),y
 iny
 sta (d0),y
 lda p
 clc
 adc #16
 sta p
 bcc :+
 inc p+1
: inc lin
 jmp bt1
dbl: .byte $00,$05,$0a,$0f,$50,$55,$5a,$5f,$a0,$a5,$aa,$af,$f0,$f5,$fa,$ff
; Laenge von k_s -> A
tlen: ldy #0
: lda (k_s),y
 bmi :+
 iny
 bne :-
: tya
 rts
ctx: stx trow                ; mittig klein
 jsr tlen
 sta t0
 lda #41
 sec
 sbc t0
 lsr
 tay
 ldx trow
 jmp tx
cbig: stx trow               ; mittig gross
 jsr tlen
 sta t0
 lda #20
 sec
 sbc t0
 tay
 ldx trow
 jmp bigtx
; Kasten leeren: Spalte t0, Zeile t1, Breite t2, Hoehe t3; wird beim naechsten Mal zurueckgelegt
bar: jsr dirty
 lda t3
 sta t6
 ldx t1
ba1: stx t5
 ldy t0
 lda t2
 pha
 lda t0
 pha
 jsr txadr
 pla
 sta t0
 pla
 sta t2
 asl
 asl
 asl
 sta t4
 bcc :+                      ; mehr als 32 Zellen
 ldy #0
 tya
: bcc ba2
: sta (p),y
 iny
 bne :-
 inc p+1
ba2: ldy t4
 beq ba3
 lda #0
: dey
 sta (p),y
 bne :-
ba3: ldx t5
 inx
 dec t6
 bne ba1
 rts
clearall: lda #0             ; ganzer verdeckter Puffer schwarz
 sta p
 lda bmh
 sta p+1
 ldx #32
 lda #0
 tay
: sta (p),y
 iny
 bne :-
 inc p+1
 dex
 bne :-
 lda sch
 sta p+1
 ldx #3
 lda #$bf
: sta (p),y
 iny
 bne :-
 inc p+1
 dex
 bne :-
: sta (p),y
 iny
 cpy #$e8
 bne :-
 rts
; verdeckten Puffer als Arbeitsbild nehmen
commit: lda #WORK
 jsr picadr
 lda #0
 sta k_c
 lda bmh
 sta k_c+1
 LDW k_n,8000
 jsr k_stash
 lda #WORK
 jsr picadr
 lda #<8000
 sta k_r
 lda k_r+1
 clc
 adc #>8000
 sta k_r+1
 lda #0
 sta k_c
 lda sch
 sta k_c+1
 LDW k_n,1000
 jsr k_stash
 lda #WORK
 jmp setpic
