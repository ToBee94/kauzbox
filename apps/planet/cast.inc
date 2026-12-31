; ============================================================ Voxel-Landschaft. Je Bildspalte von vorn nach hinten, drei Aufloesungen
T_FOG1=VT+$480
T_FOG2=VT+$500
T_LZ=VT+$580
T_LOG=VT+$600
T_EXP=VT+$700
T_SKY=VT+$800
T_SL=VT+$A00
T_SH=VT+$B00
T_RND=VT+$C00
ybs=VT+$D00                  ; je Spalte: oberste gezeichnete Zeile
hzs=VT+$900
plb16=VT+$E00                ; Zellen des Grundstuecks beim Bauen (256)
.segment "ZEROPAGE"
px: .res 3                   ; Ort in Zellen: Bruch, 0-4095
py: .res 3
pz: .res 2                   ; Hoehe
ang: .res 2                  ; Blickrichtung, 65536 = ganz herum; 0 = +y, 90 Grad = +x
fx: .res 3                   ; Blickvektor 8.16 mit Vorzeichen
fy: .res 3
rx: .res 3                   ; rechts
ry: .res 3
dirx: .res 3
diry: .res 3
ddx: .res 3
ddy: .res 3
xf: .res 1
xi: .res 1
yf: .res 1
yi: .res 1
ptr: .res 2
ybuf: .res 1
ytop: .res 1
hz: .res 1
zk: .res 2
camh: .res 1
colp: .res 2
skyp: .res 2
cx: .res 1                   ; Spalte 0-159
hzb: .res 2                  ; Horizont 8.8 links, Schraege je Spalte
hzd: .res 2
fcode: .res 1
crk: .res 1
crd: .res 2
crv: .res 3
dip: .res 1
nearv: .res 1
m0: .res 3
m1: .res 3
.segment "CODE"
; sin: A = Winkel hoch, X = Winkel tief -> m0 (24 Bit mit Vorzeichen, 65536 = 1)
sinus: sta m1+1
 stx m1
 asl m1                      ; 10 Bit: 2 Quadrant, 8 Index
 rol
 rol m1+2
 asl m1
 rol
 rol m1+2
 tax                         ; Index
 lda m1+2
 and #3
 sta m1+2
 lsr
 bcc :+
 txa
 eor #255
 tax
: lda T_SL,x
 sta m0
 lda T_SH,x
 sta m0+1
 lda #0
 sta m0+2
 lda m1+2
 and #2
 beq :+
 sec
 lda #0
 sbc m0
 sta m0
 lda #0
 sbc m0+1
 sta m0+1
 lda #0
 sbc m0+2
 sta m0+2
: rts
.macro MOV2 d,s
 lda s
 sta d
 lda s+1
 sta d+1
.endmacro
.macro MOV3 d,s
 lda s
 sta d
 lda s+1
 sta d+1
 lda s+2
 sta d+2
.endmacro
.macro ASR3 d
 lda d+2
 cmp #$80
 ror d+2
 ror d+1
 ror d
.endmacro
.macro ADD3 d,s
 clc
 lda d
 adc s
 sta d
 lda d+1
 adc s+1
 sta d+1
 lda d+2
 adc s+2
 sta d+2
.endmacro
.macro SUB3 d,s
 sec
 lda d
 sbc s
 sta d
 lda d+1
 sbc s+1
 sta d+1
 lda d+2
 sbc s+2
 sta d+2
.endmacro
; Blickvektoren aus ang
heading: lda ang+1
 ldx ang
 jsr sinus
 MOV3 fx,m0
 lda ang+1
 clc
 adc #$40
 ldx ang
 jsr sinus
 MOV3 fy,m0
 MOV3 rx,m0                  ; rechts = (cos,-sin)
 sec
 lda #0
 sbc fx
 sta ry
 lda #0
 sbc fx+1
 sta ry+1
 lda #0
 sbc fx+2
 sta ry+2
 rts
; dir = F - R*(1/2+1/4+1/32); dd = R*2.5/256
.macro SETDIR d,dd,f,r
 MOV3 d,f
 MOV3 m0,r
 ASR3 m0
 SUB3 d,m0
 MOV3 m1,m0                  ; R/2
 ASR3 m0
 SUB3 d,m0
 ASR3 m0
 ASR3 m0
 ASR3 m0
 SUB3 d,m0
 ADD3 m1,r
 ADD3 m1,r
 lda m1+1
 sta dd
 lda m1+2
 sta dd+1
 cmp #$80
 lda #0
 sbc #0
 eor #$ff
 sta dd+2
.endmacro
render: SETDIR dirx,ddx,fx,rx
 SETDIR diry,ddy,fy,ry
 lda pz+1
 sta camh
 lda #0
 sta cx
 sta colp
 lda #$34                    ; RAM auch unter $D000
 sta 1
; Kruemmung: Parabel ueber zweite Differenz, waechst mit der Hoehe. Der Himmel sinkt mit der Hoehe zusaetzlich (kleiner Planet)
 sec
 lda pz+1
 sbc #40
 bcs :+
 lda #0
: sta crv+2
 lsr
 lsr
 sta crk
 lda crv+2
 sec
 sbc crk
 clc
 adc #64
 sta crk                     ; zweite Differenz in 1/65536*4... je Spalte
 lda crv+2                   ; Himmel tiefer: Hoehe*61/131*7/8 = *0.41
 lsr
 lsr
 sta dip
 lsr
 clc
 adc dip
 sta dip
 lda crv+2
 lsr
 lsr
 lsr
 lsr
 lsr
 clc
 adc dip
 sta dip
 lda #0                      ; Steigung links = -80*k, Wert links = 80*80/2*k = 3200*k
 sta crd
 sta crd+1
 sta crv
 sta crv+1
 sta crv+2
 ldx #80
: sec
 lda crd
 sbc crk
 sta crd
 bcs :+
 dec crd+1
: dex
 bne :--
 lda crk                     ; *3200 = *12.5*256
 sta crv+1
 asl
 rol crv+2
 adc crv+1                   ; *3
 bcc :+
 inc crv+2
 clc
: asl
 rol crv+2
 asl
 rol crv+2
 sta crv+1
rcol: lda cx
 and #3
 clc
 adc #>col0
 sta colp+1
 ldx cx                      ; Horizont dieser Spalte
 lda hzb+1
 clc
 adc crv+2
 sta hz
 ldy #0
 lda crd+1
 bpl :+
 dey
: clc
 lda crv
 adc crd
 sta crv
 lda crv+1
 adc crd+1
 sta crv+1
 tya
 adc crv+2
 sta crv+2
 clc
 lda crd
 adc crk
 sta crd
 bcc :+
 inc crd+1
: 
 clc
 lda hzb
 adc hzd
 sta hzb
 lda hzb+1
 adc hzd+1
 sta hzb+1
 lda hz
 clc
 adc dip
 cmp #100
 bcc :+
 lda #100
: sta hzs,x
 sta skyp
 sec
 lda #<(T_SKY+100)
 sbc skyp
 sta skyp
 lda #>(T_SKY+100)
 sbc #0
 sta skyp+1
 clc
 lda px
 adc dirx+1
 sta xf
 lda px+1
 adc dirx+2
 sta xi
 clc
 lda py
 adc diry+1
 sta yf
 lda py+1
 adc diry+2
 sta yi
 lda #160
 sta ybuf
 lda #0
 sta zk
 sta ptr
.macro CAST lv,kend,fog
.local lp,above,skip,draw,off,norm,fill,wnd,w1
lp: clc
 lda xf
 adc dirx+1
 sta xf
 lda xi
 adc dirx+2
 sta xi
 and #63
 tay
 clc
 lda yf
 adc diry+1
 sta yf
 lda yi
 adc diry+2
 sta yi
.if lv<2
 and #63
 ora #$80
 sta ptr+1
.else
 lsr
 and #31
 ora #$c0
 sta ptr+1
 lda #0
 ror
 sta ptr
.endif
 lda (ptr),y
 cmp camh
 jcs above
 eor #$ff
 adc camh
 tax
 lda T_LOG,x
 ldx zk
 adc T_LZ,x
 bcs skip
 tax
 lda T_EXP,x
 adc hz
 bcs skip
 cmp ybuf
 bcs skip
draw: sta ytop
 tya
 ora #64
 tay
 lda (ptr),y
.ifnblank fog
 tax
 lda fog,x
.endif
.if lv<2
 cmp #14*8
 bcc norm
 cmp #15*8
 bcc wnd
norm:
.endif
 ldy ybuf
fill: dey
 sta (colp),y
 cpy ytop
 bne fill
 sty ybuf
 cpy #0
 jeq rsky
.if lv<2
 jmp skip
wnd: jsr windows
.endif
skip: ldx zk
 inx
 stx zk
 cpx #kend
 bne lp
 beq off
above: sbc camh
 tax
 lda T_LOG,x
 ldx zk
 clc
 adc T_LZ,x
 bcs w1
 tax
 lda hz
 sec
 sbc T_EXP,x
 bcs :+
w1: lda #0
: cmp ybuf
 bcs skip
 bcc draw
off:
.endmacro
 CAST 0,NZ0
 lda #$80
 sta ptr
 lsr xi
 ror xf
 lsr yi
 ror yf
 CAST 1,NZ1
 lsr xi
 ror xf
 lsr yi
 ror yf
 lda nearv                    ; beim Bauen liegt Programm im Fenster 2
 jne rsky
 CAST 2,NZ2-6,T_FOG1
 CAST 2,NZ2,T_FOG2
rsky: ldy ybuf
 ldx cx
 tya
 sta ybs,x
 beq rs9
 dey
: lda (skyp),y
 sta (colp),y
 dey
 cpy #255
 bne :-
rs9: ADD3 dirx,ddx
 ADD3 diry,ddy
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
 jmp rcol
: lda #$35
 sta 1
 rts
; hohe Bauteile bekommen Fensterreihen, je Zelle anders. A = Code
windows: sta fcode
 lda xi
 asl
 asl
 asl
 eor yi
 tax
 lda T_RND,x
 and #3
 asl
 asl
 asl
 adc #<winp
 sta wn1+1
 lda #>winp
 adc #0
 sta wn1+2
 lda ybuf
 sec
 sbc ytop
 tax                         ; Zeilen von oben gezaehlt
 ldy ybuf
wn0: dey
 dex
 stx zk+1
 txa
 and #7
 tax
wn1: lda winp,x
 bne :+
 lda fcode
: sta (colp),y
 ldx zk+1
 cpy ytop
 bne wn0
 sty ybuf
 rts
winp: .byte 14*8+6,0,127,127,0,0,0,0
 .byte 14*8+6,0,0,0,0,127,127,0
 .byte 14*8+6,0,112,112,0,0,112,0
 .byte 14*8+6,0,127,127,0,127,127,0
