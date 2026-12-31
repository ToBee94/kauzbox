; ============================================================ Fliegen, Landen, Himmel, Anzeige
.segment "ZEROPAGE"
spd: .res 1                  ; Zellen je Bild /256
turn: .res 2                 ; Drehung je Bild (65536 = ganz herum)
vz: .res 2                   ; Steigen 8.8
gnd: .res 1                  ; Boden unter der Kamera
nf: .res 1                   ; vergangene Bilder
frl: .res 1
plx: .res 1                  ; Grundstueck unter uns
ply: .res 1
mode: .res 1                 ; 0 fliegen 1 gelandet (bau)
msgt: .res 1                 ; Meldung noch so lange
gox: .res 1                  ; Ziel des Angebots
goy: .res 1
goon: .res 1
own: .res 1                  ; 0 frei 1 meins 2 anderes
.segment "CODE"
; m0 (16 Bit mit Vorzeichen) * A / 256 -> m1 mit Vorzeichen
fmul: sta wt0
 lda #0
 sta m1
 sta m1+1
 lda m0+1
 sta wt1
 bpl :+
 jsr neg0
: ldx #8
fm1: lsr wt0
 bcc :+
 clc
 lda m1
 adc m0
 sta m1
 lda m1+1
 adc m0+1
 sta m1+1
: ror m1+1
 ror m1
 dex
 bne fm1
 lda wt1
 bpl :+
 sec
 lda #0
 sbc m1
 sta m1
 lda #0
 sbc m1+1
 sta m1+1
: rts
neg0: sec
 lda #0
 sbc m0
 sta m0
 lda #0
 sbc m0+1
 sta m0+1
 rts
.macro MOVEP p,f             ; p += f * spd * nf
 MOV2 m0,f+1
 lda spd
 jsr fmul
 ldy #0
 lda m1+1
 bpl :+
 dey
: sty wt1
 ldx nf
: clc
 lda p
 adc m1
 sta p
 lda p+1
 adc m1+1
 sta p+1
 lda p+2
 adc wt1
 and #15
 sta p+2
 dex
 bne :-
.endmacro
; 16-Bit-Wert X (zp) um A/256 seiner selbst Richtung 0: v -= v/8
decay: lda 1,x
 sta m0+1
 lda 0,x
 ldy #3
: lsr m0+1
 ror
 dey
 bne :-
 sta m0
 lda 1,x
 bpl :+
 lda m0+1
 ora #$e0
 sta m0+1
: sec
 lda 0,x
 sbc m0
 sta 0,x
 lda 1,x
 sbc m0+1
 sta 1,x
 rts
; zp-Wert X += A (mit Vorzeichen)
addsx: ldy #0
 ora #0
 bpl :+
 dey
: clc
 adc 0,x
 sta 0,x
 tya
 adc 1,x
 sta 1,x
 rts
ground: lda py+1             ; Hoehe unter der Kamera
 and #63
 ora #$80
 sta ptr+1
 lda #0
 sta ptr
 lda px+1
 and #63
 tay
 lda (ptr),y
 sta gnd
 rts
flystep: lda k_frm
 sec
 sbc frl
 bne :+
 lda #1
: cmp #7
 bcc :+
 lda #6
: sta nf
 lda k_frm
 sta frl
 ldx nf
fs1: stx wt3
 ldx #turn
 jsr decay
 ldx #vz
 jsr decay
 lda k_joy
 lsr
 bcc :+
 ldx #vz                     ; hoch = Nase runter
 pha
 lda #256-18
 jsr addsx
 pla
: lsr
 bcc :+
 ldx #vz
 pha
 lda #18
 jsr addsx
 pla
: lsr
 bcc :+
 ldx #turn
 pha
 lda #256-30
 jsr addsx
 pla
: lsr
 bcc :+
 ldx #turn
 pha
 lda #30
 jsr addsx
 pla
: lsr
 lda spd
 bcc :+
 cmp #230                    ; Gas
 bcs :++
 adc #3
 bne :++
: cmp #70
 bcc :+
 sbc #1
: sta spd
 clc
 lda ang
 adc turn
 sta ang
 lda ang+1
 adc turn+1
 sta ang+1
 clc
 lda pz
 adc vz
 sta pz
 lda pz+1
 adc vz+1
 sta pz+1
 cmp #210
 bcc :+
 lda #210
 sta pz+1
: ldx wt3
 dex
 bne fs1
 jsr heading
 MOVEP px,fx
 MOVEP py,fy
 jsr ground                  ; Bodenkontakt
 clc
 adc #5
 cmp pz+1
 bcc fs3
 sta pz+1
 lda k_joy
 and #1
 beq :+
 lda #1
 sta mode
: lda vz+1
 bpl fs3
 lda #0
 sta vz
 sta vz+1
fs3: lda turn                ; Schraeglage: Steigung je Spalte = Drehung/4
 sta hzd
 lda turn+1
 ldx #2
: cmp #$80
 ror
 ror hzd
 dex
 bne :-
 sta hzd+1
 lda vz+1                    ; Nase: Horizont = 46 + vz*22
 sta m0+1
 lda vz
 sta m0
 lda #88
 jsr fmul
 lda m1
 ldx #6                      ; *64
: asl
 rol m1+1
 dex
 bne :-
 ldx m1+1
 txa
 clc
 adc #46
 cmp #100                    ; negativ oder zu gross
 bcc :+
 lda #2
: sta hzb+1
 lda #0
 sta hzb
 lda hzd                     ; - 80*hzd
 sta m0
 lda hzd+1
 sta m0+1
 ldx #80
: sec
 lda hzb
 sbc m0
 sta hzb
 lda hzb+1
 sbc m0+1
 sta hzb+1
 dex
 bne :-
 rts
; ---- Grundstueck unter uns: plx,ply, own, Name
herenow: lda px+2
 sta wt0
 lda px+1
 jsr sh4
 sta wt2
 lda py+2
 sta wt0
 lda py+1
 jsr sh4
 cmp ply
 bne :+
 ldx wt2
 cpx plx
 jeq hn9
: sta ply
 lda wt2
 sta plx
hereupd: ldx plx             ; neu lesen und anzeigen
 lda ply
 jsr plotix
 bne :+
 sta own
 jsr melnat
 jmp hudplot
: jsr platadr
 inc ptr+1                   ; Kopf: 288 Grundhoehe, Besitz, Name 12
 lda #33
 sta ptr
 lda #13
 jsr dmalen
 DMA rowner,wt3
 lda rowner
 sta own
 dec ptr+1
 lda #0
 sta ptr
 lda #16
 jsr dmalen
 DMA mel,wt3
 ldx #15
: lda mel,x
 lsr
 lsr
 lsr
 lsr
 eor mel,x
 and #15
 sta mel,x
 dex
 bpl :-
 jmp hudplot
hn9: rts
sh4: lsr wt0
 ror
 lsr wt0
 ror
 lsr wt0
 ror
 lsr wt0
 ror
 rts
melnat: ldx #15              ; Melodie der Wildnis: aus Ort gewuerfelt
: txa
 lsr
 eor plx
 asl
 asl
 adc ply
 tay
 txa
 and #3
 cmp #3
 beq :+
 lda T_RND,y
 and #15
 .byte $2c
: lda #15
 sta mel,x
 dex
 bpl :--
 rts
; ---- Anzeige
hudplot: HUD 1,1,12,t_gs
 lda #7
 sta k_col
 lda plx
 ldx #0
 jsr k_dec
 LDW k_s,k_num+2
 lda #1
 ldy #11
 jsr hud
 lda ply
 ldx #0
 jsr k_dec
 LDW k_s,k_num+2
 lda #1
 ldy #15
 jsr hud
 ldx own
 lda ownc,x
 sta k_col
 lda ownl,x
 sta k_s
 lda ownh,x
 sta k_s+1
 cpx #0
 beq :+
 LDW k_s,rname
: lda #1
 ldy #19
 jmp hud
ownc: .byte 13,7,10
ownl: .byte <t_frei
ownh: .byte >t_frei
t_gs: .byte "PARZELLE     .                 ",$ff
t_frei: .byte "WILDNIS     ",$ff
; Balken: A Wert 0-255, X Zeile, Y Spalte
gauge: stx wt2
 sty wt3
 lsr
 lsr
 lsr
 sta wt0                     ; 0-31: 4 Felder zu 8
 ldx #0
ga1x: lda wt0
 beq :+
 cmp #8
 bcc :++
 sbc #8
 sta wt0
 lda #79
 bne :+++
: lda #0
 beq :++
: pha
 lda #0
 sta wt0
 pla
 clc
 adc #71
: sta gbuf,x
 inx
 cpx #4
 bne ga1x
 lda #255
 sta gbuf+4
 LDW k_s,gbuf
 lda wt2
 ldy wt3
 jmp hud
hudbars: lda #13
 sta k_col
 lda spd
 ldx #2
 ldy #7
 jsr gauge
 lda #14
 sta k_col
 lda pz+1
 ldx #2
 ldy #20
 jmp gauge
hudstat: HUD 2,1,0,t_l31
 HUD 2,1,12,t_tempo
 HUD 2,14,12,t_hoehe
 HUD 4,1,11,t_hilfe
 rts
t_tempo: .byte "TEMPO",$ff
t_hoehe: .byte "H\HE",$ff
t_hilfe: .byte "FEUER GAS  GANZ RUNTER LANDEN",$ff
; Meldung (k_s, Farbe k_col) in Zeile 3
say: lda #3
 ldy #1
 jsr hud
 lda #0
: cpy #33                    ; Rest loeschen
 bcs :+
 sty dp_y
 pha
 LDW k_s,t_leer
 lda #3
 ldy dp_y
 jsr hud
 pla
 jmp :-
: lda #250
 sta msgt
 rts
t_leer: .byte " ",$ff
; ---- Himmel: Sterne ins Bitmap, Monde als Sprites, an der Landschaft abgeschnitten
sky: ldx #NSTAR-1
sk1: stx wt3
 sec                         ; Winkel/256
 lda #0
 sbc ang
 sta m0
 lda starx,x
 sbc ang+1
 sta m0+1
 jsr ang2x
 bcs sk2
 tax                         ; Spalte
 lda hzs,x
 ldy wt3
 sec
 sbc stary,y
 bcc sk2
 cmp #160
 bcs sk2
 cmp ybs,x
 bcs sk2
 jsr star
sk2: ldx wt3
 dex
 bpl sk1
 rts
; m0 = Winkelabstand -> A = Spalte 0-159; C=1 ausserhalb. (x = 80 + a*3/256)
ang2x: lda m0
 asl
 sta m1
 lda m0+1
 rol
 sta m1+1                    ; *2
 lda m0
 clc
 adc m1
 lda m0+1
 adc m1+1
 sta m1
 lda m0+1                    ; |a| < 32 (von 256)
 clc
 adc #28
 cmp #56
 bcs :+
 lda m1
 clc
 adc #80
 cmp #160
: rts
; X Spalte, A Zeile: gelber Punkt
star: sta wt0
 stx wt1
 lsr
 lsr
 lsr
 tay
 lda st40l,y
 sta ptr
 lda st40h,y
 ldy dp_back
 ora dp_bo,y
 sta ptr+1
 lda wt0
 and #7
 sta wt2
 lda wt1
 and #$fc
 asl
 bcc :+
 inc ptr+1
 clc
: ora wt2
 tay
 txa
 and #3
 tax
 lda (ptr),y
 ora stbit,x
 sta (ptr),y
 rts
stbit: .byte $c0,$30,$0c,$03
st40l: .repeat 20,i
 .byte <(i*320)
 .endrepeat
st40h: .repeat 20,i
 .byte >(i*320)
 .endrepeat
NSTAR=40
starx: .repeat NSTAR,i
 .byte (i*97+13)&255
 .endrepeat
stary: .repeat NSTAR,i
 .byte 34+((i*i*7+i*31)&63)
 .endrepeat
; Monde: Sprites 0/1, Richtung MOONA
MOONA=$42
moons: ldx #1
mo1: stx wt3
 sec
 lda #0
 sbc ang
 sta m0
 lda moona,x
 sbc ang+1
 sta m0+1
 jsr ang2x
 ldx wt3
 jcs mo8
 cmp #150
 jcs mo8
 sta wt1                     ; linke Spalte
 tay
 lda hzs+5,y
 sec
 sbc moony,x
 jcc mo8
 sta wt2                     ; obere Zeile
 lda wt1                     ; Sprite-x = 24 + Spalte*2
 asl
 sta mx,x
 lda #0
 rol
 sta mxh,x
 lda mx,x
 clc
 adc #24
 sta mx,x
 bcc :+
 inc mxh,x
: lda wt2
 clc
 adc #51
 sta my,x
; Form kopieren und je Spalte abschneiden
 lda dp_back
 asl
 ora wt3
 clc
 adc #$e4
 sta mp,x
 tay
 lda #0
 sta ptr
 tya                         ; $4000+p*64
 lsr
 ror ptr
 lsr
 ror ptr
 clc
 adc #$40
 sta ptr+1
 lda moonsrc,x
 sta mo3+1
 ldy #62
mo3: lda moond,y
 sta (ptr),y
 dey
 bpl mo3
 ldx #0                      ; 12 Doppelpunkte
mo4: txa
 clc
 adc wt1
 tay
 lda ybs,y
 sec
 sbc wt2
 bcs :+
 lda #0
: cmp #21
 bcs mo6
 sta wt0                     ; ab dieser Zeile leer: Byte = Zeile*3 + x/4
 asl
 adc wt0
 sta wt0
 txa
 lsr
 lsr
 clc
 adc wt0
 tay
 txa
 and #3
 stx m1
 tax
mo5: lda (ptr),y
 and momask,x
 sta (ptr),y
 iny
 iny
 iny
 cpy #63
 bcc mo5
 ldx m1
mo6: inx
 cpx #12
 bne mo4
 ldx wt3
 jmp mo9
mo8: lda #0
 sta my,x
mo9: dex
 jpl mo1
 rts
momask: .byte $3f,$cf,$f3,$fc
moona: .byte MOONA-5,MOONA+7
moony: .byte 58,64
moonsrc: .byte <moond,<(moond+64)
mx: .res 2
mxh: .res 2
my: .res 2
mp: .res 2
dp_flip:
 lda mxh
 beq :+
 lda #1
: ldx mxh+1
 beq :+
 ora #2
: ora #$0c                   ; Karte und Punkt rechts
 sta $d010
 lda mx
 sta $d000
 lda my
 sta $d001
 lda mx+1
 sta $d002
 lda my+1
 sta $d003
 lda dp_show
 bne :+
 lda mp
 sta $5ff8
 lda mp+1
 sta $5ff9
 rts
: lda mp
 sta $7ff8
 lda mp+1
 sta $7ff9
 rts
dp_split: rts
; Sprites einrichten: 0/1 Monde gelb, 2 Karte, 3 Standort
sprinit: lda #0
 sta my
 sta my+1
 sta $d01c
 sta $d01b
 lda #$0c
 sta $d017
 sta $d01d
 lda #7
 sta $d027
 sta $d028
 sta $d02a
 lda #5
 sta $d029
 lda #$e8
 sta $5ffa
 sta $7ffa
 lda #$e9
 sta $5ffb
 sta $7ffb
 lda #24
 sta $d004
 lda #212
 sta $d005
 ldx #62
 lda #0
: sta $7a40,x
 dex
 bpl :-
 lda #$80
 sta $7a40
 ldx #62
: lda mapbits,x
 sta $7a00,x
 dex
 bpl :-
 lda #15
 sta $d015
 rts
; Standort auf der Karte: 24x21 Punkte zu 2x2
mapdot: lda plx              ; *24/256*2 = *48/256
 lsr
 lsr
 lsr
 lsr
 sta wt0
 asl
 adc wt0                     ; /16*3
 clc
 adc #24
 sta $d006
 lda ply                     ; *42/256
 lsr
 lsr
 lsr
 lsr
 lsr
 sta wt0
 asl
 asl
 adc wt0                     ; /32*5
 adc #212
 sta $d007
 lda k_frm
 and #16
 beq :+
 lda #6
: ora #1
 sta $d02a
 rts

rowner: .byte 0
rname: .res 12
 .byte $ff
gbuf: .res 5
mel: .res 16
upv=low4                     ; 24 Byte
moond=low4+128               ; 128
mapbits=low4+256             ; 64
