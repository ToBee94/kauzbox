; ============================================================ Landschaft in drei Fenstern zu 64x64 Zellen (1, 2, 4 Zellen je Schritt)
; $8000-$BFFF: 64 Seiten = y, darin H0 C0 H1 C1 zu 64 Byte. $C000-$DFFF: y/2 = Seite, +128 bei ungeradem y, H2 C2
; REU: Hoehen $000000, Farben $100000 (1024x1024, alle 4 Zellen), Verzeichnis $300000 (2 Byte je Grundstueck, 0 = Natur), Grundstuecke $400000+512*n
; Grundstueck: 0-255 Zellen (Hoehe*16+Farbe), 256-271 Hoehen 4x4, 272-287 Farben 4x4, 288 Grundhoehe, 289 Besitz, 290-301 Name, 302/303 Ort
R_H=$000000
R_C=$100000
R_IX=$300000
R_PL=$400000
tbh=low0                     ; 64 Byte Kachel Hoehen
tbc=low1                     ; Farben
bsh=low2                     ; Stuetzwerte bis 5x5
bsc=low3
.segment "LOWBSS"
.segment "ZEROPAGE"
w_l: .res 1                  ; Stufe
w_tx: .res 2                 ; Fensterecke in Kacheln
w_ty: .res 2
w_x: .res 2                  ; erzeugte Kachel
w_y: .res 2
w_i: .res 1
w_j: .res 1
w_n: .res 1
bx: .res 2
by: .res 2
wt0: .res 1
wt1: .res 1
wt2: .res 1
wt3: .res 1
slot: .res 2
plix: .res 2
plb: .res 1                  ; Grundhoehe
.segment "CODE"
tagx: .res 64*3
tagy: .res 64*3
nxl: .res 8
nxh: .res 8
nyl: .res 8
nyh: .res 8
wbase: .byte 0,64,128
; alles ungueltig
winreset: ldx #191
 lda #0
: sta tagx,x
 dex
 cpx #255
 bne :-
 ldx #191                    ; y-Marke, die nicht zum Platz passt: Platz j verlangt y&7=j
: txa
 lsr
 lsr
 lsr
 eor #1
 sta tagy,x
 dex
 cpx #255
 bne :-
 rts
; Fenster nachfuehren
winupd: lda #0
 sta w_l
wu0: ldx w_l                 ; Mitte in Zellen der Stufe = Ort>>Stufe + Blick*20
 lda px+1
 sta w_tx
 lda px+2
 sta w_tx+1
 lda py+1
 sta w_ty
 lda py+2
 sta w_ty+1
: dex
 bmi :+
 lsr w_tx+1
 ror w_tx
 lsr w_ty+1
 ror w_ty
 jmp :-
: lda w_l
 bne :+                      ; Vorausblick nur einmal je Bild rechnen
 lda fx+2
 ldx fx+1
 jsr mul20
 sta m1
 stx m1+1
 lda fy+2
 ldx fy+1
 jsr mul20
 sta m0
 stx m0+1
: clc
 lda w_tx
 adc m1
 sta w_tx
 lda w_tx+1
 adc m1+1
 sta w_tx+1
 clc
 lda w_ty
 adc m0
 sta w_ty
 lda w_ty+1
 adc m0+1
 sta w_ty+1
 ldx #3                      ; /8 (mit Vorzeichen, danach -4)
: lda w_tx+1
 cmp #$80
 ror w_tx+1
 ror w_tx
 lda w_ty+1
 cmp #$80
 ror w_ty+1
 ror w_ty
 dex
 bne :-
 sec
 lda w_tx
 sbc #4
 sta w_tx
 lda w_tx+1
 sbc #0
 sta w_tx+1
 sec
 lda w_ty
 sbc #4
 sta w_ty
 lda w_ty+1
 sbc #0
 sta w_ty+1
 ldx #7                      ; je Platz 0-7 die verlangte Kachel
: txa
 sec
 sbc w_tx
 and #7
 clc
 adc w_tx
 sta nxl,x
 lda w_tx+1
 adc #0
 sta nxh,x
 txa
 sec
 sbc w_ty
 and #7
 clc
 adc w_ty
 sta nyl,x
 lda w_ty+1
 adc #0
 sta nyh,x
 dex
 bpl :-
 ldy w_l
 ldx wbase,y                 ; X = Marke
 lda #0
 sta w_j
wu1: ldy w_j
 lda nyl,y
 sta wt0
 ldy #0
wu2: lda nxl,y
 cmp tagx,x
 bne wu3
 lda wt0
 cmp tagy,x
 bne wu3
wu4: inx
 iny
 cpy #8
 bne wu2
 inc w_j
 lda w_j
 cmp #8
 bne wu1
 inc w_l
 lda w_l
 clc
 adc nearv
 cmp #3
 beq :+
 jmp wu0
: rts
wu3: stx w_n                 ; Kachel erzeugen
 sty w_i
 lda nxl,y
 sta tagx,x
 sta w_x
 lda nxh,y
 sta w_x+1
 lda wt0
 sta tagy,x
 sta w_y
 ldy w_j
 lda nyh,y
 sta w_y+1
 jsr tile
 ldy w_j
 lda nyl,y
 sta wt0
 ldy w_i
 ldx w_n
 jmp wu4
; A:X = Blick (Vorzeichen, Bruch) * 20 -> X:A ganze Zellen mit Vorzeichen
mul20: sta m0+2
 cmp #$80
 txa
 bcc :+
 eor #$ff
: sta m0+1                   ; Betrag (0-255, 1.0 gilt als 255)
 lda m0+2
 beq :+
 cmp #$ff
 beq :+
 lda #255
 sta m0+1
: lda m0+1                   ; *20/256
 lsr
 lsr
 sta wt1
 lsr
 lsr
 clc
 adc wt1
 lsr
 lsr
 clc
 adc #0
 ldx m0+2
 bpl :+
 eor #$ff
 clc
 adc #1
 beq :++
 ldx #$ff
 rts
: ldx #0
: rts
; ------------------------------------------------ REU kurz: Bank wt3, Laenge steht schon in $df07
.macro DMA c64,hi            ; REU-Adresse in ptr (2) + Bank hi
 lda #<(c64)
 sta $df02
 lda #>(c64)
 sta $df03
 lda ptr
 sta $df04
 lda ptr+1
 sta $df05
 lda hi
 sta $df06
 lda #$b1
 sta $df01
.endmacro
dmalen: sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 rts
; Zeile by, Spalte bx der Grundkarte -> ptr (Bank wt3 fuer Hoehen, +16 fuer Farben)
rowadr: lda by
 asl
 asl
 sta wt3
 lda by+1
 and #3
 sta wt2
 lda by
 lsr
 lsr
 lsr
 lsr
 lsr
 lsr
 sta wt1
 lda wt2                     ; Bank = by>>6
 asl
 asl
 ora wt1
 sta wt2
 lda bx+1
 and #3
 ora wt3
 sta ptr+1
 lda wt2
 sta wt3
 lda bx
 sta ptr
 rts
; eine Kachel: Stufe w_l, Kachel w_x,w_y -> Fenster
tile: ldx w_l
 beq t0
 dex
 jeq t1
 jmp t2
; ---- Stufe 0: 8x8 Zellen = 2x2 Stuetzwerte = Viertelgrundstueck
t0: lda w_x+1                ; Grundstueck = Kachel/2
 lsr
 lda w_x
 ror
 tax
 lda w_y+1
 lsr
 lda w_y
 ror
 jsr plotix
 jne t0p
 lda w_x
 asl
 sta bx
 lda w_x+1
 rol
 sta bx+1
 lda w_y
 asl
 sta by
 lda w_y+1
 rol
 sta by+1
 lda #3
 jsr dmalen
.repeat 3,r
 jsr rowadr
 DMA bsh+3*r,wt3
 lda wt3
 ora #$10
 sta wt3
 DMA bsc+3*r,wt3
.if r<2
 inc by
 bne :+
 inc by+1
:
.endif
.endrepeat
 jsr up4
 jmp put
t0p: jsr platadr             ; ptr/wt3 = Grundstueck, plb
 lda w_y                     ; oberes oder unteres Viertel
 and #1
 lsr
 ror
 sta wt0
 lda w_x
 and #1
 asl
 asl
 asl
 ora wt0
 ora ptr
 sta ptr
 lda #8
 jsr dmalen
 ldx #0
: stx wt0
 txa
 clc
 adc #<tbc
 sta $df02
 lda #>tbc
 adc #0
 sta $df03
 lda ptr
 sta $df04
 clc
 adc #16
 sta ptr
 lda ptr+1
 sta $df05
 lda wt3
 sta $df06
 lda #$b1
 sta $df01
 lda wt0
 clc
 adc #8
 tax
 cpx #64
 bne :-
 jsr cells
 jmp put
; ---- Stufe 1: Kachel = ein Grundstueck, jede zweite Zelle
t1: lda w_y
 ldx w_x
 jsr plotix
 jne t1p
 lda w_x
 jsr x4
 sta bx
 stx bx+1
 lda w_y
 jsr x4
 sta by
 stx by+1
 lda #5
 jsr dmalen
.repeat 5,r
 jsr rowadr
 DMA bsh+5*r,wt3
.if r<4
 lda wt3
 ora #$10
 sta wt3
 DMA bsc+5*r,wt3
 inc by
 bne :+
 inc by+1
:
.endif
.endrepeat
 jsr up2
 jmp put
t1p: jsr platadr
 lda #16
 jsr dmalen
 ldx #0
t1q: stx wt0
 lda #<bsh
 sta $df02
 lda #>bsh
 sta $df03
 lda ptr
 sta $df04
 clc
 adc #32
 sta ptr
 lda ptr+1
 sta $df05
 lda wt3
 sta $df06
 lda #$b1
 sta $df01
.repeat 8,i
 lda bsh+i*2
 sta tbc+i,x
.endrepeat
 lda wt0
 clc
 adc #8
 tax
 cpx #64
 bne t1q
 jsr cells
 jmp put
x4: ldx #0
 stx wt1
 asl
 rol wt1
 asl
 rol wt1
 ldx wt1
 rts
; ---- Stufe 2: 8x8 Stuetzwerte = 2x2 Grundstuecke
t2: lda #0
 sta bx+1
 sta by+1
 lda w_x
 asl
 asl
 rol bx+1
 asl
 rol bx+1
 sta bx
 lda w_y
 asl
 asl
 rol by+1
 asl
 rol by+1
 sta by
 lda #8
 jsr dmalen
 ldx #0
t2a: stx wt0
 jsr rowadr
 lda wt0
 clc
 adc #<tbh
 sta $df02
 lda #>tbh
 sta $df03
 lda ptr
 sta $df04
 lda ptr+1
 sta $df05
 lda wt3
 sta $df06
 lda #$b1
 sta $df01
 lda #>tbc
 sta $df03
 lda wt0
 clc
 adc #<tbc
 sta $df02
 lda ptr
 sta $df04
 lda ptr+1
 sta $df05
 lda wt3
 ora #$10
 sta $df06
 lda #$b1
 sta $df01
 inc by
 bne :+
 inc by+1
: lda wt0
 clc
 adc #8
 tax
 cpx #64
 bne t2a
 lda #0                      ; Grundstuecke darueber
 sta wt0
t2b: lda w_x
 asl
 sta wt1
 lda wt0
 and #1
 ora wt1
 tax
 lda wt0
 lsr
 sta wt2
 lda w_y
 asl
 ora wt2
 jsr plotix
 beq t2c
 jsr platadr
 inc ptr+1                   ; +256: Kleinbild
 lda #32
 jsr dmalen
 DMA bsh,wt3
 lda wt0                     ; Ziel 0,4,32,36
 and #1
 asl
 asl
 sta wt1
 lda wt0
 and #2
 asl
 asl
 asl
 asl
 ora wt1
 tay
 ldx #0
: lda bsh,x
 sta tbh,y
 lda bsh+16,x
 sta tbc,y
 iny
 inx
 txa
 and #3
 bne :-
 tya
 clc
 adc #4
 tay
 cpx #16
 bne :-
t2c: inc wt0
 lda wt0
 cmp #4
 bne t2b
 ; faellt durch
; ---- tbh/tbc -> Fenster
put: lda w_x
 and #7
 asl
 asl
 asl
 sta wt1                     ; x im Fenster
 lda w_y
 and #7
 asl
 asl
 asl
 sta wt2
 ldx #0
 lda w_l
 cmp #2
 beq put2
 lsr                         ; Stufe 1: +128
 ror
 ora wt1
 sta ptr
 lda wt2
 ora #$80
 sta ptr+1
pt1: ldy #0
: lda tbh,x
 sta (ptr),y
 inx
 iny
 cpy #8
 bne :-
 txa
 sbc #8
 tax
 ldy #64
: lda tbc,x
 sta (ptr),y
 inx
 iny
 cpy #72
 bne :-
 inc ptr+1
 cpx #64
 bne pt1
 rts
put2: lda wt1
 sta ptr
 lda wt2
 lsr
 ora #$c0
 sta ptr+1
 lda #$34
 sta 1
pt2: ldy #0
: lda tbh,x
 sta (ptr),y
 inx
 iny
 cpy #8
 bne :-
 txa
 sbc #8
 tax
 ldy #64
: lda tbc,x
 sta (ptr),y
 inx
 iny
 cpy #72
 bne :-
 lda ptr
 eor #$80
 sta ptr
 bmi :+
 inc ptr+1
: cpx #64
 bne pt2
 lda #$35
 sta 1
 rts
; Verzeichnis: X = Grundstueck x, A = y -> slot (Z=1: Natur)
plotix: stx plix
 sta plix+1
 lda #$91
plotio: pha
 lda #<slot
 sta $df02
 lda #0
 sta $df03
 sta $df08
 sta $df09
 sta $df0a
 lda plix
 asl
 sta $df04
 lda plix+1
 rol
 sta $df05
 lda #^R_IX
 adc #0
 sta $df06
 lda #2
 sta $df07
 pla
 sta $df01
 lda slot
 ora slot+1
 rts
; slot -> ptr, wt3 (Bank), plb = Grundhoehe
platadr: lda #0
 sta ptr
 lda slot
 asl
 sta ptr+1
 lda slot+1
 rol
 clc
 adc #^R_PL
 sta wt3
 lda #<plb
 sta $df02
 lda #0
 sta $df03
 sta $df08
 lda #32
 sta $df04
 lda ptr+1
 ora #1
 sta $df05
 lda wt3
 sta $df06
 lda #1
 sta $df07
 lda #$91
 sta $df01
 rts
; tbc = gepackte Zellen -> tbh Hoehen, tbc Farben. Schatten vom linken Nachbarn
cells: ldx #0
cl1: lda tbc,x
 pha
 lsr
 lsr
 lsr
 lsr
 tay
 lda cellh,y
 clc
 adc plb
 sta tbh,x
 sty wt2
 pla
 and #15
 tay
 lda cellc,y
 cpy #13                     ; Fenster und Licht ohne Schatten
 bcs cl2
 sta wt1
 txa
 and #7
 beq cl3
 lda wt3                     ; Nachbar
 cmp wt2
 beq cl3
 bcs :+
 inc wt1
 inc wt1
 bne cl3
: dec wt1
cl3: lda wt1
cl2: sta tbc,x
 lda wt2
 sta wt3
 inx
 cpx #64
 bne cl1
 rts
cellh: .repeat 16,i
 .byte i*i/4+i*3
 .endrepeat
cellc: .incbin "pal.bin"
; ---- 5x5 -> 8x8 (Stufe 1)
.macro AVG d,q1,q2
 lda q1
 clc
 adc q2
 ror
 sta d
.endmacro
up2:
.repeat 4,r
.repeat 4,i
 lda bsh+r*5+i
 sta tbh+r*16+i*2
 clc
 adc bsh+r*5+i+1
 ror
 sta tbh+r*16+i*2+1
 lda bsh+r*5+i
 clc
 adc bsh+r*5+i+5
 ror
 sta tbh+r*16+8+i*2
 lda bsh+r*5+i+1
 clc
 adc bsh+r*5+i+5
 ror
 sta tbh+r*16+8+i*2+1
.endrepeat
.endrepeat
 ldx #0
: ldy up2i,x
 lda bsc,y
 sta tbc,x
 inx
 cpx #64
 bne :-
 rts
up2i: .repeat 8,v
 .repeat 8,u
 .byte (v/2)*5+u/2
 .endrepeat
 .endrepeat
; ---- 3x3 -> 8x8 (Stufe 0)
up4:
.repeat 3,i                  ; senkrecht: 8 Zeilen zu 3 Werten in upv
.repeat 2,r
 lda bsh+r*3+i
 sta upv+r*12+i
 AVG upv+r*12+6+i,bsh+r*3+i,bsh+r*3+3+i
 AVG upv+r*12+3+i,bsh+r*3+i,upv+r*12+6+i
 AVG upv+r*12+9+i,upv+r*12+6+i,bsh+r*3+3+i
.endrepeat
.endrepeat
 ldx #0
 ldy #0
up4a:
.repeat 2,i
 lda upv+i,x
 sta tbh+i*4,y
 clc
 adc upv+i+1,x
 ror
 sta tbh+i*4+2,y
 clc
 adc upv+i,x
 ror
 sta tbh+i*4+1,y
 lda tbh+i*4+2,y
 clc
 adc upv+i+1,x
 ror
 sta tbh+i*4+3,y
.endrepeat
 inx
 inx
 inx
 tya
 clc
 adc #8
 tay
 cpy #64
 bne up4a
 lda w_x                     ; Farben: naechster Stuetzwert, Rand ausgefranst
 asl
 asl
 asl
 eor w_y
 sta wt0
 ldx #0
up4b: lda wt0
 clc
 adc #37
 sta wt0
 tay
 lda T_RND,y
 sta wt1
 and #3
 tay
 txa
 clc
 adc up4j,y
 tay
 lda up4i,y
 tay
 lda bsc,y
 cmp #16                     ; Wiese, Wald, Fels...: etwas Koernung
 bcc :+
 bit wt1
 bvc :+
 eor #1
: sta tbc,x
 inx
 cpx #64
 bne up4b
 rts
up4j: .byte 0,64,128,192
up4i: .repeat 4,j            ; je Versatz (0/2) 8x8: (y+r)/4*3+(x+r)/4
 .repeat 8,v
 .repeat 8,u
 .byte ((v+(j/2)*2)/4)*3+(u+(j&1)*2)/4
 .endrepeat
 .endrepeat
 .endrepeat
.segment "LOWBSS"
.segment "CODE"
