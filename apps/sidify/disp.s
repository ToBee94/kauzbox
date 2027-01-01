; Bild: mehrfarbiges Bitmap $A000, Schirm $8000. Zeile 0 Titel, 1-19 Spektrum (50 Halbtoene zu 3 Punkten), 20 Schlagzeug, 21-24 Anzeige
ROWS=20                      ; geschobene Zeilen 1..20
.segment "LOWBSS"
sub: .res 1                  ; 0-3: Punktspalte im Zeichen
colb: .res 160               ; Farbwert 0-3 je Bildzeile
plev: .res 6
pnot: .res 6
secs: .res 1
ownr: .res 1
blnk: .res 1
prow: .res 1
.segment "CODE"
; Farben je Zeile: (dunkel<<4)|hell
rowc: .byte $10,$6e,$6e,$6e,$6e,$6e,$6e,$6e,$6e,$4e,$4a,$4a,$4a,$2a,$2a,$28,$98,$98,$98,$98,$bc,$bc,$bc,$bc,$bc
vcol: .byte 10,7,13,5,3,1    ; Bass, Melodie, Akkord oben/unten/Mitte, Schlagzeug
; ---- waehrend der Vorbereitung: Textbild
prepscreen: ldx #6            ; ein Kreuz fuer Cis und Co.
: lda kreuz,x
 sta $e018,x
 dex
 bpl :-
 lda #0
 sta k_col
 jsr k_cls
 ldx #0
: lda gageyes,x
 sta $c000,x
 inx
 bne :-
 lda #0
 sta $cff8
 sta $cff9
 sta $d010
 sta $d025
 lda #1
 sta $d026
 lda #7
 sta $d027
 sta $d028
 lda #3
 sta $d01c
 sta $d017
 sta $d01d
 lda #<132
 sta $d000
 lda #180
 sta $d002
 lda #58
 sta $d001
 sta $d003
 lda #3
 sta $d015
 lda #$1b
 sta $d011
 PRINT 8,11,7,tp1
 PRINT 10,2,15,tp2
 PRINT 11,2,12,tp3
 PRINT 14,2,7,tb0
 PRINT 16,2,10,tb1
 PRINT 18,2,13,tb2
 PRINT 20,2,1,tb3
 rts
kreuz: .byte 0,$cc,$fc,$cc,$fc,$cc,0
tp1: .byte "TON AB, EULE L[UFT",$ff
tp2: .byte "DIE NACHTSCHICHT SPIELT DIE DEMO EIN",$ff
tp3: .byte "8 KHZ, MONO, EIN MIKROFON, KEIN GELD",$ff
tb0: .byte "ELSE EULE    MELODIE",$ff
tb1: .byte "KURT KAUZ    BASS",$ff
tb2: .byte "DREI SPATZEN AKKORDE",$ff
tb3: .byte "HERR SPECHT  TROMMEL",$ff
bdr: .byte 14,16,18,20
bdv: .byte 0,1,2
bdc: .byte 7,10,13,1
bdd: .byte 0,56,40,14
prepbar: ldx #7              ; A = Schritt: Fortschritt in Zeile 23, Ausschlag je Musiker
 stx k_col
 lsr
 lsr
 lsr
 clc
 adc #4
 tay
 ldx #23
 lda ystep
 and #7
 clc
 adc #104
 jsr k_putc
 ldy ystep
 ldx sdru,y
 lda bdd,x
 sta t3
 lda #0
 cpx #2
 bne :+
 lda #3
: sta $cff8
 sta $cff9
 ldx #3
pb1: stx t4
 lda t3
 cpx #3
 beq :+
 lda yeh,x
 cpx #2
 bne :+
 asl
: lsr
 lsr
 sta t2                      ; 0-15
 lda bdc,x
 sta k_col
 ldy #24
pb2: lda #0
 dec t2
 bmi :+
 lda #107
: sty t1
 ldx t4
 pha
 lda bdr,x
 tax
 pla
 jsr k_putc
 ldy t1
 iny
 cpy #38
 bne pb2
 ldx t4
 dex
 bpl pb1
 rts
prepprog: lda gfxon          ; Halbieren: vier Viertel in Zeile 23
 bne pp9
 lda pblk+1
 asl
 asl
 asl
 sta t0
 lda pblk
 lsr
 lsr
 lsr
 lsr
 lsr
 ora t0
 and #63
 lsr
 lsr
 lsr
 eor #7
 sta t0
 lda pstg
 asl
 asl
 asl
 adc t0
 adc #4
 tay
 ldx #23
 lda #14
 sta k_col
 lda #111
 jmp k_putc
pp9: rts
; ------------------------------------------------ Aufbau
dispinit: inc gfxon
 lda #$0b
 sta $d011
 lda #0
 sta ptr
 lda #>BMP
 sta ptr+1
 ldx #32
 lda #0
 tay
: sta (ptr),y
 iny
 bne :-
 inc ptr+1
 dex
 bne :-
 ldx #0                      ; Farben je Zeile
 lda #<SCR2
 sta ptr
 lda #>SCR2
 sta ptr+1
di1: lda rowc,x
 ldy #39
: sta (ptr),y
 dey
 bpl :-
 clc
 lda ptr
 adc #40
 sta ptr
 bcc :+
 inc ptr+1
: inx
 cpx #25
 bne di1
 ldx #0
 lda #0
: sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 sta CSH,x
 sta CSH+$100,x
 sta CSH+$200,x
 sta CSH+$220,x
 inx
 bne :-
 ldx #63
: lda sprh,x
 sta SPRD,x
 dex
 bpl :-
 ldx #0
: lda gageyes,x
 sta SPRD+$40,x
 inx
 bne :-
 lda #>BMP
 sta k_bmp
 sei
 lda #$c5                    ; Bank 2
 sta $dd00
 lda #$08                    ; Schirm $8000, Bitmap $A000
 sta $d018
 lda #$10
 sta $d016
 sta xs16
 lda #$3b
 sta $d011
 cli
 ldx #5
: lda #<((SPRD-SCR2)/64)
 sta SCR2+$3f8,x
 lda vcol,x
 sta $d027,x
 lda #0
 sta sprx,x
 dex
 bpl :-
 lda #0
 sta $d017
 sta $d01d
 lda #7
 sta $d02d
 sta $d02e
 lda #0
 sta $d025
 lda #1
 sta $d026
 lda #$c0
 sta $d01c
 lda #<152
 sta $d00c
 lda #<172
 sta $d00e
 lda #219
 sta $d00d
 sta $d00f
 lda #$00
 sta $d010
 lda #$c0
 sta $d015
 jmp labels
.segment "LOWBSS"
sprx: .res 6
.segment "CODE"
sprh: .byte %00111100,0,0,%01111110,0,0,%11111111,0,0,%11111111,0,0,%11111111,0,0,%01111110,0,0,%00111100,0,0
 .res 43,0
; ------------------------------------------------ Schieben: je Bild 2 Punkte, alle 4 Bilder ein Zeichen
.macro ROWADR r
 .addr BMP+320*(r)
.endmacro
scroll: lda playing
 bne :+
 rts
: ldx sub
 inx
 cpx #4
 bcc :+
 ldx #0
: stx sub
 lda xstab,x
 sta xs16
 cpx #0
 jne sc5
 ldx #0
sc1: .repeat ROWS,r
 lda BMP+320*(r+1)+8,x
 sta BMP+320*(r+1),x
 .endrepeat
 inx
 beq :+
 jmp sc1
: ldx #0
sc2: .repeat ROWS,r
 lda BMP+320*(r+1)+264,x
 sta BMP+320*(r+1)+256,x
 .endrepeat
 inx
 cpx #56
 beq :+
 jmp sc2
: ldx #7
 lda #0
: .repeat ROWS,r
 sta BMP+320*(r+1)+312,x
 .endrepeat
 dex
 bmi :+
 jmp :-
: ldx #0
sc3: .repeat ROWS,r
 lda CSH+40*r+1,x
 sta CSH+40*r,x
 sta $d828+40*r,x
 .endrepeat
 inx
 cpx #39
 beq :+
 jmp sc3
: lda #0
 .repeat ROWS,r
 sta CSH+40*r+39
 .endrepeat
 .repeat ROWS,r
 sta $d828+40*r+39
 .endrepeat
sc5: jsr column
 jmp blit
xstab: .byte $16,$14,$12,$10
; ---- neue Spalte: Helligkeit aus dem verzoegerten Spektrum, darueber die Stimmen
column: lda tf
 sec
 sbc #LDEL
 jsr lqad2
 lda ref
 sec
 sbc #66
 sta t1
 ldx #151                    ; unterste Zeile = Halbton 0
 ldy #0
cl1: lda (ptr),y
 sec
 sbc t1
 bcs :+
 lda #0
: cmp #72
 bcc :+
 lda #71
: lsr
 lsr
 lsr
 sta t0
 stx t2
 ldx t0
 lda lvb,x
 pha
 lda lva,x
 ldx t2
 sta colb,x
 sta colb-2,x
 pla
 sta colb-1,x
 dex
 dex
 dex
 iny
 cpy #50
 bne cl1
 lda #0
 sta colb
 sta colb+1
 ldx #7                      ; Schlagzeugspur
: sta colb+152,x
 dex
 bpl :-
 ldx dnew
 beq cl3
 ldy dht-1,x
 lda #3
: sta colb+152,y
 iny
 cpy #8
 bne :-
 lda #1
 sta CSH+40*19+39
 sta $d828+40*19+39
cl3: ldx #5
 stx t3
cl4: ldy vord,x
 lda vn,y
 beq cl5
 cpy #5
 beq cl5
 sec
 sbc #33
 bcc cl5
 cmp #50
 bcs cl5
 sta t0                      ; Zeile 150-3s
 asl
 adc t0
 sta t0
 lda #150
 sec
 sbc t0
 tax
 lda #3
 sta colb-1,x
 sta colb,x
 sta colb+1,x
 lda vcol,y
 pha
 stx t2
 dex
 txa
 lsr
 lsr
 lsr
 tay
 pla
 pha
 jsr cellcol
 ldx t2
 inx
 txa
 lsr
 lsr
 lsr
 tay
 pla
 jsr cellcol
cl5: dec t3
 ldx t3
 bmi :+
 jmp cl4
: rts
vord: .byte 1,0,2,4,3,5      ; zuletzt gezeichnet = vorn
dht: .byte 0,2,5
lva: .byte 0,0,0,0,1,1,1,2,2 ; Rand und Mitte je Helligkeit
lvb: .byte 0,0,1,1,1,2,2,2,2
shp0: .byte 0,$40,$80,$c0,0,$10,$20,$30,0,4,8,12,0,1,2,3
cellcol: pha                 ; Farbe A in Zeile Y (0-19), rechte Spalte
 lda cshl,y
 sta pt2
 lda cshh,y
 sta pt2+1
 lda #0
 sta pt2                     ; Zeiger zerlegt: Seite + Y
 lda cshl,y
 tay
 pla
 pha
 sta (pt2),y
 lda pt2+1
 clc
 adc #>($d828-CSH)
 sta pt2+1
 tya
 clc
 adc #<($d828-CSH)
 bcc :+
 inc pt2+1
: tay
 pla
 sta (pt2),y
 rts
cshl: .repeat ROWS,r
 .byte <(CSH+40*r+39)
 .endrepeat
cshh: .repeat ROWS,r
 .byte >(CSH+40*r+39)
 .endrepeat
blit: lda sub
 asl
 asl
 clc
 adc #<shp0
 sta ptr
 lda #>shp0
 adc #0
 sta ptr+1
 ldx #7
bl1: .repeat ROWS,r
 ldy colb+8*r,x
 lda (ptr),y
 ora BMP+320*(r+1)+312,x
 sta BMP+320*(r+1)+312,x
 .endrepeat
 dex
 bmi :+
 jmp bl1
: rts
; ---- Marken am rechten Rand rasten auf die Toene ein, Augen zwinkern mit der Snare
heads: ldx #4
 lda #$c0
 sta t0
hd1: txa
 asl
 tay
 lda #<322
 sta $d000,y
 lda vn,x
 beq hd3
 sec
 sbc #33
 bcs :+
 lda #0
: cmp #49
 bcc :+
 lda #49
: sta t1
 asl
 adc t1
 sta t1
 lda #205
 sec
 sbc t1
 sta t1
 sec                         ; weich hingleiten
 sbc sprx,x
 beq hd2
 bcs :+
 sec
 ror
 jmp :++
: lsr
 adc #0
: clc
 adc sprx,x
 sta sprx,x
hd2: lda sprx,x
 sta $d001,y
 lda hbit,x
 ora t0
 sta t0
hd3: dex
 bpl hd1
 lda t0
 sta $d015
 lda #$1f
 sta $d010
 lda dnew
 cmp #1
 bne :+
 lda #5
 sta blnk
: lda blnk
 beq :+
 dec blnk
: tax
 lda blkt,x
 sta SCR2+$3fe
 sta SCR2+$3ff
 rts
blkt: .byte 17,18,19,20,19,18
hbit: .byte 1,2,4,8,16
; ------------------------------------------------ Texte
; X Zeile, Y Spalte, k_s Text, k_col Farbe: Bitmap und Farbe
btext: stx t2
 sty t3
 jsr k_bmprint
 ldx t2
 ldy t3
 lda k_scrp
 pha
 lda #$d8
 sta k_scrp
 jsr k_at
 pla
 sta k_scrp
 ldy #0
: lda (k_s),y
 bmi :+
 lda k_col
 sta (k_d),y
 iny
 bne :-
: rts
.macro BT row,col,colour,adr
 lda #colour
 sta k_col
 LDW k_s,adr
 ldx #row
 ldy #col
 jsr btext
.endmacro
labels: ldx #5
: lda #$ff
 sta plev,x
 sta pnot,x
 dex
 bpl :-
 sta secs
 lda #1
 sta hdrdirty
 BT 21,1,10,lb0
 BT 22,1,7,lb1
 BT 23,1,13,lb2
 BT 21,23,5,lb3
 BT 22,23,3,lb4
 BT 23,23,1,lb5
 rts
lb0: .byte "BASS",$ff
lb1: .byte "MELODIE",$ff
lb2: .byte "AKKORD",$ff
lb3: .byte "AKKORD",$ff
lb4: .byte "AKKORD",$ff
lb5: .byte "TROMMEL",$ff
prw: .byte 21,22,23,21,22,23
pcl: .byte 9,9,9,31,31,31
.segment "LOWBSS"
buf: .res 24
.segment "CODE"
panel: ldx #5
pa1: stx prow
 lda vl,x
 lsr
 cpx #5
 bne :+
 lda vl,x
 beq :+
 dec vl,x
 lsr
: cmp plev,x
 bne pa2
 lda vn,x
 cmp pnot,x
 beq pa9
pa2: lda vl,x
 lsr
 sta plev,x
 lda vn,x
 sta pnot,x
 jsr notename
 ldx prow
 lda plev,x                  ; Balken: 4 Zeichen zu 2 Stufen
 sta t0
 ldy #3
: lda t0
 cmp #2
 bcc :+
 lda #2
: sta t1
 lda t0
 sec
 sbc t1
 sta t0
 ldx t1
 lda barc,x
 sta buf,y
 iny
 cpy #7
 bne :--
 lda #$ff
 sta buf+7
 ldx prow
 lda vcol,x
 sta k_col
 LDW k_s,buf
 ldy pcl,x
 lda prw,x
 tax
 jsr btext
pa9: ldx prow
 dex
 bpl pa1
 lda tf
 and #15
 bne :+
 jsr clock
: lda hdrdirty
 ora conn
 bne :+
 rts
: lda #0
 sta hdrdirty
 BT 0,1,7,title
 ldx #14
 LDW k_s,tsid
 ldy sids
 cpy #2
 beq :+
 LDW k_s,tsi1
: lda mode
 beq :++
 ldx #10
 cmp #1
 bne :+
 LDW k_s,torg
 jmp :++
: ldx #13
 LDW k_s,tges
: stx k_col
 ldx #0
 ldy #24
 jsr btext
 ldx cc                      ; Akkordname
 lda pc12,x
 asl
 tay
 lda nam,y
 sta buf
 lda nam+1,y
 sta buf+1
 cpx #12
 lda #' '
 bcc :+
 lda #'M'
: ldy buf+1
 bne :+
 sta buf+1
 lda #0
: sta buf+2
 lda #$ff
 sta buf+3
 BT 24,1,15,ta0
 BT 24,8,1,buf
 lda #0
 sta buf
 sta buf+1
 lda inst
 asl
 asl
 asl
 clc
 adc #<tins
 sta k_s
 lda #>tins
 adc #0
 sta k_s+1
 lda #3
 sta k_col
 ldx #24
 ldy #14
 jsr btext
 lda trans                   ; Tonart
 ldy #'+'
 sec
 sbc #12
 bcs :+
 eor #$ff
 adc #1
 ldy #'-'
: sty buf
 cmp #10
 lda #'0'
 bcc :+
 lda #'1'
: sta buf+1
 lda trans
 sec
 sbc #12
 bcs :+
 eor #$ff
 adc #1
: cmp #10
 bcc :+
 sbc #10
: clc
 adc #'0'
 sta buf+2
 lda #$ff
 sta buf+3
 BT 24,23,12,tt0
 BT 24,27,1,buf
 LDW k_s,tl0
 lda loopf
 beq :+
 LDW k_s,tl1
: lda #12
 sta k_col
 ldx #24
 ldy #31
 jmp btext
tsid: .byte "2 X SID ",$ff
tsi1: .byte "1 X SID ",$ff
torg: .byte "ORIGINAL",$ff
tges: .byte "SID+SANG",$ff
ta0: .byte "AKKORD",$ff
tt0: .byte "TON",$ff
tl0: .byte "EINMAL ",$ff
tl1: .byte "ENDLOS ",$ff
tins: .byte "KLASSIK",$ff,"ORGEL  ",$ff,"CHIP   ",$ff,"NEBEL  ",$ff
barc: .byte 0,107,111
nam: .byte "C ","C#","D ","D#","E ","F ","F#","G ","G#","A ","A#","H "
drn: .byte "BUM","ZAK","TSS"
notename: ldx prow
 cpx #5
 bne nn1
 lda vn,x
 beq nn0
 sta t0
 asl
 adc t0
 tax
 lda drn-3,x
 sta buf
 lda drn-2,x
 sta buf+1
 lda drn-1,x
 sta buf+2
 rts
nn0: lda #0
 sta buf
 sta buf+1
 sta buf+2
 rts
nn1: lda vn,x
 beq nn0
 clc
 adc trans
 sec
 sbc #12
 tax
 lda pc12,x
 asl
 tay
 lda nam,y
 sta buf
 lda nam+1,y
 sta buf+1
 txa
 ldy #$ff
: iny
 sec
 sbc #12
 bcs :-
 tya
 clc
 adc #'0'-1
 ldy buf+1
 bne :+
 sta buf+1
 lda #0
: sta buf+2
 rts
; Uhr: pos/8000
clock: lda pos+2
 bmi ck9
 sta s1+2
 lda pos
 sta s1
 lda pos+1
 sta s1+1
 ldx #6
: lsr s1+2
 ror s1+1
 ror s1
 dex
 bne :-
 ldx #0
: lda s1
 sec
 sbc #125
 tay
 lda s1+1
 sbc #0
 bcc :+
 sta s1+1
 sty s1
 inx
 bne :-
: cpx secs
 beq ck9
 stx secs
 txa
 ldy #'0'
 cmp #60
 bcc :+
 sbc #60
 ldy #'1'
: sty buf
 ldy #':'
 sty buf+1
 ldy #'0'-1
: iny
 sec
 sbc #10
 bcs :-
 adc #10+'0'
 sta buf+3
 sty buf+2
 lda #$ff
 sta buf+4
 BT 0,34,15,buf
ck9: rts
gageyes: .incbin "../../gfx/eyes.bin"
