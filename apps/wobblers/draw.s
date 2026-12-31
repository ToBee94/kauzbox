; ============================================================ Zeichnen: zwei Bitmaps (Bank 1 $6000/$5C00, Bank 2 $A000/$8000)
.segment "ZEROPAGE"
buf: .res 1                   ; 0 = es wird nach $6000 gezeichnet, 1 = $A000
lx0: .res 2
lx1: .res 2
ly0: .res 1
ly1: .res 1
lp: .res 2
ldx_: .res 1
ldy_: .res 1
lerr: .res 1
lcnt: .res 1
lsy: .res 1
lim: .res 1                   ; 4 = Mehrfarben, 8 = einfarbig
zset: .res 8
zclr: .res 8
vsx: .res 1                   ; Verkleinerung x (Schritte zu 1/2)
vsy: .res 1
vox: .res 2                   ; Bildmitte
vgy: .res 1                   ; Bodenlinie
vmin: .res 2
vmax: .res 2
cam: .res 2
di: .res 1
dth: .res 1
fr0: .res 1
.segment "DATA"
vxl: .res 8
vxh: .res 8
vy: .res 8
vok: .res 8
shspr: .res 17                ; Schatten: x/y der Sprites, $d010
shen: .res 1
shptr: .res 8
shcol: .res 8
shmc: .res 1
shpri: .res 1
mode16: .byte $18             ; $d016
gradon: .byte 0
.segment "CODE"
SPR1 = $5a00                  ; Sprites in Bank 1 ($68) und Bank 2 $8400 ($10)
SPR2 = $8400
bufpg: .byte $60,$a0
scrpg: .byte $5c,$80
; Bank umschalten: das fertige Bild zeigen, dann den anderen Puffer nehmen
flip: ldx buf
 bne fl1
 lda #$c6                     ; Bank 1
 ldy #$78                     ; Schirm $5C00, Bitmap $6000
 bne fl2
fl1: lda #$c5                 ; Bank 2
 ldy #$08                     ; Schirm $8000, Bitmap $A000
fl2: sta $dd00
 sty $d018
 lda mode16
 sta $d016
 lda sprb,x
 sta t0
 ldx #7
fl3: lda shptr,x
 clc
 adc t0
 ldy buf
 bne :+
 sta $5ff8,x
 jmp :++
: sta $83f8,x
: lda shcol,x
 sta $d027,x
 dex
 bpl fl3
 ldx #16
: lda shspr,x
 sta $d000,x
 dex
 bpl :-
 lda shen
 sta $d015
 lda shmc
 sta $d01c
 lda shpri
 sta $d01b
 lda buf
 eor #1
 sta buf
 tax
 lda bufpg,x
 sta k_bmp
 rts
sprb: .byte $68,$10
; Sprite X auf (t0/t1, t2) Bildpunkte, A = Bild; unsichtbar wenn ausserhalb
spron: sta shptr,x
 lda t1
 bmi sp_no
 beq :+
 cmp #1
 bne sp_no
 lda t0
 cmp #90
 bcs sp_no
: txa
 asl
 tay
 lda t0
 sta shspr,y
 lda t2
 sta shspr+1,y
 lda t1
 beq :+
 lda sbit,x
 ora shspr+16
 sta shspr+16
: lda sbit,x
 ora shen
 sta shen
sp_no: rts
sbit: .byte 1,2,4,8,16,32,64,128
sproff: lda #0
 sta shen
 sta shspr+16
 rts
; ------------------------------------------------------------ Stift: A = Farbpaar 1-3 (Mehrfarben) oder 1 (einfarbig), 0 = loeschen
pen: ldx lim
 cpx #8
 beq pn1
 tay
 ldx #3
: lda mcs-1,y
 cpy #0
 bne :+
 lda #0
: and mcm,x
 sta zset,x
 lda mcm,x
 eor #255
 sta zclr,x
 dex
 bpl :--
 rts
pn1: tay
 ldx #7
: lda sbit7,x
 cpy #0
 bne :+
 lda #0
: sta zset,x
 lda sbit7,x
 eor #255
 sta zclr,x
 dex
 bpl :--
 rts
mcs: .byte $55,$aa,$ff
mcm: .byte $c0,$30,$0c,$03
sbit7: .byte 128,64,32,16,8,4,2,1
rowl: .repeat 25,i
 .byte <(i*320)
 .endrepeat
rowh: .repeat 25,i
 .byte >(i*320)
 .endrepeat
; ------------------------------------------------------------ Linie lx0,ly0 - lx1,ly1 (alles im Bild, dx < 256)
line: lda ly0                 ; nie ueber den Rand zeichnen
 cmp #200
 bcc :+
 jsr lclip
 sta ly0
: lda ly1
 cmp #200
 bcc :+
 jsr lclip
 sta ly1
: sec
 lda lx1
 sbc lx0
 tax
 lda lx1+1
 sbc lx0+1
 bcs li1
 ldy lx0                      ; tauschen: immer von links nach rechts
 lda lx1
 sta lx0
 sty lx1
 ldy lx0+1
 lda lx1+1
 sta lx0+1
 sty lx1+1
 ldy ly0
 lda ly1
 sta ly0
 sty ly1
 txa
 eor #255
 tax
 inx
li1: stx ldx_
 ldy #0
 sec
 lda ly1
 sbc ly0
 bcs :+
 eor #255
 adc #1
 dey
: sta ldy_
 sty lsy
 lda ly0
 lsr
 lsr
 lsr
 tay
 lda lx0                      ; Zeiger
 ldx lim
 cpx #8
 beq li2
 and #$fc                     ; Spalte = x/4
 asl
 tax
 lda #0
 rol
 sta lp+1
 txa
 clc
 adc rowl,y
 sta lp
 lda lp+1
 adc rowh,y
 ldy buf
 clc
 adc bufpg,y
 sta lp+1
 lda lx0
 and #3
 tax
 jmp li3
li2: and #$f8
 clc
 adc rowl,y
 sta lp
 lda lx0+1
 adc rowh,y
 ldy buf
 clc
 adc bufpg,y
 sta lp+1
 lda lx0
 and #7
 tax
li3: lda ly0
 and #7
 tay
 lda ldx_
 cmp ldy_
 bcc lv
 sta lcnt                     ; ---- flach
 lsr
 sta lerr
lh1: lda (lp),y
 and zclr,x
 ora zset,x
 sta (lp),y
 lda lcnt
 beq lh9
 dec lcnt
 inx
 cpx lim
 bne :+
 ldx #0
 clc
 lda lp
 adc #8
 sta lp
 bcc :+
 inc lp+1
: sec
 lda lerr
 sbc ldy_
 sta lerr
 bcs lh1
 adc ldx_
 sta lerr
 bit lsy
 bmi lh2
 iny
 cpy #8
 bne lh1
 ldy #0
 jsr lpdn
 jmp lh1
lh2: dey
 bpl lh1
 ldy #7
 jsr lpup
 jmp lh1
lh9: rts
lclip: cmp #240
 lda #0
 bcs :+
 lda #199
: rts
lpdn: clc
 lda lp
 adc #<320
 sta lp
 lda lp+1
 adc #>320
 sta lp+1
 rts
lpup: sec
 lda lp
 sbc #<320
 sta lp
 lda lp+1
 sbc #>320
 sta lp+1
 rts
lv: lda ldy_                  ; ---- steil
 sta lcnt
 lsr
 sta lerr
lv1: lda (lp),y
 and zclr,x
 ora zset,x
 sta (lp),y
 lda lcnt
 beq lh9
 dec lcnt
 bit lsy
 bmi :+
 iny
 cpy #8
 bne :++
 ldy #0
 jsr lpdn
 jmp :++
: dey
 bpl :+
 ldy #7
 jsr lpup
: sec
 lda lerr
 sbc ldx_
 sta lerr
 bcs lv1
 adc ldy_
 sta lerr
 inx
 cpx lim
 bne lv1
 ldx #0
 clc
 lda lp
 adc #8
 sta lp
 bcc lv1
 inc lp+1
 bne lv1
; ------------------------------------------------------------ Welt -> Bild fuer das geladene Wesen
xform: lda sbase              ; sbase*32 - cam
 sta t0
 lda sbase+1
 sta t1
 ldx #5
: asl t0
 rol t1
 dex
 bne :-
 sec
 lda t0
 sbc cam
 sta t0
 lda t1
 sbc cam+1
 sta t1
 ldx snm
 dex
xf1: ldy #0
 lda xh,x
 bpl :+
 dey
: clc
 adc t0
 sta t2
 tya
 adc t1
 ldy vsx
 beq :++
: cmp #$80
 ror
 ror t2
 dey
 bne :-
: sta t3
 clc
 lda t2
 adc vox
 sta vxl,x
 lda t3
 adc vox+1
 sta vxh,x
 bmi xf8
 lda vxl,x                    ; Rand
 cmp vmin
 lda vxh,x
 sbc vmin+1
 bcc xf8
 lda vxl,x
 cmp vmax
 lda vxh,x
 sbc vmax+1
 bcs xf8
 lda yh,x
 ldy vsy
 beq :+
 lsr
: sta t2
 lda vgy
 sec
 sbc t2
 bcc xf8
 sta vy,x
 lda #1
 bne xf9
xf8: lda #0
xf9: sta vok,x
 dex
 bpl xf1
 rts
; Kamera folgt der Mitte des geladenen Wesens. X = Kamerasatz (2 Byte in camt), Y=0: sofort
.segment "DATA"
camt: .res 24
camf: .res 12
.segment "CODE"
follow: stx di
 sty dth
 jsr sdist
 ldx di
 clc
 lda t0
 adc #32
 sta t0
 bcc :+
 inc t1
: lda dth
 beq fo2
 sec                          ; + 1/8 des Abstands
 lda #0
 sbc camf,x
 sta t3
 lda t0
 sbc camt,x
 sta t0
 lda t1
 sbc camt+12,x
 ldy #3
: cmp #$80
 ror
 ror t0
 ror t3
 dey
 bne :-
 sta t1
 clc
 lda t3
 adc camf,x
 sta camf,x
 lda t0
 adc camt,x
 sta camt,x
 lda t1
 adc camt+12,x
 sta camt+12,x
 jmp fo3
fo2: lda t0
 sta camt,x
 lda t1
 sta camt+12,x
fo3: lda camt,x
 sta cam
 lda camt+12,x
 sta cam+1
 rts
; ------------------------------------------------------------ Glied: dth Striche nebeneinander
limb: lda lx0
 sta sv
 lda lx0+1
 sta sv+1
 lda lx1
 sta sv+2
 lda lx1+1
 sta sv+3
 lda ly0
 sta sv+4
 lda ly1
 sta sv+5
 jsr line
lb1: dec dth
 bne :+
 rts
: lda lim                     ; Mehrfarben: Punkte doppelt breit
 cmp #8
 lda ldx_
 bcs :+
 asl
 bcs lb2
: cmp ldy_
 bcs lb2
 inc sv                       ; steil: seitlich
 bne :+
 inc sv+1
: inc sv+2
 bne :+
 inc sv+3
: lda lim
 cmp #8
 beq lb3
 lda dth                      ; ein Punkt zaehlt doppelt
 cmp #1
 beq lb3
 dec dth
 jmp lb3
lb2: inc sv+4
 inc sv+5
lb3: ldx #5
: lda sv,x
 sta svd,x
 dex
 bpl :-
 lda svd
 sta lx0
 lda svd+1
 sta lx0+1
 lda svd+2
 sta lx1
 lda svd+3
 sta lx1+1
 lda svd+4
 sta ly0
 lda svd+5
 sta ly1
 jsr line
 jmp lb1
.segment "DATA"
sv: .res 6
svd: .res 6
.segment "CODE"
; ------------------------------------------------------------ geladenes Wesen zeichnen. pbone/pmus Stifte, tbone Dicke
.segment "ZEROPAGE"
pbone: .res 1
pmus: .res 1
tbone: .res 1
blobr: .res 1                 ; Gelenke: 0 keine, sonst Zeilen
.segment "CODE"
creat: jsr xform
 lda pbone
 jsr pen
 lda #0
 sta di
cr1: ldx di                   ; Knochen
 jsr ismus
 bcs :+
 jsr ends
 bcc :+
 lda tbone
 sta dth
 jsr limb
: inc di
 lda di
 cmp sns
 bne cr1
 lda snmu
 beq cr4
 lda pmus
 jsr pen
 lda #0
 sta di
cr3: ldx di                   ; Muskeln: kurz = dick
 lda mss,x
 pha
 tax
 jsr ends
 pla
 bcc cr5
 tay
 ldx di
 lda sL,y                     ; Anteil am Hub
 sec
 sbc mlo,x
 asl
 bcs :+
 cmp mra,x
 bcc :++
: lda tbone
 bne :++
: lda tbone
 clc
 adc #2
: sta dth
 jsr limb
cr5: inc di
 lda di
 cmp snmu
 bne cr3
cr4: lda blobr
 beq cr9
 lda pbone
 jsr pen
 ldx snm
 dex
: stx di
 lda vok,x
 beq :+
 jsr blob
: ldx di
 dex
 bpl :--
cr9: rts
; Verbindung X Muskel? C=1
ismus: txa
 ldy snmu
 beq im0
im1: cmp mss-1,y
 beq im2
 dey
 bne im1
im0: clc
im2: rts
; Enden der Verbindung X -> Linie, C=0 nicht sichtbar
ends: ldy sa,x
 lda sb,x
 tax
 lda vok,x
 and vok,y
 lsr
 bcc :+
 lda vxl,y
 sta lx0
 lda vxh,y
 sta lx0+1
 lda vy,y
 sta ly0
 lda vxl,x
 sta lx1
 lda vxh,x
 sta lx1+1
 lda vy,x
 sta ly1
: rts
; Gelenk X: kleiner Ball
blob: lda vxl,x
 sta sv
 lda vxh,x
 sta sv+1
 lda vy,x
 sta sv+2
 ldy #0
bl_1: sty sv+3
 lda blobr
 cmp #7
 beq :+
 lda blo5,y
 jmp :++
: lda blo7,y
: cmp #255
 beq bl_9
 sta t0                       ; halbe Breite
 lda sv
 sec
 sbc t0
 sta lx0
 lda sv+1
 sbc #0
 sta lx0+1
 bmi bl_8
 lda sv
 clc
 adc t0
 sta lx1
 lda sv+1
 adc #0
 sta lx1+1
 lda blobr
 lsr
 sta t0
 lda sv+2
 clc
 adc sv+3
 sec
 sbc t0
 sta ly0
 sta ly1
 jsr line
bl_8: ldy sv+3
 iny
 cpy blobr
 bne bl_1
bl_9: rts
blo5: .byte 1,1,1,1,1
blo7: .byte 1,2,2,2,2,2,1
; ------------------------------------------------------------ Fuellen: Farben des ganzen Schirms
; Tabelle ip: Zeilenzahl, Schirmbyte, Farbbyte, ... 0
attr: LDW kp,$5c00
 LDW kq,$8000
 LDW ip2,$d800
at1: ldy #0
 lda (ip),y
 beq at9
 sta t0
 iny
 lda (ip),y
 sta t1
 iny
 lda (ip),y
 sta t2
 clc
 lda ip
 adc #3
 sta ip
 bcc at2
 inc ip+1
at2: ldy #39
: lda t1
 sta (kp),y
 sta (kq),y
 lda t2
 sta (ip2),y
 dey
 bpl :-
 clc                          ; naechste Zeile
 lda kp
 adc #40
 sta kp
 bcc :+
 inc kp+1
 clc
: lda kq
 adc #40
 sta kq
 bcc :+
 inc kq+1
 clc
: lda ip2
 adc #40
 sta ip2
 bcc :+
 inc ip2+1
: dec t0
 bne at2
 jmp at1
at9: rts
; beide Bitmaps leeren
clrall: lda #$60
 jsr :+
 lda #$a0
: sta ca+2
 lda #0
 tax
 ldy #32
ca: sta $6000,x
 inx
 bne ca
 inc ca+2
 dey
 bne ca
 rts
.macro CLRP adr,n             ; n Seiten
 .local l1
 ldx #0
 txa
l1:
 .repeat n,i
 sta adr+i*256,x
 .endrepeat
 inx
 bne l1
.endmacro
; Text ins Bitmap: Zeile, Spalte, Adresse
.macro BMP row,col,adr
 LDW k_s,adr
 ldx #row
 ldy #col
 jsr k_bmprint
.endmacro
; Farbe eines Textfeldes: Zeile X, Spalte Y, Breite t0, Schirmbyte t1, Farb-RAM t2
cfield: lda rl40,x
 sty t3
 clc
 adc t3
 sta kp
 sta kq
 sta ip2
 lda rh40,x
 adc #0
 pha
 clc
 adc #$5c
 sta kp+1
 pla
 pha
 clc
 adc #$80
 sta kq+1
 pla
 clc
 adc #$d8
 sta ip2+1
 ldy t0
 dey
: lda t1
 sta (kp),y
 sta (kq),y
 lda t2
 sta (ip2),y
 dey
 bpl :-
 rts
rl40: .repeat 25,i
 .byte <(i*40)
 .endrepeat
rh40: .repeat 25,i
 .byte >(i*40)
 .endrepeat
; Weite t0/t1 (Punkte, 32 = 1 M) -> dst "12.3"  (Zehntel = x*5/16)
dtxt: .byte "    ",$ff
dist: lda t0
 sta t2
 lda t1
 sta t3
 asl t0
 rol t1
 asl t0
 rol t1
 clc
 lda t0
 adc t2
 sta t0
 lda t1
 adc t3
 ldx #4
: lsr
 ror t0
 dex
 bne :-
 tax
 lda t0
 jsr k_dec                    ; 5 Ziffern rechts, k_num
 ldx #1                       ; k_num[2..3] . [4]
: lda k_num+2,x
 sta dtxt,x
 dex
 bpl :-
 lda dtxt+1
 bne :+
 lda #'0'
 sta dtxt+1
: lda #'.'
 sta dtxt+2
 lda k_num+4
 sta dtxt+3
 LDW k_s,dtxt
 rts
