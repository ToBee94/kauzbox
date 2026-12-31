; ============================================================ Zuchtansicht: Meister oben, Herausforderer unten, Kurve, Fossilien
CHSIM = 8
CLSIM = 9
.segment "DATA"
mode: .byte 0
fosn: .res 2                  ; gezeigte Generation
foson: .byte 0                ; 1 = Fossil, 0 = lebender Meister
pdirty: .byte 0               ; Bildteile neu zeichnen (zaehlt beide Puffer ab)
gdirty: .byte 0
dspg: .res 32                 ; Genom des Meisters
clg: .res 32
dspgen: .res 2
clno: .res 1
blink: .res 1
starx: .byte 6,19,33,47,58,71,84,99,112,121,133,146,152,12,77,140
stary: .byte 16,34,12,27,50,18,41,14,30,55,22,40,13,52,60,58
.segment "CODE"
; Schirmaufteilung: Zeilen, Schirm, Farbe
at_breed: .byte 1,$00,$07, 11,$01,$0a, 1,$59,$0f, 1,$00,$0c, 3,$0c,$02, 1,$5c,$02, 1,$00,$0c, 5,$67,$0c, 1,$00,$0c, 0
breed_in: jsr sproff
 lda #0
 sta mode
 sta shpri
 sta foson
 LDW ip,at_breed
 jsr attr
 jsr clrall
 ldx #19                      ; rechte Seite: Text
: txa
 pha
 lda #19
 sta t0
 lda #$00
 sta t1
 lda #$0f
 sta t2
 ldy #21
 jsr cfield
 pla
 tax
 inx
 cpx #24
 bne :-
 ldx #0                       ; Weite oben rechts
 ldy #31
 lda #9
 sta t0
 lda #0
 sta t1
 lda #1
 sta t2
 jsr cfield
 ldx #20
 ldy #21
 lda #19
 sta t0
 lda #7
 sta t2
 jsr cfield
 ldx #22
 ldy #21
 lda #19
 sta t0
 lda #10
 sta t2
 jsr cfield
 lda #$18
 sta mode16
 lda #4
 sta lim
 jsr newchamp
 jsr newchall
 lda #2
 sta pdirty
 sta gdirty
 jsr gradset
 lda #$3b
 sta $d011
 rts
; Meister neu aufbauen
newchamp: lda spini           ; noch niemand da: Vorfuehrgenom
 bne :++
 ldx #GN-1
: lda dgen,x
 sta dspg,x
 dex
 bpl :-
 lda #0
 sta dspgen
 sta dspgen+1
 beq nc1
:
 lda spbi
 jsr popp
 ldy #GN-1
: lda (kp),y
 sta dspg,y
 dey
 bpl :-
 lda spgen
 sta dspgen
 lda spgen+1
 sta dspgen+1
nc1: LDW bp,spbody
 LDW gp,dspg
 jsr setup
 lda snmu
 sta spmu
 ldx #0
 ldy #0
 jsr follow
 lda #CHSIM
 jsr simnew
 lda #0
 sta newbest
 lda #2
 sta pdirty
 rts
; Herausforderer: ein zufaelliges Genom aus der Population
newchall: jsr k_rnd
 and #POPN-1
 cmp spini
 bcc :+
 lda #0
: sta clno
 jsr popp
 ldy #GN-1
: lda (kp),y
 ldx spini
 bne :+
 lda dgen,y
: sta clg,y
 dey
 bpl :--
 LDW bp,spbody
 LDW gp,clg
 jsr setup
 ldx #1
 ldy #0
 jsr follow
 lda #CLSIM
 jsr simnew
 lda #2
 sta pdirty
 rts
; ------------------------------------------------------------ Hauptschleife der Zucht
breedloop: jsr breed_in
bl0: jsr k_frame
 lda k_frm
 sta fr0
 jsr flip
 jsr land                     ; DMA waehrend des Randes
 jsr netin
 jsr mode0
 lda mode
 beq :+
 rts                          ; andere Ansicht gewuenscht
: jsr bgrun
 jmp bl0
; Evolution, bis das naechste Bild beginnt
bgrun: lda spbody
 beq bg9
 lda k_frm
 cmp fr0
 bne bg9
 jsr evin
: jsr evo
 lda newgen
 bne bg3
bg4: lda k_frm
 cmp fr0
 beq :-
 jmp evout
bg9: rts
bg3: lda #0                   ; Generation fertig
 sta newgen
 lda #2
 sta gdirty
 jsr evout
 jsr nextsp
 jsr evin
 jmp bg4
mode0: jsr keys0
 lda mode
 beq :+
 rts
: ldx buf                     ; Himmel leeren
 bne :+
 CLRP $6140,10
 CLRP $7180,5
 jmp :++
: CLRP $a140,10
 CLRP $b180,5
: jsr stars
 jsr sproff
 ; ---- Meister
 lda newbest
 beq :+
 lda foson
 bne :+
 jsr newchamp
: lda #CHSIM
 jsr simload
 lda spini
 beq :+
 jsr step
: LDW vox,80
 LDW vmin,2
 LDW vmax,156
 lda #1
 sta vsx
 lda #0
 sta vsy
 lda #94
 sta vgy
 ldx #0
 ldy #1
 jsr follow
 lda #2
 sta pbone
 sta tbone
 lda #3
 sta pmus
 lda #5
 sta blobr
 jsr creat
 ldx #0
 lda #0
 sta dxh
 jsr eyespr
 jsr signs
 jsr gait1
 lda #CHSIM
 jsr simsave
 jsr livedist
 lda sfr+1                    ; nach 12 s von vorn
 cmp #>(STEPS+130)
 bcc :+
 lda sfr
 cmp #<(STEPS+130)
 bcc :+
 jsr nc1
: ; ---- Herausforderer
 lda #CLSIM
 jsr simload
 lda spini
 beq :+
 jsr step
: lda #1                      ; Boden des Herausforderers
 jsr pen
 lda #0
 sta lx0
 sta lx0+1
 sta lx1+1
 lda #159
 sta lx1
 lda #143
 sta ly0
 sta ly1
 jsr line
 lda #2
 sta vsx
 lda #1
 sta vsy
 lda #142
 sta vgy
 ldx #1
 ldy #1
 jsr follow
 lda #1
 sta tbone
 lda #0
 sta blobr
 jsr creat
 ldx #1
 lda #4
 sta dxh
 jsr eyespr
 jsr gait2
 lda #CLSIM
 jsr simsave
 lda sfr+1
 cmp #>STEPS
 bcc :+
 lda sfr
 cmp #<STEPS
 bcc :+
 jsr newchall
: jsr moonspr
 lda pdirty
 beq :+
 dec pdirty
 jsr panel
: lda gdirty
 beq :+
 dec gdirty
 jsr graph
: jmp beats
; ---- Sterne
stars: lda #2
 jsr pen
 ldx #15
st1: stx di
 lda starx,x
 sta lx0
 sta lx1
 lda #0
 sta lx0+1
 sta lx1+1
 lda stary,x
 sta ly0
 sta ly1
 lda k_frm                    ; funkeln
 lsr
 lsr
 adc starx,x
 and #31
 beq :+
 jsr line
: ldx di
 dex
 bpl st1
 rts
; ---- Wald und Boden per DMA in den hinteren Puffer
land: ldx #0
 clc
 lda camt                     ; linker Rand in Mehrfarbenpunkten = (cam+1)/2 - 80
 adc #1
 sta t0
 lda camt+12
 adc #0
 lsr
 ror t0
 sta t1
 sec
 lda t0
 sbc #80
 sta t0
 lda t1
 sbc #0
 sta t1
 lda t0                       ; Boden 1:1
 sta t2
 lda #3
 sta t3
 lda #>(12*320)
 ldx #<(12*320)
 jsr lstrip
 lda t1                       ; Wald ein Viertel
 cmp #$80
 ror
 ror t0
 cmp #$80
 ror
 ror t0
 lda t0
 sta t2
 lda #0
 sta t3
 lda #>(9*320)
 ldx #<(9*320)
 jsr lstrip
 lda t0
 sta t2
 inc t3
 lda #>(10*320)
 ldx #<(10*320)
 jsr lstrip
 lda t0
 sta t2
 inc t3
 lda #>(11*320)
 ldx #<(11*320)
lstrip: stx k_c               ; t2 Spalte, t3 Zeile des Streifens
 ldx buf
 clc
 adc bufpg,x
 sta k_c+1
 lda t2                       ; Phase*3328 + Zeile*832 + Zelle*8
 and #3
 asl
 asl
 ora t3
 tax
 lda t2
 and #$fc
 asl
 sta k_r
 lda #0
 rol
 sta k_r+1
 clc
 lda k_r
 adc stl_,x
 sta k_r
 lda k_r+1
 adc sth_,x
 sta k_r+1
 lda #^STRIP
 sta k_r+2
 LDW k_n,320
 jmp k_fetch
stl_: .repeat 16,i
 .byte <(i*832)
 .endrepeat
sth_: .repeat 16,i
 .byte >(i*832)
 .endrepeat
; ---- Augen auf den hoechsten Punkt des ruhenden Koerpers. X Sprite, dxh Bildsatz (0 gross, 4 klein)
eyespr: stx dxl
 ldy headm
 lda vok,y
 bne :+
 rts
: lda vxl,y
 sta t0
 lda #0
 sta t1
 lda lim
 cmp #8
 beq :+
 asl t0
 rol t1
: lda vxh,y
 clc
 adc t1
 sta t1
 clc
 lda t0
 adc #14                      ; +24-11 +1
 sta t0
 bcc :+
 inc t1
: lda vy,y
 clc
 adc #50-10
 sta t2
 ldx dxl
 lda dxh
 beq :+
 clc
 lda t2
 adc #4
 sta t2
 lda k_frm
 and #$7c
 cmp #$10
 lda #4
 bcs ey9
 lda #5
 bne ey9
: lda k_frm                   ; blinzeln
 adc #40
 cmp #6
 bcs :+
 lda #2
 bne ey9
: lda yh,y                    ; liegt auf der Nase: halb zu
 cmp #7
 bcs :+
 lda #3
 bne ey9
: lda xl,y                    ; Blick in Laufrichtung
 cmp oxl,y
 lda xh,y
 sbc oxh,y
 and #$80
 beq ey9
 lda #1
ey9: jsr spron
 lda #7
 sta shcol,x
 lda sbit,x
 ora shmc
 sta shmc
 rts
.segment "DATA"
headm: .byte 0
.segment "CODE"
findhead: ldx #0              ; hoechster Punkt von spbody
 stx headm
 ldy #0
 sty t0
: lda spbody+10,x
 cmp t0
 bcc :+
 sta t0
 stx headm
: inx
 cpx spbody
 bne :--
 rts
moonspr: ldx #2
 LDW t0,268
 lda #64
 sta t2
 lda #6
 jsr spron
 lda #15
 sta shcol+2
 lda shmc
 and #%00000011
 sta shmc
 lda #%00011100               ; Mond und Schilder hinter dem Wesen
 sta shpri
 rts
; ---- Schilder alle 10 Meter: Sprites 3 und 4
.segment "DATA"
sgkp: .res 2
sgnn: .res 2                  ; Nummer im Sprite
.segment "CODE"
signs: sec                    ; Sprite-x des Schilds n = 204 + 320*n - cam
 lda #<(204+320)
 sbc camt
 sta kp
 lda #>(204+320)
 sbc camt+12
 sta kp+1
 lda #1
 sta dth
sg_1: lda kp+1
 bpl sg_2
 jsr sg_n
 jmp sg_1
sg_2: ldy #3
 lda dth
 cmp sgnn-3,y
 beq :+
 sta sgnn-3,y
 jsr mksign
: lda kp
 sta t0
 lda kp+1
 sta t1
 lda #50+94-20
 sta t2
 ldx #3
 lda #8
 sta shcol,x
 txa
 clc
 adc #4
 jmp spron
sg_n: inc dth
 clc
 lda kp
 adc #<320
 sta kp
 lda kp+1
 adc #>320
 sta kp+1
 rts
; Schild n (A) in Spritebild Y+4 beider Baenke: Brett mit Zahl n*10
mksign: sta t2
 lda kp
 sta sgkp
 lda kp+1
 sta sgkp+1
 tya
 pha
 lda t0
 pha
 lda t1
 pha
 lda t2
 pha
 tya
 clc
 adc #4
 lsr                          ; *64
 sta ip+1
 lda #0
 ror
 sta ip
 lsr ip+1
 ror ip
 sta ip2
 lda ip
 sta ip2
 lda ip+1
 clc
 adc #>SPR1
 sta ip+1
 lda ip2
 lda ip+1
 clc
 adc #>(SPR2-SPR1)
 sta ip2+1
 ldy #62
: lda signb,y
 sta (ip),y
 sta (ip2),y
 dey
 bpl :-
 pla                          ; Ziffern
 ldx #0
: cmp #10
 bcc :+
 sbc #10
 inx
 bne :-
: cpx #0
 beq :+
 ldy #0
 pha
 txa
 jsr sgdig
 pla
: ldy #1
 jsr sgdig
 lda #0
 ldy #2
 jsr sgdig
 pla
 sta t1
 pla
 sta t0
 lda sgkp
 sta kp
 lda sgkp+1
 sta kp+1
 pla
 tay
 rts
sgdig: clc                    ; Ziffer A in Byte-Spalte Y ausstanzen
 adc #'0'
 sta kp
 lda #0
 asl kp
 asl kp
 rol
 asl kp
 rol
 adc #>k_font
 sta kp+1
 lda #7
 sta t3
 tya
 clc
 adc #3*2
 tay
sgd1: sty t2
 lda #7
 sec
 sbc t3
 tay
 lda (kp),y
 eor #$ff
 ldy t2
 and (ip),y
 sta (ip),y
 sta (ip2),y
 tya
 clc
 adc #3
 tay
 dec t3
 bpl sgd1
 rts
signb: .byte 0,0,0,$7f,$ff,$fe
 .repeat 10
 .byte $ff,$ff,$ff
 .endrepeat
 .byte $7f,$ff,$fe
 .repeat 8
 .byte 0,$18,0
 .endrepeat
; ---- Live-Weite oben rechts
livedist: jsr score
 jsr dist
 ldx #0
 ldy #33
 jsr k_bmprint
 LDW k_s,tm
 ldx #0
 ldy #38
 jmp k_bmprint
tm: .byte "M",$ff
; ---- Textfeld
.macro BNUM row,col           ; k_s steht
 ldx #row
 ldy #col
 jsr k_bmprint
.endmacro
panel: ldx cursp
 cpx #16
 beq pa1
 LDW k_s,tgehoert             ; Wesen eines Handys
 lda cursp
 jsr pnamep
 BMP 0,1,pnb
 lda cursp
 tax
 lda k_pcol,x
 jsr okcol
 sta t2
 jmp pa2
pa1: BMP 0,1,spbody+34
 lda #7
 sta t2
pa2: lda #14
 sta t0
 lda #0
 sta t1
 ldx #0
 ldy #1
 jsr cfield
 lda foson
 beq :+
 BMP 0,15,tfos
 jmp :++
: BMP 0,15,tmei
: lda dspgen
 ldx dspgen+1
 jsr k_dec
 BNUM 0,26
 BMP 13,1,tcl
 lda clno
 clc
 adc #1
 ldx #0
 jsr k_dec
 lda k_num+3
 sta tnr
 lda k_num+4
 sta tnr+1
 BMP 13,17,tnr
 BMP 18,1,tkur
 BMP 24,0,thelp
 BMP 19,22,tgen
 BMP 20,22,trek
 BMP 21,22,tlauf
 BMP 23,22,tteam
 rts
tcl: .byte "HERAUSFORDERER",$ff
tnr: .byte "00",$ff
tmei: .byte "MEISTER GEN      ",$ff
tfos: .byte "FOSSIL GEN       ",$ff
tkur: .byte "BESTE UND MITTLERE WEITE",$ff
tgen: .byte "GENERATION",$ff
trek: .byte "REKORD",$ff
tlauf: .byte "L[UFE",$ff
tteam: .byte "MUSKELN = MUSIK",$ff
thelp: .byte 88,0,89," FOSSILIEN  FEUER RENNEN  HOCH NEU",$ff
tgehoert: .byte $ff
; ---- Kurve: 80 Spalten, 40 Zeilen ab Zeile 19
graph: ldx buf
 lda bufpg,x
 clc
 adc #>(19*320)
 sta gr1+2
 lda #<(19*320)
 sta gr1+1
 lda #5
 sta t0
 lda #0
gr0: ldx #0
gr1: sta $6000,x
 inx
 cpx #160
 bne gr1
 pha
 clc
 lda gr1+1
 adc #<320
 sta gr1+1
 lda gr1+2
 adc #>320
 sta gr1+2
 pla
 dec t0
 bne gr0
 lda #1                       ; Grundlinie
 jsr pen
 lda #0
 sta lx0
 sta lx0+1
 sta lx1+1
 lda #79
 sta lx1
 lda #191
 sta ly0
 sta ly1
 jsr line
 ldx sphn
 beq gr9
 lda spbest+1                 ; Massstab: Schiebezahl, bis der Rekord in 38 Zeilen passt
 sta t1
 lda spbest
 sta t0
 ldy #0
: lda t1
 bne :+
 lda t0
 cmp #39
 bcc :++
: lsr t1
 ror t0
 iny
 bne :--
: sty gsh
 lda #0                       ; wenige Punkte: strecken (1, 2, 4 oder 8 Spalten je Punkt)
 sta gxs
 lda sphn
: cmp #41
 bcs :+
 inc gxs
 asl
 ldy gxs
 cpy #3
 bne :-
: lda #1
 jsr pen
 LDW kp,hal
 jsr curve
 lda #2
 jsr pen
 LDW kp,hbl
 jsr curve
gr9: lda spgen
 ldx spgen+1
 jsr k_dec
 BNUM 19,34
 lda evals
 ldx evals+1
 jsr k_dec
 BNUM 21,34
 lda spbest
 sta t0
 lda spbest+1
 sta t1
 jsr dist
 BNUM 20,33
 LDW k_s,tm
 BNUM 20,38
 rts
.segment "DATA"
gsh: .res 1
gxs: .res 1
gln: .res 1
gcx: .res 1
.segment "CODE"
curve: lda #191
 sta gln
 ldy #0
cu1: sty di
 tya
 ldx gxs
 beq :++
: asl
 dex
 bne :-
: sta lx1
 sta lx0
 ldx di
 beq :+
 lda gcx
 sta lx0
: lda lx1
 sta gcx
 lda #0
 sta lx0+1
 sta lx1+1
 lda (kp),y
 sta t0
 tya
 clc
 adc #80
 tay
 lda (kp),y
 ldy gsh
 beq :++
: lsr
 ror t0
 dey
 bne :-
: lda #190
 sec
 sbc t0
 sta ly1
 ldx di
 bne :+
 sta gln
: lda gln
 sta ly0
 lda ly1
 sta gln
 jsr line
 ldy di
 iny
 cpy sphn
 bne cu1
 rts
; ---- Muskelbalken des Meisters
beats: lda #CHSIM
 jsr simp
 lda #0
 sta di
be1: ldx di
 cpx spmu
 bcs be3
 txa
 clc
 adc #ZPN+72
 tay
 lda (ip),y                   ; Nummer der Verbindung
 clc
 adc #ZPN+32
 tay
 lda (ip),y
 sta t0
 txa
 clc
 adc #ZPN+48
 tay
 sec
 lda t0
 sbc (ip),y
 lsr
 lsr
 lsr
 cmp #8
 bcc :+
 lda #7
: clc
 adc #96
 bne be4
be3: lda #0
be4: ldx di
 sta btxt,x
 inc di
 lda di
 cmp #8
 bne be1
 lda ip                       ; k_bmprint laesst ip in Ruhe
 BMP 22,22,btxt
 rts
.segment "DATA"
btxt: .res 8
 .byte $ff
spmu: .byte 8
.segment "CODE"
; ------------------------------------------------------------ Tasten
keys0: lda k_new
 and #16
 beq :+
 lda sphn
 beq :+
 lda #1
 sta mode
 rts
: lda k_new
 and #1
 beq :+
 lda #2
 sta mode
 rts
: lda k_key
 cmp #10                      ; F7 Ton
 bne :+
 lda sndon
 eor #1
 sta sndon
: lda k_joy                   ; Fossilien blaettern: halten = schneller
 and #12
 beq k09
 inc foskt
 lda k_new
 and #12
 bne k01
 lda foskt
 cmp #15
 bcs :+
 rts
: and #3
 beq k01
 rts
k09: sta foskt
 lda k_new
 and #2                       ; runter: zurueck in die Gegenwart
 beq :+
 lda foson
 beq :+
 lda #0
 sta foson
 jmp newchamp
: rts
k01: lda spgen
 ora spgen+1
 beq k08
 lda foson
 bne :+
 lda spgen
 sta fosn
 lda spgen+1
 sta fosn+1
 lda #1
 sta foson
: lda k_joy
 and #4
 beq k02
 lda fosn
 bne :+
 lda fosn+1
 beq k03
 dec fosn+1
: dec fosn
 jmp k03
k02: inc fosn
 bne :+
 inc fosn+1
: lda fosn
 cmp spgen
 lda fosn+1
 sbc spgen+1
 bcc k03
 lda #0
 sta foson
 jmp newchamp
k03: ldx fosn
 ldy fosn+1
 stx dspgen
 sty dspgen+1
 jsr fosget
 ldx #GN-1
: lda fbuf,x
 sta dspg,x
 dex
 bpl :-
 jsr nc1
k08: rts
.segment "DATA"
foskt: .byte 0
.segment "CODE"
; ------------------------------------------------------------ Himmel: Verlauf per Rasterinterrupt
gradset: lda #1
 sta gradon
 sei
 lda #<girq
 sta k_irqv
 lda #>girq
 sta k_irqv+1
 lda #0
 sta gi
 lda grl
 sta $d012
 cli
 rts
gradoff: sei
 lda #<k_irqdef
 sta k_irqv
 lda #>k_irqdef
 sta k_irqv+1
 lda #$fb
 sta $d012
 lda #0
 sta gradon
 sta $d021
 cli
 rts
girq: ldx gi
 lda grc,x
 sta $d021
 inx
 lda grl,x
 bne :+
 ldx #0
 stx gi
 lda grl
 sta $d012
 jmp k_irqdef
: sta $d012
 stx gi
 jmp k_irqx
gi: .byte 0
; Bildzeile des Wechsels = 50+Punktzeile; der letzte Eintrag liegt am unteren Rand und zaehlt das Bild
grl: .byte 74,75,80,82,88,96,97,102,104,110,118,119,123,125,130,137,138,142,144,147,251,0
grc: .byte 6,0,6,0,6,11,6,11,6,11,4,11,4,11,4,10,4,10,4,0,0
; ------------------------------------------------------------ Klang: Gang wird Takt
.segment "DATA"
sndon: .byte 1
phl: .res 16                  ; letzte Phasen je Chip
thit: .res 2
snx: .res 1
.segment "CODE"
sndinit: jsr k_sidoff
 ldx #1
si1: ldy sidof,x
 lda #$0f
 sta $d418,y
 lda #$f1                     ; Filter auf Stimme 1
 sta $d417,y
 lda #$1f
 sta $d418,y
 lda #$30
 sta $d416,y
 lda #$06                     ; Bass
 sta $d405,y
 lda #$a6
 sta $d406,y
 lda #$04
 sta $d403,y
 lda #$08
 sta $d40c,y
 lda #$87
 sta $d40d,y
 lda #$08
 sta $d40a,y
 lda #$00
 sta $d413,y
 lda #$a7
 sta $d414,y
 dex
 bpl si1
 lda #$1a                     ; der Herausforderer spielt leiser
 sta $d438
 rts
sidof: .byte 0,$20
gait1: ldx #0
 .byte $2c
gait2: ldx #1
gait: stx snx
 lda sndon
 bne :+
 ldy sidof,x
 lda #0
 sta $d404,y
 sta $d40b,y
 sta $d412,y
 rts
: txa
 asl
 asl
 asl
 sta t3
 lda #0
 sta di
ga1: ldx di
 cpx snmu
 bcs ga5
 lda sth
 clc
 adc mph,x
 sta t0
 txa
 clc
 adc t3
 tay
 lda phl,y
 sta t1
 lda t0
 sta phl,y
 cmp t1
 bcs ga4                      ; Phase laeuft um: Anschlag
 jsr strike
 jmp ga6
ga4: eor t1                   ; Haelfte: loslassen
 bpl ga6
 ldy snx
 lda sidof,y
 tay
 cpx #0
 bne :+
 lda #$40
 sta $d404,y
 jmp ga6
: lda #$10
 sta $d40b,y
ga6: inc di
 bne ga1
ga5: ldx snx                  ; Schritte: Trommel
 ldy sidof,x
 lda hitf
 beq :+
 lda thit,x
 bne :+
 lda #8
 sta thit,x
: lda #0
 sta hitf
 lda thit,x
 beq ga9
 dec thit,x
 cmp #8
 bne :+
 lda #$28
 sta $d40f,y
 lda #$81
 sta $d412,y
 rts
: cmp #1
 beq :+
 asl
 sta $d40f,y
 lda #$11
 sta $d412,y
 rts
: lda #$10
 sta $d412,y
ga9: rts
; Muskel X schlaegt an
strike: lda mlo,x             ; Tonhoehe: lange Muskeln tief
 lsr
 lsr
 lsr
 lsr
 lsr
 sta t1
 txa
 clc
 adc #9
 sec
 sbc t1
 and #15
 cpx #0
 bne st_2
 and #7
 tay
 ldx snx
 beq :+
 iny
 iny
: lda penl,y
 sta t1
 lda penh,y
 ldy sidof,x
 lsr
 ror t1
 sta $d401,y
 lda t1
 sta $d400,y
 lda #$40
 sta $d404,y
 lda #$41
 sta $d404,y
 rts
st_2: tay
 ldx snx
 beq :+
 iny
 iny
: lda penl,y
 sta t1
 lda penh,y
 ldy sidof,x
 sta $d408,y
 lda t1
 sta $d407,y
 lda #$10
 sta $d40b,y
 lda #$11
 sta $d40b,y
 rts
; a-Moll-Fuenfton ab A2
penl: .byte 81,179,196,246,10,162,103,137,237,19,69,206,17,218,38,137,156,35
penh: .byte 7,8,9,10,13,14,17,19,21,26,29,34,39,43,52,58,69,78
