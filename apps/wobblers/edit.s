; ============================================================ Auswahl der Koerper und Werkbank
.segment "RODATA"
.include "bodies.inc"
.segment "DATA"
; Vorlagen mit Laengen, 8 x 64; Platz 7 = selbst gebaut
prb: .res 512
prok: .byte 0
sel: .byte 0
edhas: .byte 0                ; eigener Koerper ist gueltig
.segment "CODE"
prbp: sta t0                  ; A -> bp
 lsr
 lsr
 sta bp+1
 lda t0
 ror                          ; (A*64) low
 sta t1
 lda t0
 and #3
 lsr
 ror
 ror
 clc
 adc #<prb
 sta bp
 lda bp+1
 adc #>prb
 sta bp+1
 rts
prinit: lda prok
 beq :+
 rts
: inc prok
 LDW ip,bodies
 lda #0
 sta di
pi1: lda di
 jsr prbp
 ldy #47
: lda (ip),y
 sta (bp),y
 dey
 bpl :-
 lda ip
 pha
 lda ip+1
 pha
 jsr bodylen
 pla
 sta ip+1
 pla
 clc
 adc #48
 sta ip
 bcc :+
 inc ip+1
: inc di
 lda di
 cmp #NBODY
 bne pi1
 rts
; Hauptverteiler
select: lda #2
 sta mode
modes: ldx #$ff
 txs
 jsr evcancel
 lda mode
 beq md0
 cmp #1
 beq md1
 cmp #2
 beq md2
 jsr editloop
 jmp modes
md0: jsr breedloop
 jmp modes
md1: jsr raceloop
 jmp modes
md2: jsr selloop
 jmp modes
; Vorfuehrgenom -> fbuf
demog: ldx #GN-1
: lda dgen,x
 sta fbuf,x
 dex
 bpl :-
 LDW gp,fbuf
 rts
dgen: .byte 60, 150,120,150,120,140,120,130,110, 0,128,64,192,32,160,96,224, 0,1,0,1,0,0,1,0
; Wesen in Zelle di starten
selsim: lda di
 jsr prbp
 jsr demog
 jsr setup
 jsr shead
 lda di
 clc
 adc #2
 tax
 ldy #0
 lda di
 pha
 jsr follow
 pla
 sta di
 jmp simnew
shead: ldy #10                ; Kopf aus bp -> sab2
 lda #0
 sta t0
 sta sab2
: lda (bp),y
 cmp t0
 bcc :+
 beq :+
 sta t0
 tya
 sec
 sbc #10
 sta sab2
: iny
 cpy #18
 bne :--
 rts
selloop: jsr prinit
 jsr gradoff
 jsr sproff
 jsr k_sidoff
 jsr sndinit
 lda #0
 sta di
: lda di
 cmp #7
 bne :+
 lda edhas
 beq :++
: jsr selsim
: inc di
 lda di
 cmp #8
 bne :---
 jsr clrall
 lda #8
 sta lim
 sta mode16
 jsr selcol
 lda #$3b
 sta $d011
sl1: jsr k_frame
 jsr flip
 jsr netin
 lda mode
 cmp #2
 beq :+
 rts
: jsr selkeys
 lda mode
 cmp #2
 beq :+
 rts
: ldx buf
 bne :+
 CLRP $6000,32
 jmp :++
: CLRP $a000,32
: jsr sproff
 lda #0
 sta shmc
 sta shpri
 lda #1
 sta pbone
 sta pmus
 lda #2
 sta tbone
 lda #5
 sta blobr
 lda #0
 sta vsx
 sta vsy
 sta di
sl2: lda di
 cmp #7
 bne :+
 lda edhas
 bne :+
 jsr selnew
 jmp sl3
: lda di
 jsr simload
 lda di
 pha
 jsr step
 pla
 sta di
 pha
 ldx di
 lda celxl,x
 sta vox
 sec
 sbc #38
 sta vmin
 lda celxh,x
 sta vox+1
 sbc #0
 sta vmin+1
 lda vox
 clc
 adc #35
 sta vmax
 lda vox+1
 adc #0
 sta vmax+1
 lda cely,x
 sta vgy
 txa
 clc
 adc #2
 tax
 ldy #1
 jsr follow
 jsr creat
 lda sab2
 sta headm
 pla
 sta di
 pha
 tax
 lda #0
 sta dxh
 jsr eyespr
 pla
 sta di
 jsr simsave
sl3: ldx di                   ; Bodenstrich und Name
 lda celxl,x
 sec
 sbc #36
 sta lx0
 lda celxh,x
 sbc #0
 sta lx0+1
 lda celxl,x
 clc
 adc #36
 sta lx1
 lda celxh,x
 adc #0
 sta lx1+1
 lda cely,x
 clc
 adc #2
 sta ly0
 sta ly1
 lda #1
 jsr pen
 jsr line
 lda di
 jsr prbp
 clc
 lda bp
 adc #34
 sta k_s
 lda bp+1
 adc #0
 sta k_s+1
 lda di
 cmp #7
 bne :+
 LDW k_s,tselb
: ldx di
 ldy cnamc,x
 lda cnamr,x
 tax
 jsr k_bmprint
 inc di
 lda di
 cmp #8
 jne sl2
 BMP 0,1,tsel
 BMP 24,1,tsel2
 jmp sl1
selnew: LDW k_s,tplus
 ldx #17
 ldy #33
 jsr k_bmprint
 LDW k_s,tplus2
 ldx #18
 ldy #33
 jmp k_bmprint
.segment "RODATA"
tplus: .byte "ZEICHNE",$ff
tplus2: .byte " EINS",$ff
tselb: .byte "DEINS",$ff
tsel: .byte "WER SOLL LAUFEN LERNEN?",$ff
tsel2: .byte "STEUERN: AUSSUCHEN    FEUER: LOS",$ff
celxl: .byte 40,120,200,<280,40,120,200,<280
celxh: .byte 0,0,0,>280,0,0,0,>280
cely: .byte 84,84,84,84,172,172,172,172
cnamr: .byte 11,11,11,11,22,22,22,22
cnamc: .byte 1,11,21,31,1,11,21,32
selcols: .byte $e0,$d0,$30,$a0,$f0,$50,$c0,$30
.segment "CODE"
; Farben der Zellen: Auswahl gelb, sonst gedaempft
selcol: LDW ip,at_sel
 jsr attr
 lda #0
 sta di
sc_1: ldx di
 lda selcols,x
 cpx sel
 bne :+
 lda #$70
: sta t1
 lda #10
 sta t0
 lda #0
 sta t2
 lda di
 and #3
 tay
 lda sc10,y
 tay
 lda di
 and #4
 beq :+
 lda #11
: clc
 adc #1
 sta scr_
 lda #11
 sta scn_
sc_2: ldx scr_
 sty scy_
 jsr cfield
 ldy scy_
 inc scr_
 dec scn_
 bne sc_2
 inc di
 lda di
 cmp #8
 bne sc_1
 rts
sc10: .byte 0,10,20,30
at_sel: .byte 1,$70,0, 23,$c0,0, 1,$f0,0, 0
.segment "DATA"
scr_: .res 1
scn_: .res 1
scy_: .res 1
.segment "CODE"
selkeys: lda k_new
 and #15
 beq sk5
 ldx sel
 lsr
 bcs sk1
 lsr
 bcs sk1
 lsr
 bcs sk2
 inx                          ; rechts
 txa
 and #7
 jmp sk3
sk1: txa
 eor #4
 jmp sk3
sk2: dex
 txa
 and #7
sk3: sta sel
 lda #40
 jsr blip
 jmp selcol
sk5: lda k_new
 and #16
 beq sk9
 lda sel
 cmp #7
 bne :+
 lda #3
 sta mode
 rts
: jsr prbp
; Koerper bp zuechten
breedbp: ldy #63
: lda (bp),y
 sta spbody,y
 dey
 bpl :-
 lda #16
 sta cursp
 lda #1
 sta phsp+16
 jsr spinit
 jsr findhead
 lda #0
 sta mode
 sta phgen
sk9: rts
; ============================================================ Werkbank
EDB = prb+7*64
.segment "DATA"
edx: .byte 32
edy: .byte 16
edt: .byte 0                  ; Werkzeug 0 Punkt 1 Knochen 2 Muskel 3 loeschen
edf: .byte 0                  ; 1 = Zeiger in der Liste rechts
edl: .byte 0                  ; Zeile der Liste
edp: .byte 255                ; erster gewaehlter Punkt
edm: .byte 0                  ; Meldung
edrep: .byte 0
edlive: .byte 0
.segment "RODATA"
at_ed: .byte 2,$b1,$07, 18,$b1,$0a, 1,$5c,$05, 3,$b1,$0f, 1,$00,$0c, 0
tedt: .byte "WERKBANK",$ff
tl0: .byte "PUNKT SETZEN",$ff
tl1: .byte "KNOCHEN",$ff
tl2: .byte "MUSKEL",$ff
tl3: .byte "L\SCHEN",$ff
tl4: .byte "Z]CHTEN!",$ff
tl5: .byte "ALLES WEG",$ff
tl6: .byte "ZUR]CK",$ff
tll: .byte <tl0,<tl1,<tl2,<tl3,<tl4,<tl5,<tl6
tlh: .byte >tl0,>tl1,>tl2,>tl3,>tl4,>tl5,>tl6
em0: .byte "FEUER SETZT EINEN PUNKT (H\CHSTENS 8)",$ff
em1: .byte "ZWEI PUNKTE ANW[HLEN = KNOCHEN       ",$ff
em2: .byte "ZWEI PUNKTE ANW[HLEN = MUSKEL        ",$ff
em3: .byte "FEUER L\SCHT DEN N[CHSTEN PUNKT      ",$ff
em4: .byte "BRAUCHT 3 PUNKTE UND EINEN MUSKEL,   ",$ff
em5: .byte "ALLES MUSS ZUSAMMENH[NGEN.           ",$ff
em6: .byte "SCHON VOLL. NATUR HAT GRENZEN.       ",$ff
em7: .byte "HIER IST KEIN PUNKT IN DER N[HE.     ",$ff
eml: .byte <em0,<em1,<em2,<em3,<em4,<em5,<em6,<em7
emh: .byte >em0,>em1,>em2,>em3,>em4,>em5,>em6,>em7
ted6: .byte "RECHTS HINAUS: WERKZEUGE   P K M L",$ff
.segment "CODE"
editloop: jsr gradoff
 jsr sproff
 jsr k_sidoff
 jsr clrall
 lda #4
 sta lim
 lda #$18
 sta mode16
 LDW ip,at_ed
 jsr attr
 lda edhas                    ; leerer Koerper: Name eintragen
 bne ed0
 lda EDB
 bne ed0
 ldx #13
 lda #0
: sta EDB+34,x
 dex
 bpl :-
 ldx #4
: lda tselb,x
 sta EDB+34,x
 dex
 bpl :-
 lda #255
 sta EDB+46
ed0: jsr edcheck
 jsr edcol
 lda #1
 sta k_keymode
 jsr edl0
 lda #0
 sta k_keymode
 jmp evcancel
edl0: jsr k_frame
 jsr flip
 jsr netin
 lda mode
 cmp #3
 beq :+
 rts
: jsr edkeys
 lda mode
 cmp #3
 beq :+
 rts
: ldx buf
 bne :+
 CLRP $6000,28
 jmp :++
: CLRP $a000,28
: jsr sproff
 lda #0
 sta shmc
 jsr eddraw
 jmp edl0
; Farben: aktives Werkzeug hell
edcol: lda #0
 sta di
: lda di
 clc
 adc #3
 tax
 lda #18
 sta t0
 lda #$b1
 sta t1
 ldy di
 lda #12
 cpy edt
 bne :+
 lda #7
: cpy edl
 bne :+
 ldy edf
 beq :+
 lda #1
: sta t2
 ldy #21
 jsr cfield
 inc di
 lda di
 cmp #7
 bne :---
 rts
; Bildpunkt des Punktes X: Spalte 8+x (Mehrfarben), Zeile 159-2*y
edpos: lda EDB+2,x
 clc
 adc #6
 sta vxl,x
 lda #0
 sta vxh,x
 lda EDB+10,x
 asl
 sta t0
 lda #158
 sec
 sbc t0
 sta vy,x
 lda #1
 sta vok,x
 rts
eddraw: lda #1                ; Raster
 jsr pen
 lda #0
 sta di
ed1: lda di                   ; 9x9 Punkte
 and #15
 asl
 asl
 asl
 clc
 adc #6
 sta lx0
 sta lx1
 lda #0
 sta lx0+1
 sta lx1+1
 lda di
 lsr
 lsr
 lsr
 lsr
 asl
 asl
 asl
 asl
 sta t0
 lda #159
 sec
 sbc t0
 sta ly0
 sta ly1
 jsr line
 inc di
 lda di
 and #15
 cmp #9
 bne ed1
 lda di
 clc
 adc #7
 sta di
 cmp #$90
 bne ed1
 lda #6                       ; Boden
 sta lx0
 lda #71
 sta lx1
 lda #160
 sta ly0
 sta ly1
 jsr line
 ldx #7
: jsr edpos
 dex
 bpl :-
 lda EDB+1
 beq ed3
 lda #0
 sta di
ed2: ldx di
 lda EDB+18,x
 pha
 and #$40
 beq :+
 lda #1
: clc
 adc #2
 sta dth
 jsr pen
 pla
 pha
 and #7
 tax
 pla
 lsr
 lsr
 lsr
 and #7
 tay
 lda vxl,x
 sta lx0
 lda vxl,y
 sta lx1
 lda #0
 sta lx0+1
 sta lx1+1
 lda vy,x
 sta ly0
 lda vy,y
 sta ly1
 jsr limb
 inc di
 lda di
 cmp EDB+1
 bne ed2
ed3: lda #5
 sta blobr
 ldx #0
ed4: cpx EDB
 beq ed5
 stx di
 lda #2
 cpx edp
 bne :+
 lda k_frm
 and #8
 beq :+
 lda #3
: jsr pen
 ldx di
 jsr blob
 ldx di
 inx
 bne ed4
ed5: lda edf                  ; Fadenkreuz
 bne ed6
 lda #3
 jsr pen
 lda edx
 clc
 adc #3
 sta lx0
 adc #6
 sta lx1
 lda #0
 sta lx0+1
 sta lx1+1
 lda edy
 asl
 sta t0
 lda #158
 sec
 sbc t0
 sta ly0
 sta ly1
 jsr line
 lda edx
 clc
 adc #6
 sta lx0
 sta lx1
 lda ly0
 sec
 sbc #6
 sta ly0
 clc
 adc #12
 cmp #168
 bcc :+
 lda #167
: sta ly1
 jsr line
ed6: BMP 0,1,tedt
 lda #0
 sta di
: ldx di
 lda tll,x
 sta k_s
 lda tlh,x
 sta k_s+1
 txa
 clc
 adc #3
 tax
 ldy #22
 jsr k_bmprint
 inc di
 lda di
 cmp #7
 bne :-
 ldx edm
 lda eml,x
 sta k_s
 lda emh,x
 sta k_s+1
 ldx #22
 ldy #1
 jsr k_bmprint
 BMP 24,1,ted6
 lda edlive                   ; Vorschau laeuft mit
 bne :+
 rts
: lda #7
 jsr simload
 jsr step
 LDW vox,120
 LDW vmin,84
 LDW vmax,156
 lda #1
 sta vsx
 lda #0
 sta vsy
 lda #158
 sta vgy
 ldx #9
 ldy #1
 jsr follow
 lda #2
 sta pbone
 sta tbone
 lda #3
 sta pmus
 jsr creat
 lda sab2
 sta headm
 ldx #0
 stx dxh
 jsr eyespr
 lda #7
 jmp simsave
; gueltig? dann Vorschau starten
edcheck: ldx #33
: lda EDB,x
 sta k_ev+3,x
 dex
 bpl :-
 jsr vbody
 lda #0
 rol
 sta edhas
 sta edlive
 beq :+
 LDW bp,EDB
 jsr bodylen
 lda #7
 sta di
 jsr selsim
: rts
edkeys: lda k_key             ; Buchstaben
 ldx #3
: cmp edkt,x
 beq :+
 dex
 bpl :-
 bmi ek0
: stx edt
 stx edl
 jmp edsel
edkt: .byte 'P'|$80,'K'|$80,'M'|$80,'L'|$80
ek0: lda k_joy
 and #15
 bne :+
 sta edrep
 jmp ekf
: inc edrep
 lda k_new
 and #15
 bne ek1
 lda edrep
 cmp #12
 jcc ekf
 and #1
 bne ekf
 lda k_joy
ek1: ldx edf
 bne ekl
 lsr
 bcc :+
 pha
 lda edy
 cmp #62
 bcs *+8
 inc edy
 inc edy
 pla
: lsr
 bcc :+
 pha
 lda edy
 beq *+8
 dec edy
 dec edy
 pla
: lsr
 bcc :+
 pha
 lda edx
 beq *+8
 dec edx
 dec edx
 pla
: lsr
 bcc ekf
 lda edx
 cmp #62
 bcs :+
 inc edx
 inc edx
 jmp ekf
: lda #1                      ; in die Werkzeugliste
 sta edf
 jmp edcol
ekl: lsr                      ; Liste
 bcc :+
 ldx edl
 beq ek9
 dec edl
 jmp edcol
: lsr
 bcc :+
 ldx edl
 cpx #6
 beq ek9
 inc edl
 jmp edcol
: lsr
 bcc ek9
 lda #0
 sta edf
 jmp edcol
ekf: lda k_new
 and #16
 bne :+
ek9: rts
: lda edf
 jeq edput
 lda edl
 cmp #4
 bcc edsel0
 beq edgo
 cmp #5
 beq ednew
 lda #2
 sta mode
 rts
ednew: lda #0
 sta EDB
 sta EDB+1
 lda #255
 sta edp
 lda #0
 sta edl
 sta edt
 sta edf
 jsr edcheck
 jmp edsel
edgo: lda edhas
 bne :+
 lda k_frm
 and #1
 clc
 adc #4
 sta edm
 rts
: LDW bp,EDB
 jmp breedbp
edsel0: sta edt
edsel: lda edt
 sta edm
 lda #255
 sta edp
 lda #0
 sta edf
 jmp edcol
; naechster Punkt am Zeiger -> X, C=1 gefunden
ednear: ldx #0
 lda #13
 sta t2
 ldy #255
en1: cpx EDB
 beq en9
 lda EDB+2,x
 sec
 sbc edx
 jsr vabs
 sta t0
 lda EDB+10,x
 sec
 sbc edy
 jsr vabs
 clc
 adc t0
 cmp t2
 bcs :+
 sta t2
 txa
 tay
: inx
 bne en1
en9: tya
 tax
 cpx #255
 bcc :+
 clc
 rts
: sec
 rts
edput: lda edt
 bne ep1
 lda EDB                      ; ---- Punkt
 cmp #8
 bcc :+
 lda #6
 sta edm
 rts
: jsr ednear
 bcc :+
 lda t2                       ; zu dicht
 cmp #5
 bcs :+
 rts
: ldx EDB
 lda edx
 sta EDB+2,x
 lda edy
 sta EDB+10,x
 inc EDB
 lda #30
 jsr blip
 jmp edcheck
ep1: jsr ednear
 bcs :+
 lda #7
 sta edm
 rts
: lda edt
 cmp #3
 beq edkill
 lda edp                      ; ---- Verbindung
 cmp #255
 bne :+
 stx edp
 lda #36
 jmp blip
: cpx edp
 beq edrst
 stx t0
 lda edp
 cmp t0
 bcc :+
 ldy t0
 sta t0
 tya
: sta t1
 lda t0
 asl
 asl
 asl
 ora t1
 sta t1
 ldy #0                       ; schon da? dann nur die Art aendern
: cpy EDB+1
 beq :+
 lda EDB+18,y
 and #$3f
 cmp t1
 beq ep3
 iny
 bne :-
: cpy #16
 bcc :+
 lda #6
 sta edm
 jmp edrst
: inc EDB+1
ep3: lda edt
 cmp #2
 bne :+
 lda t1
 ora #$40
 sta t1
: lda t1
 sta EDB+18,y
 lda #48
 jsr blip
 jsr edcheck
edrst: lda #255
 sta edp
 rts
edkill: stx t0                ; ---- Punkt X und seine Verbindungen weg
: lda EDB+3,x
 sta EDB+2,x
 lda EDB+11,x
 sta EDB+10,x
 inx
 cpx #7
 bcc :-
 dec EDB
 ldx #0
 ldy #0
ek_1: cpx EDB+1
 beq ek_9
 lda EDB+18,x
 pha
 and #7
 sta t1
 pla
 pha
 lsr
 lsr
 lsr
 and #7
 sta t2
 pla
 and #$40
 sta t3
 lda t1
 cmp t0
 beq ek_2
 bcc :+
 dec t1
: lda t2
 cmp t0
 beq ek_2
 bcc :+
 dec t2
: lda t2
 asl
 asl
 asl
 ora t1
 ora t3
 sta EDB+18,y
 iny
ek_2: inx
 bne ek_1
ek_9: sty EDB+1
 lda #14
 jsr blip
 jmp edcheck
.segment "RODATA"
.segment "CODE"
