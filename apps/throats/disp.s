; Bild: Zeile 0-12 zwei Eulen (Bitmap), Schnaebel und Augen als Sprites, dazwischen die Silbe in doppelter Groesse,
; Zeile 13 Namen und Noten, 14-21 Landkarte der Formanten des ganzen Textes mit Abspielstrich, 22-24 Bedienung
MR=14                        ; erste Zeile der Landkarte
MW=148                       ; Breite in Punkten
.segment "LOWBSS"
mx: .res 1
mpv: .res 1
mpp: .res 1                  ; zuletzt gezeichnete Spalte + 1
macc: .res 2
mou: .res 2                  ; Schnabeloeffnung, gleitend
moz: .res 2
moy: .res 2
blk: .res 1
lookt: .res 1
look: .res 1
pold: .res 8                 ; zuletzt angezeigte Werte
nold: .res 2
buf: .res 24
titl: .res 16
lisn: .res 1
.segment "CODE"
.macro BT row,col,colour,adr
 lda #colour
 sta k_col
 LDW k_s,adr
 ldx #row
 ldy #col
 jsr btext
.endmacro
btext: stx t2                ; X Zeile, Y Spalte, k_s Text, k_col Farbe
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
dispinit: lda #$0b
 sta $d011
 ldx #6                      ; ein Kreuz fuer Cis und Co.
: lda kreuz,x
 sta $e018,x
 dex
 bpl :-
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
 LDW ptr,BILD                ; 4160 Byte Eulen
 LDW pt2,BMP
 ldx #17
: lda (ptr),y
 sta (pt2),y
 iny
 bne :-
 inc ptr+1
 inc pt2+1
 dex
 bne :-
 ldx #0                      ; hinter dem Bild (4160-4351) wieder leeren
 txa
: sta BMP+4160,x
 inx
 cpx #192
 bne :-
 ldx #0
: lda FARBE,x
 sta SCR2,x
 lda FARBE+$100,x
 sta SCR2+$100,x
 lda FARBE+520,x
 sta $d800,x
 lda FARBE+520+$100,x
 sta $d900,x
 lda SPR,x
 sta SPRD,x
 lda SPR+$100,x
 sta SPRD+$100,x
 lda SPR+$200,x
 sta SPRD+$200,x
 lda SPR+$300,x
 sta SPRD+$300,x
 lda SPR+$3c0,x
 sta SPRD+$3c0,x
 inx
 bne :-
 ldx #7
: lda FARBE+512,x
 sta SCR2+512,x
 lda FARBE+1032,x
 sta $d800+512,x
 dex
 bpl :-
 ldx #0
: lda #$73                   ; Zeile 13 bis 24
 sta SCR2+520,x
 sta SCR2+520+224,x
 lda #10
 sta $d800+520,x
 sta $d800+520+224,x
 inx
 bne :-
 ldx #39
: lda #$55
 sta SCR2+40*(MR+7),x
 dex
 bpl :-
 lda #>BMP
 sta k_bmp
 ldx #62                     ; Abspielstrich
 lda #0
: sta SPRD+19*64,x
 dex
 bpl :-
 ldx #60
 lda #$80
: sta SPRD+19*64,x
 dex
 dex
 dex
 bpl :-
 sei
 lda #$c5                    ; Bank 2, Schirm $8000, Bitmap $A000
 sta $dd00
 lda #$08
 sta $d018
 lda #$18
 sta $d016
 lda #$3b
 sta $d011
 cli
 ldx #7
: lda spc,x
 sta $d027,x
 txa
 asl
 tay
 lda spx,x
 sta $d000,y
 lda spy,x
 sta $d001,y
 lda spp,x
 sta SCR2+$3f8,x
 dex
 bpl :-
 lda #%00110010
 sta $d010
 lda #%11000011
 sta $d017
 lda #%00000011
 sta $d01d
 sta $d01c
 lda #2
 sta $d025
 lda #10
 sta $d026
 lda #0
 sta $d01b
 lda #$ff
 sta $d015
 ldx #7
 lda #$ff
: sta pold,x
 dex
 bpl :-
 sta nold
 sta nold+1
 BT 13,4,8,tn1
 BT 13,25,14,tn2
 BT 15,0,11,tk3
 BT 17,0,11,tk2_
 BT 19,0,11,tk1_
 BT 21,0,5,tk0
 BT 7,14,12,tj1
 BT 8,14,12,tj2
 BT 22,1,11,tl1
 BT 22,11,11,tl2
 BT 22,21,11,tl3
 BT 22,31,11,tl4
 BT 24,1,11,tl5
 BT 24,10,11,tl6
 rts
kreuz: .byte 0,$cc,$fc,$cc,$fc,$cc,0
spc: .byte 8,8,0,0,0,0,1,1
spx: .byte 58,<262,52,88,<256,<292,0,0
spy: .byte 97,97,80,80,80,80,162,184
spp: .byte 16,16,31,31,31,31,35,35
tn1: .byte "HERR KAUZ",$ff
tn2: .byte "FRAU EULE",$ff
tk3: .byte "3K",$ff
tk2_: .byte "2K",$ff
tk1_: .byte "1K",$ff
tk0: .byte "DB",$ff
tj1: .byte "KEIN SAMPLE.",$ff
tj2: .byte "NUR SCHNABEL",$ff
tl1: .byte "F1 TEXT",$ff
tl2: .byte "F3 ART",$ff
tl3: .byte "F5 ZWEITE",$ff
tl4: .byte "F7 VIB",$ff
tl5: .byte "TON",$ff
tl6: .byte "TEMPO",$ff
; ------------------------------------------------ Landkarte
mapclear: ldx #0
 txa
: .repeat 8,r
 sta BMP+320*(MR+r)+16,x
 sta BMP+320*(MR+r)+16+40,x
 .endrepeat
 inx
 bne :-
 sta mpp
 lda #$ff
 sta mapd
 rts
drawmap: jsr mapclear
 lda phr
 sta mapd
 tax
 lda phbl,x
 sta pt2
 lda phbh,x
 sta pt2+1
 lda #0
 sta mx
 sta macc
 sta macc+1
dm1: ldy #7
: lda (pt2),y
 sta cf,y
 dey
 bpl :-
 jsr mapcol
 clc
 lda macc
 adc fend
 sta macc
 lda macc+1
 adc fend+1
 sta macc+1
dm2: sec
 lda macc
 sbc #MW
 tay
 lda macc+1
 sbc #0
 bcc dm3
 sta macc+1
 sty macc
 clc
 lda pt2
 adc #8
 sta pt2
 bcc dm2
 inc pt2+1
 bne dm2
dm3: inc mx
 lda mx
 cmp #MW
 bne dm1
 rts
; Spalte mx aus dem Sprachbild cf
mapcol: lda cf+7
 and #15
 bne :+
 rts
: sta t4
 asl                         ; Lautstaerke unten: bis 8 Linien
 clc
 adc #1
 lsr
 lsr
 clc
 adc #1
 cmp #7
 bcc :+
 lda #6
: sta t5
 lda #1
 sta mpv
 lda #61
: pha
 jsr plot
 pla
 sec
 sbc #1
 dec t5
 bne :-
 lda cf+1
 beq mc3
 lda #3                      ; F3, F2, F1 zu je zwei Linien
 sta mpv
 lda cf+6
 cmp #3
 bcc :+
 lda cf+7
 and #$f0
 bne :+
 lda cf+4
 lsr
 lsr
 jsr mline
: dec mpv
 lda cf+5
 cmp #3
 bcc :+
 lda cf+3                    ; *3/16
 lsr
 lsr
 lsr
 sta t0
 lsr
 clc
 adc t0
 jsr mline
: dec mpv
 lda cf+2
 lsr
 lsr
 lsr
 lsr
 jsr mline
mc3: lda cf+7                ; Rauschen: gestreute Punkte um die Filtermitte
 and #$f0
 beq mc9
 lsr
 lsr
 lsr
 lsr
 sta t5
 lda #3
 sta mpv
 lda cf+6
 lsr
 sta t0
 lsr
 clc
 adc t0
 cmp #48
 bcc :+
 lda #48
: sta t3
mc4: jsr k_rnd
 and #15
 sec
 sbc #8
 clc
 adc t3
 cmp #56
 bcs :+
 eor #$ff
 sec
 adc #55
 jsr plot
: dec t5
 bpl mc4
mc9: rts
mline: cmp #55
 bcc :+
 lda #54
: eor #$ff
 sec
 adc #55
 pha
 jsr plot
 pla
 sec
 sbc #1
; Punkt mpv in Spalte mx, Linie A (0-63)
plot: and #63
 pha
 lsr
 lsr
 lsr
 tay
 lda mx
 and #$fc
 asl
 ldx #0
 bcc :+
 inx
: clc
 adc mrl,y
 sta ptr
 txa
 adc mrh,y
 sta ptr+1
 pla
 and #7
 tay
 lda mx
 and #3
 tax
 lda (ptr),y
 and mpm,x
 sta t0
 lda mpv
 asl
 asl
 stx t1
 ora t1
 tax
 lda mpt,x
 ora t0
 sta (ptr),y
 rts
mrl: .repeat 8,r
 .byte <(BMP+320*(MR+r)+16)
 .endrepeat
mrh: .repeat 8,r
 .byte >(BMP+320*(MR+r)+16)
 .endrepeat
mpm: .byte $3f,$cf,$f3,$fc
mpt: .byte 0,0,0,0,$40,$10,4,1,$80,$20,8,2,$c0,$30,12,3
; (pt2 = Bildnummer) * 148 / fend -> A
topx: lda #0
 sta fr_+2
 lda pt2
 ldy #MW
 jsr mul8
 stx fr_
 sta fr_+1
 lda pt2+1
 ldy #MW
 jsr mul8
 txa
 clc
 adc fr_+1
 sta fr_+1
 bcc :+
 inc fr_+2
: ldx #0
: sec
 lda fr_
 sbc fend
 sta fr_
 lda fr_+1
 sbc fend+1
 sta fr_+1
 lda fr_+2
 sbc #0
 sta fr_+2
 bcc :+
 inx
 cpx #MW-1
 bcc :-
: txa
 rts
; waehrend der Analyse: bis zur aktuellen Stelle zeichnen
mapprog: lda af
 sta pt2
 lda af+1
 sta pt2+1
 jsr topx
 sta t2
: lda mpp
 cmp t2
 beq :+
 bcs mp9
: sta mx
 lda t2
 pha
 jsr mapcol
 pla
 sta t2
 inc mpp
 bne :--
mp9: rts
; Strich auf Spalte A
strich: asl
 ldx #0
 bcc :+
 inx
: clc
 adc #40
 bcc :+
 inx
: sta $d00c
 sta $d00e
 lda $d010
 and #$3f
 cpx #0
 beq :+
 ora #$c0
: sta $d010
 rts
; ------------------------------------------------ Gesichter
faces: lda fpos+1
 sta pt2
 lda fpos+2
 sta pt2+1
 jsr topx
 jsr strich
 ldx #0
 lda vlev
 ldy playing
 bne :+
 lda #0
: sta t4
 jsr schnab
 ldx #1
 lda zw
 beq :+
 lda t4
: jsr schnab
 dec lookt                   ; Augen
 bne fc3
 jsr k_rnd
 and #63
 ora #32
 sta lookt
 jsr k_rnd
 and #7
 tax
 lda lktb,x
 sta look
fc3: inc blk
 lda playing
 beq :+
 lda #3                      ; beim Singen sehen sie sich an
 bne :++
: lda look
: tax
 lda lkl,x
 sta SCR2+$3fa
 sta SCR2+$3fb
 lda lkr,x
 sta SCR2+$3fc
 sta SCR2+$3fd
 lda #0
 ldx #9
 ldy blk
 cpy #250
 bcs fc5
 ldx #0
 cpy #100
 bcc fc4
 cpy #106
 bcs fc4
 ldx #11                     ; Blinzeln, versetzt
fc4: stx $d02b
 stx $d02c
 lda #34
 cpx #0
 beq :+
 sta SCR2+$3fc
 sta SCR2+$3fd
: ldx #0
fc5: stx $d029
 stx $d02a
 cpx #0
 beq :+
 lda #34
 sta SCR2+$3fa
 sta SCR2+$3fb
: rts
lktb: .byte 0,0,1,2,4,0,1,2
lkl: .byte 31,32,33,33,31    ; geradeaus, links, rechts, zueinander, schielen
lkr: .byte 31,32,33,32,32
; Schnabel der Eule X, A = Lautstaerke
schnab: jsr schnabn
 sta SCR2+$3f8,x
 rts
schnabn: ldy #0
 cmp #0
 beq sc_4
 iny
 lda cf+1
 beq sc_4
 lda cf+2                    ; F1 = Oeffnung
 cmp #78
 bcc sc_4
 iny
 cmp #108
 bcc sc_4
 iny
 cmp #150
 bcc sc_4
 iny
sc_4: tya
 cmp mou,x
 beq sc_6
 bcs :+
 dec mou,x
 bcc sc_6
: inc mou,x
sc_6: ldy #0                 ; F2 = Breite
 lda cf+3
 cmp #90
 bcc :+
 iny
 cmp #150
 bcc :+
 iny
: sty t0
 lda mou,x
 bne :+
 lda #1
 sta t0
 lda #0
: asl
 adc mou,x
 adc t0
 adc #16
 rts
; waehrend der Analyse: Eulen lauschen und sehen dem Strich nach
listen: lda af
 sta pt2
 lda af+1
 sta pt2+1
 jsr topx
 jsr strich
 lda k_frm
 cmp lisn
 beq :+
 sta lisn
 lsr
 lsr
 lsr
 and #3
 tax
 lda lsl_,x
 sta SCR2+$3fa
 sta SCR2+$3fb
 sta SCR2+$3fc
 sta SCR2+$3fd
 lda #17
 sta SCR2+$3f8
 sta SCR2+$3f9
: rts
lsl_: .byte 32,31,33,31
; ------------------------------------------------ Texte, nur bei Aenderung
.macro CHG n,var,skip        ; geaendert?
 lda var
 cmp pold+n
 beq skip
 sta pold+n
.endmacro
panel: CHG 0,phr,pn1
 jsr t9
 clc
 adc #<tphr
 sta k_s
 lda #>tphr
 adc #0
 sta k_s+1
 lda #7
 ldx #23
 ldy #1
 jsr bt
 LDW k_s,titl
 lda phr
 cmp #3
 beq :+
 asl
 asl
 asl
 asl
 sec
 sbc phr
 clc
 adc #<ttit
 sta k_s
 lda #>ttit
 adc #0
 sta k_s+1
: lda #7
 ldx #1
 ldy #13
 jsr bt
pn1: CHG 1,pm,pn2
 jsr t9
 clc
 adc #<tpm
 sta k_s
 lda #>tpm
 adc #0
 sta k_s+1
 lda #3
 ldx #23
 ldy #11
 jsr bt
 LDW k_s,tfeu
 lda pm
 cmp #3
 bne :+
 LDW k_s,tkla
: lda #12
 ldx #24
 ldy #23
 jsr bt
pn2: CHG 2,zw,pn3
 jsr t9
 clc
 adc #<tzw
 sta k_s
 lda #>tzw
 adc #0
 sta k_s+1
 lda #14
 ldx #23
 ldy #21
 jsr bt
pn3: CHG 3,vib,pn4
 jsr t9
 clc
 adc #<tvib
 sta k_s
 lda #>tvib
 adc #0
 sta k_s+1
 lda #13
 ldx #23
 ldy #31
 jsr bt
pn4: CHG 4,trans,pn5
 ldy #'+'
 sec
 sbc #12
 bcs :+
 eor #$ff
 adc #1
 ldy #'-'
: sty buf
 ldy #'0'-1
: iny
 sec
 sbc #10
 bcs :-
 adc #10+'0'
 sta buf+2
 sty buf+1
 lda #$ff
 sta buf+3
 BT 24,5,1,buf
pn5: CHG 5,tempo,pn6
 asl
 asl
 clc
 adc #<ttmp
 sta k_s
 lda #>ttmp
 adc #0
 sta k_s+1
 lda #1
 ldx #24
 ldy #16
 jsr bt
pn6: CHG 6,crot,pn7
 jsr chname
pn7: CHG 7,ctyp,pn8
 jsr chname
pn8: lda sylx
 beq pn9
 lda #0
 sta sylx
 jsr bigsyl
pn9: ldx #0
 jsr nshow
 ldx #1
nshow: lda note,x            ; Notennamen
 bne :+
 lda playing
 bne nsh9                    ; stimmlos: Anzeige behalten
 lda note,x
: cmp nold,x
 beq nsh9
 sta nold,x
 stx t5
 cmp #0
 bne :+
 sta buf
 sta buf+1
 sta buf+2
 beq nsh2
: ldy #$fe
: iny
 sec
 sbc #12
 bcs :-
 adc #12
 asl
 tax
 lda nam,x
 sta buf
 lda nam+1,x
 sta buf+1
 tya
 clc
 adc #'0'
 ldx buf+1
 bne :+
 sta buf+1
 lda #0
: sta buf+2
nsh2: lda #$ff
 sta buf+3
 LDW k_s,buf
 ldx t5
 ldy nshc,x
 lda #1
 ldx #13
bt: sta k_col
 jmp btext
nsh9: rts
nshc: .byte 14,35
t9: asl                      ; A * 9 + A = 10
 sta t0
 asl
 asl
 clc
 adc t0
 rts
chname: ldx #7               ; "AKKORD Dm"
: lda takk,x
 sta buf,x
 dex
 bpl :-
 lda #$ff
 sta buf+5
 lda crot
 bmi :+
 asl
 tax
 lda nam,x
 sta buf
 ldx ctyp                    ; auf dem Pad gibt es nur Stammtoene, also zwei Zeichen
 lda chs,x
 sta buf+1
: lda #$ff
 sta buf+3
 BT 24,36,10,buf
 rts
takk: .byte "     ",$ff,0,0
chs: .byte 0,"M74"
nam: .byte "C ","C#","D ","D#","E ","F ","F#","G ","G#","A ","A#","H "
tphr: .byte "VOKALE   ",$ff,"KAUZBAU  ",$ff,"LIED     ",$ff,"STIMME   ",$ff
tpm: .byte "ORIGINAL ",$ff,"GESTIMMT ",$ff,"ROBOTER  ",$ff,"KLAVIER  ",$ff
tzw: .byte "KEINE    ",$ff,"TERZ     ",$ff,"QUINTE   ",$ff,"OKTAVE   ",$ff,"CHOR     ",$ff
tvib: .byte "AUS     ",0,$ff,"SANFT   ",0,$ff,"OPER    ",0,$ff
ttmp: .byte " 50",$ff," 75",$ff,"100",$ff,"125",$ff,"150",$ff
ttit: .byte "  A E I O U   ",$ff,"   KAUZBAU    ",$ff," SCHUHU, KAUZ ",$ff
tfeu: .byte "FEUER SINGT",$ff
tkla: .byte "TASTEN Q-I ",$ff
; ---- Silbe syl in doppelter Groesse, Zeile 4/5, Spalte 14-25 mittig
bigsyl: ldx #95
 lda #0
: sta BMP+320*4+14*8,x
 sta BMP+320*5+14*8,x
 dex
 bpl :-
 ldx #11
 lda #7
: sta $d800+4*40+14,x
 sta $d800+5*40+14,x
 dex
 bpl :-
 ldx #$ff
: inx
 lda syl,x
 bne :-
 txa
 jeq bs9
 eor #$ff                    ; Anfang = 6 - Laenge Zellen
 sec
 adc #6
 asl
 asl
 asl
 clc
 adc #<(BMP+320*4+14*8)
 sta pt2
 lda #>(BMP+320*4+14*8)
 adc #0
 sta pt2+1
 ldx #0
bs1: stx t5
 lda syl,x
 beq bs9
 ldy #0
 sty ptr+1
 asl
 rol ptr+1
 asl
 rol ptr+1
 asl
 rol ptr+1
 sta ptr
 lda ptr+1
 ora #$e0
 sta ptr+1
bs2: sty t4
 lda (ptr),y
 jsr dbl                     ; t0 links, t1 rechts
 lda t4                      ; Zeile im Ziel: 2y, ab 8 eine Zeile tiefer
 asl
 cmp #8
 bcc :+
 adc #<(320-8-1)             ; C = 1
 tay
 lda pt2+1
 pha
 adc #>(320-8)
 sta pt2+1
 jmp bs3
: tay
 lda pt2+1
 pha
bs3: lda t0
 sta (pt2),y
 iny
 sta (pt2),y
 tya
 clc
 adc #7
 tay
 bcc :+
 inc pt2+1
: lda t1
 sta (pt2),y
 iny
 sta (pt2),y
 pla
 sta pt2+1
 ldy t4
 iny
 cpy #8
 bne bs2
 clc
 lda pt2
 adc #16
 sta pt2
 bcc :+
 inc pt2+1
: ldx t5
 inx
 cpx #6
 bne bs1
bs9: rts
dbl: ldx #4
: asl
 php
 rol t0
 plp
 rol t0
 dex
 bne :-
 ldx #4
: asl
 php
 rol t1
 plp
 rol t1
 dex
 bne :-
 rts
