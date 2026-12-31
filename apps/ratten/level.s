; Stadt laden, Karten, Ratten aussetzen
loadlev: lda #$0b
 sta $d011
 sei
 lda #0
 sta snew
 sta slist
 sta snum
 sta mi
 sta mend
 sta $d015
 cli
 lda level
 asl
 tax
 lda LVA,x                   ; REU-Adresse = $010000 + (Lage - town)
 sec
 sbc #<town
 sta k_r
 lda LVA+1,x
 sbc #>town
 sta k_r+1
 lda #1
 sta k_r+2
 LDW k_c,RC
 LDW k_n,$0c00
 jsr k_fetch
 LDW s0,RC
 LDW d0,BMP
lz1: ldy #0                  ; entpacken bis $C3F0
 lda (s0),y
 inc s0
 bne :+
 inc s0+1
: tax
 bmi lz3
 inx
lz2: lda (s0),y
 sta (d0),y
 iny
 dex
 bne lz2
 tya
 jsr adds0
 jmp lz5
lz3: and #$7f
 clc
 adc #3
 tax
 lda (s0),y
 sta t0
 iny
 lda d0
 sec
 sbc t0
 sta q
 lda (s0),y
 sta t0
 lda d0+1
 sbc t0
 sta q+1
 lda #2
 pha
 clc
 pla
 adc s0
 sta s0
 bcc :+
 inc s0+1
: ldy #0
: lda (q),y
 sta (d0),y
 iny
 dex
 bne :-
lz5: tya
 clc
 adc d0
 sta d0
 bcc :+
 inc d0+1
: lda d0+1
 cmp #$c3
 bne lz1
 lda d0
 cmp #$f0
 bne lz1
 ldx #0                      ; Tafeln: ringsum Mauer
: .repeat 8,i
 lda #128
 sta MT+i*256,x
 lda #254
 sta MG+i*256,x
 lda #0
 sta MF+i*256,x
 .endrepeat
 inx
 bne :-
 LDW s0,$bcc0                ; Farben
 LDW pt,$bcc0+920            ; Arten
 ldx #1
ll1: lda RWL,x
 sta p
 sta q
 sta qo
 lda RWH,x
 clc
 adc #>MC
 sta p+1
 lda RWH,x
 ora #>MT
 sta q+1
 lda RWH,x
 clc
 adc #>MG
 sta qo+1
 lda ROWL-1,x
 sta d0
 lda ROWH-1,x
 sta d0+1
 ldy #39
ll2: lda (s0),y
 sta (p),y
 sta (d0),y
 lda (pt),y
 sta (q),y
 and #$c0
 cmp #$40
 bne :+
 lda #44
 sta (qo),y
: dey
 bpl ll2
 lda #40
 jsr adds0
 lda pt
 clc
 adc #40
 sta pt
 bcc :+
 inc pt+1
: inx
 cpx #24
 bne ll1
 lda #0                      ; Fusszeilen
 tax
: sta BMP+23*320,x
 sta BMP+23*320+$100,x
 sta BMP+23*320+$180,x
 inx
 bne :-
 ldx #39
: lda #$f0
 sta SCR+23*40,x
 lda #$b0
 sta SCR+24*40,x
 dex
 bpl :-
 ldx #7
: lda #$70
 sta SCR+23*40+5,x
 dex
 bpl :-
 lda #$70
 sta SCR+24*40+39
 LDW k_s,txw
 ldx #23
 ldy #1
 jsr k_bmprint
 ldx level
 lda LVGL,x
 sta gol
 lda LVGH,x
 sta goh
 lda gol                     ; je Handy (hoechstens 6) 1/32 mehr
 sta t0
 lda goh
 ldx #5
: lsr
 ror t0
 dex
 bne :-
 ldx #15
 ldy #6
ll8: lda k_np,x
 beq :+
 dey
 bmi :++
 lda gol
 clc
 adc t0
 sta gol
 bcc :+
 inc goh
: dex
 bpl ll8
: lda goh
 tax
 lda gol
 jsr k_dec
 ldx #0
: lda k_num,x
 bne :+
 inx
 bne :-
: txa
 clc
 adc #<k_num
 sta k_s
 lda #>k_num
 adc #0
 sta k_s+1
 ldx #23
 ldy #14
 jsr k_bmprint
 LDW k_s,txsl
 ldx #23
 ldy #12
 jsr k_bmprint
 LDW k_s,txmo
 ldx #24
 ldy #0
 jsr k_bmprint
 LDW k_s,txso
 ldx #24
 ldy #39
 jsr k_bmprint
 ldx #1                      ; Punktlinie des Zeitbalkens
: lda BC8L,x
 sta q
 lda BC8H,x
 sta q+1
 ldy #3
 lda #$11
 sta (q),y
 inx
 cpx #39
 bne :-
 ldx #0                      ; Wasserzellen sammeln
 ldy #0
ll3: tya
 lsr
 lsr
 lsr
 sta t0
 stx t1
 ldx t0
 lda RWL+1,x
 sta p
 lda RWH+1,x
 ora #>MT
 sta p+1
 ldx t1
 sty t2
 ldy #39
ll4: lda (p),y
 cmp #32
 bne ll5
 cpx #252
 beq ll5
 lda C8L,y
 sty t1
 ldy t2
 clc
 adc BLO,y
 sta WLL,x
 ldy t1
 lda C8H,y
 ldy t2
 adc BHI,y
 sta WLH,x
 ldy t1
 inx
ll5: dey
 bpl ll4
 lda t2
 clc
 adc #8
 tay
 cmp #184
 bne ll3
 stx wcnt
 lda #0                      ; Stand
 sta drl
 sta drh
 sta tpos
 sta tpos+1
 sta dawn
 sta densi
 sta evt
 sta spln
 lda #$ff
 sta dlast
 sta dlast+1
 sta hudt
 ldx #3
: lda #0
 sta splt,x
 dex
 bpl :-
 ldx level
 lda LVT,x
 sta tper
 sta tcnt
 lda LVP,x
 sta npag
 lsr
 sta hpag
 ldx #0
 lda #$ff
: .repeat 16,i
 sta RY+i*256,x
 .endrepeat
 inx
 bne :-
 ldy level
 ldx #NP-1                   ; alle Pfeifer an den Start
: lda LVX,y
 sta pxl,x
 lda LVXH,y
 sta pxh,x
 lda LVY,y
 sta pyy,x
 lda #0
 sta pan,x
 sta pfa,x
 sta pst,x
 sta pph,x
 sta pld,x
 sta psl,x
 sta psh,x
 dex
 bpl :-
 lda level
 asl
 asl
 tay
 ldx #0
: lda LEK,y
 sta ekd,x
 lda LEX,y
 asl
 asl
 asl
 pha
 lda #0
 rol
 sta exh,x
 pla
 ora #4
 sta exl,x
 lda LEY,y
 asl
 asl
 asl
 ora #4
 sta eyy,x
 lda #2
 sta edi,x
 lda #0
 sta ecd,x
 sta eal,x
 iny
 inx
 cpx #4
 bne :-
 jsr gnawmap
 lda #$3b
 sta $d011
 rts
adds0: clc
 adc s0
 sta s0
 bcc :+
 inc s0+1
: rts
; ------------------------------------------------------------ Ratten aussetzen
spawn: lda #0
 sta t4
sw_1: lda t4
 ora #>RC
 sta sa1+2
 eor #>RC^>RY
 sta sa2+2
 eor #>RY^>RB
 sta sa3+2
 ldx #0
sw_2: jsr rand
 and #63
 cmp #40
 bcs sw_2
 sta oc
 jsr rand
 cmp #184
 bcs sw_2
 sta oy
 tay
 lda oc
 ora CLO,y
 sta p
 lda CHI,y
 ora #>MT
 sta p+1
 ldy #0
 lda (p),y
 cmp #1
 bne sw_2
 jsr rand
 and #$3f
 sta ob
 ldy oy
 lda BLO,y
 ldy oc
 clc
 adc C8L,y
 sta q
 lda C8H,y
 ldy oy
 adc BHI,y
 sta q+1
 ldy ob
 lda BITM,y
 sta t0
 lda oy
 and #7
 tay
 lda (q),y
 and t0
 bne sw_2
 lda (q),y
 ora t0
 sta (q),y
 lda oc
sa1: sta RC,x
 lda oy
sa2: sta RY,x
 lda ob
sa3: sta RB,x
 inx
 bne sw_2
 jsr k_frame                 ; Seite fuer Seite: sie quellen heraus
 jsr k_frame
 inc t4
 lda t4
 cmp npag
 jne sw_1
 rts
; ------------------------------------------------------------ Karten
; Kasten Zeilen t0..t1, Spalten 2-37 leeren
box_: sta bxc
 stx t0
 sty t1
bo1: ldx t0
 lda ROWL,x
 sta d0
 lda ROWH,x
 sta d0+1
 lda BR8L,x
 sta q
 lda BR8H,x
 sta q+1
 ldy #35
 lda bxc
: sta (d0),y
 dey
 bpl :-
 lda d0
 clc
 adc #2
 sta d0
 bcc :+
 inc d0+1
: ldy #35
 lda bxc
: sta (d0),y
 dey
 bpl :-
 lda ROWL,x                  ; Spalten 0,1 bleiben Stadt
 sta d0
 lda ROWH,x
 sta d0+1
 txa
 pha
 lda RWL+1,x
 sta p
 lda RWH+1,x
 clc
 adc #>MC
 sta p+1
 ldy #1
: lda (p),y
 sta (d0),y
 dey
 bpl :-
 lda q
 clc
 adc #16
 sta q
 bcc :+
 inc q+1
: ldy #0
 tya
: sta (q),y
 iny
 bne :-
 inc q+1
 ldy #31
: sta (q),y
 dey
 bpl :-
 pla
 tax
 inc t0
 cpx t1
 bne bo1
 rts
BR8L: .repeat 25,i
 .byte <(BMP+i*320)
.endrepeat
BR8H: .repeat 25,i
 .byte >(BMP+i*320)
.endrepeat
bxc: .byte 0
; Text k_s mittig in Zeile X, Farbe A (Schirmbyte)
center: sta t2
 stx t0
 ldy #255
: iny
 lda (k_s),y
 bpl :-
 sty t1
 lda #40
 sec
 sbc t1
 lsr
 pha
 ldx t0
 lda ROWL,x
 sta d0
 lda ROWH,x
 sta d0+1
 pla
 pha
 tay
 lda t1
 beq ce9
 ldx t1
 lda t2
: sta (d0),y
 iny
 dex
 bne :-
 pla
 tay
 ldx t0
 jmp k_bmprint
ce9: pla
 rts
.macro LINE row,colour,adr
 LDW k_s,adr
 lda #colour
 ldx #row
 jsr center
.endmacro
card: lda #$f0
 ldx #4
 ldy #18
 jsr box_
 lda level
 clc
 adc #'1'
 sta txst+6
 LINE 5,$c0,txst
 ldx level
 lda LNL,x
 sta k_s
 lda LNH,x
 sta k_s+1
 lda #$70
 ldx #6
 jsr center
 ldx #0                      ; "700 VON 2048 RATTEN"
 lda gol
 ldx goh
 jsr k_dec
 ldy #255
 ldx #4
 jsr cpnum
 LDW k_s,txvon
 jsr cptxt
 sty t3
 lda #0
 ldx npag
 jsr k_dec
 ldy t3
 jsr cpnum
 LDW k_s,txrat
 jsr cptxt
 lda #$ff
 iny
 sta txt,y
 LINE 8,$10,txt
 LINE 9,$f0,txvor
 lda level
 bne :+
 LINE 11,$f0,h11
 LINE 12,$70,h12
 LINE 13,$a0,h13
 LINE 14,$80,h14
 LINE 15,$30,h15
 jmp cd3
: cmp #1
 bne :+
 LINE 11,$f0,h21
 LINE 13,$c0,h22
 LINE 14,$c0,h23
 jmp cd3
: cmp #2
 bne :+
 LINE 11,$80,h31
 LINE 12,$80,h32
 LINE 14,$e0,h33
 LINE 15,$e0,h34
 jmp cd3
: LINE 11,$f0,h41
 LINE 13,$c0,h42
 LINE 14,$c0,h43
cd3: LINE 17,$d0,txlos
waitf: lda #0
 sta fram
wf1: jsr k_frame
 jsr k_players
 inc fram
 jsr water
: jsr k_evget
 bcs :-
 lda k_joy
 beq :+
 lda #1
 sta usedj
: lda k_new
 ldx #15
: ora k_pnew,x
 dex
 bpl :-
 and #$30
 beq wf1
 rts
; Zahl aus k_num ohne Leerzeichen an txt anhaengen (Y = letzte Stelle)
cpnum: ldx #0
: lda k_num,x
 bmi cp9
 beq :+
 iny
 sta txt,y
: inx
 bne :--
cp9: rts
cptxt: sty t4
 ldy #0
: lda (k_s),y
 bmi :+
 iny
 sty t1
 inc t4
 ldy t4
 sta txt,y
 ldy t1
 bne :-
: ldy t4
 rts
lostcard: lda #2
 sta evt
 lda #$f0
 ldx #7
 ldy #15
 jsr quiet
 LINE 8,$70,tl1
 LINE 10,$f0,tl2
 LINE 11,$f0,tl3
 LINE 14,$d0,tl4
 jmp waitf
woncard: lda #5
 sta evt
 lda #$f0
 ldx #5
 ldy #17
 jsr quiet
 LINE 6,$70,tw1
 ldx level
 lda twl,x
 sta k_s
 lda twh,x
 sta k_s+1
 lda #$f0
 ldx #8
 jsr center
 ldx level
 lda twl+4,x
 sta k_s
 lda twh+4,x
 sta k_s+1
 lda #$f0
 ldx #9
 jsr center
; beste Pfeifer: hoechstens 4 Zeilen
 lda #11
 sta t4
wo1: lda #0
 sta s0
 sta s0+1
 lda #255
 sta t3
 ldx #NP-1
wo2: lda pon,x
 beq :+
 lda psl,x
 cmp s0
 lda psh,x
 sbc s0+1
 bcc :+
 lda psl,x
 ora psh,x
 beq :+
 lda psl,x
 sta s0
 lda psh,x
 sta s0+1
 stx t3
: dex
 bpl wo2
 ldx t3
 bmi wo9
 lda pco,x
 asl
 asl
 asl
 asl
 sta bxc
 txa
 pha
 lda #0
 ldy #23
: sta txt,y
 dey
 bpl :-
 cpx #0
 beq wo4
 dex
 txa
 asl
 asl
 asl
 tax
 ldy #0
: lda k_pname,x
 sta txt,y
 inx
 iny
 cpy #8
 bne :-
 beq wo5
wo4: ldy #7
: lda tdu,y
 sta txt,y
 dey
 bpl :-
wo5: lda s0
 ldx s0+1
 jsr k_dec
 ldx #4
: lda k_num,x
 sta txt+9,x
 dex
 bpl :-
 lda #$ff
 sta txt+14
 pla
 tax
 lda #0
 sta psl,x
 sta psh,x
 lda t4
 pha
 LDW k_s,txt
 lda bxc
 ldx t4
 jsr center
 pla
 sta t4
 inc t4
 lda t4
 cmp #15
 jne wo1
wo9: LINE 16,$d0,txwei
 jmp waitf
; Sprites weg, dann Kasten
quiet: pha
 txa
 pha
 tya
 pha
 lda #0
 sta snewn
 lda #1
 sta snew
 jsr k_frame
 jsr k_frame
 pla
 tay
 pla
 tax
 pla
 jmp box_
txw: .byte "WESER",$ff
txsl: .byte "/",$ff
txmo: .byte 92,$ff
txso: .byte 93,$ff
txst: .byte "STUFE 1",$ff
txvon: .byte " VON ",$ff
txrat: .byte " RATTEN",$ff
txvor: .byte "M]SSEN VOR SONNENAUFGANG BADEN",$ff
txlos: .byte "FEUER = LOS",$ff
h11: .byte "FEUER HALTEN UND RICHTUNG:",$ff
h12: .byte 86," FOLGT MIR   ",$ff
h13: .byte 88," HAUT AB     ",$ff
h14: .byte 89," NAGT        ",$ff
h15: .byte 87," STILLHALTEN ",$ff
h21: .byte "MUSIK GEHT ]BERS WASSER.",$ff
h22: .byte "KATZEN SIND MUSIKALISCH.",$ff
h23: .byte "SPIELST DU LAUT, KOMMEN SIE.",$ff
h31: .byte "BRETTER VOR DEM HOF?",$ff
h32: .byte "DIE MELODIE NAGT WIRKT WUNDER.",$ff
h33: .byte "DER NACHTW[CHTER HASST FL\TEN.",$ff
h34: .byte "WEN ER ERWISCHT, DER IST STILL.",$ff
h41: .byte "KATZEN, W[CHTER, BRETTER.",$ff
h42: .byte "DER RAT DER STADT SCHL[FT NOCH.",$ff
h43: .byte "LASS IHN.",$ff
tl1: .byte "DIE SONNE IST DA",$ff
tl2: .byte "DIE RATTEN AUCH.",$ff
tl3: .byte "SIE FR]HST]CKEN HEUTE BEI DIR.",$ff
tl4: .byte "FEUER = NOCH EINMAL",$ff
tw1: .byte "DIE WESER IST SATT",$ff
wa0: .byte "DER RAT DER STADT DANKT.",$ff
wb0: .byte "GELD KOMMT SP[TER.",$ff
wa1_: .byte "DER RAT FRAGT:",$ff
wb1: .byte "WELCHE RATTEN?",$ff
wa2: .byte "DER RAT IST LEIDER IM URLAUB.",$ff
wb2: .byte "BIS NACH DER VERJ[HRUNG.",$ff
wa3: .byte "DER RAT ZAHLT NICHT. DU GEHST.",$ff
wb3: .byte "DIE KINDER BLEIBEN: ES GIBT WLAN.",$ff
twl: .byte <wa0,<wa1_,<wa2,<wa3,<wb0,<wb1,<wb2,<wb3
twh: .byte >wa0,>wa1_,>wa2,>wa3,>wb0,>wb1,>wb2,>wb3
tdu: .byte "PFEIFER",0
txwei: .byte "FEUER = WEITER",$ff
.segment "LOWBSS"
.segment "BSS"
.res $a40                    ; $8000-$8A3F: Schirm, Sprites, Grundfarben
.segment "CODE"
WLL=$9700
WLH=$9f00
