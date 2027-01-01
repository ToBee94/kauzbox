; ============================================================ Der Speicher als Landschaft: 64 x 64 Tuerme, je Byte einer
VH=128                       ; Bildhoehe der Ansicht, darunter Text
HZ=50                        ; Horizont
; ------------------------------------------------------------ Rechentabellen: Viertelquadrate
; sq(x)=x*x/4 fuer 0..511, sqn(x)=(x-255)^2/4: a*b = sq(a+b)-sqn(b-a+255)
mktab: lda #0
 sta tmp                     ; Quadrat (3 Byte) von x, dazu 2x+1
 sta tmp+1
 sta tmp+2
 sta tmp+3
 sta tmp+4
mt1: lda tmp+2
 lsr
 sta va+1
 lda tmp+1
 ror
 sta va
 lda tmp
 ror
 sta tmp+5
 lsr va+1
 ror va
 ror tmp+5
 ldx tmp+3
 lda tmp+4
 bne :+
 lda tmp+5
 sta sql,x
 lda va
 sta sqh,x
 lda #255                    ; Spiegel: sqn(255-x) und sqn(255+x)
 sec
 sbc tmp+3
 tay
 lda tmp+5
 sta sqnl,y
 lda va
 sta sqnh,y
 lda tmp+3
 beq mt2
 clc
 adc #255
 tay
 lda tmp+5
 sta sqnl+256,y
 lda va
 sta sqnh+256,y
 jmp mt2
: lda tmp+5
 sta sql+256,x
 lda va
 sta sqh+256,x
mt2: lda tmp+3               ; naechstes Quadrat: + 2x+1
 asl
 sta va
 lda tmp+4
 rol
 sta va+1
 sec
 lda tmp
 adc va
 sta tmp
 lda tmp+1
 adc va+1
 sta tmp+1
 bcc :+
 inc tmp+2
: inc tmp+3
 bne mt1
 inc tmp+4
 lda tmp+4
 cmp #2
 bne mt1
 rts
; A*X -> A hoch, prl tief
mul: sta mu1+1
 sta mu3+1
 eor #$ff
 sta mu2+1
 sta mu4+1
 sec
mu1: lda sql,x
mu2: sbc sqnl,x
 sta prl
mu3: lda sqh,x
mu4: sbc sqnh,x
 rts
; ------------------------------------------------------------ hinein und hinaus
enter: lda ended             ; nach dem Ende: von vorn
 beq :+
 lda stage
 cmp #20
 bne :+
 lda #0
 sta ended
 sta visits
 jmp restart
: ldx #$ff
 txs
 jsr kicancel
 lda #0
 sta grab
 sta gtime
 sta view
 lda visits
 bne :+
 LDW posx,$0480              ; beim ersten Mal am Anfang der Zeile 8
 LDW posy,$0880
 lda #0
 sta ang
: inc visits
 lda #0
 sta k_keymode
 jsr snapnow              ; Gegenwart sichern: Schritt 0 der Zeitmaschine
 jsr sndfrz
 lda #0
 jsr zoom
 jsr mkattr
 jsr ltarget
 jsr lmode
 jsr heyes
 sta eyh
 lda k_frm
 sta lastf
 jmp lloop
; Bild schrumpft (A=0) oder waechst (A=1): aus dem Gastschirm wird ein Fleck in der Nacht
zoom: sta tmp+5
 lda #0
 sta $d020
 sta $d015
 sta j
zo1: lda tmp+5
 beq :+
 lda #23
 sec
 sbc j
 jmp :++
: lda j
: tax
 lda zstep,x
 sta va                      ; Schritt je Viertelfeld, 4.4 Zeichen
 jsr k_wait
 lda back
 sta $d021
 LDW ap,SCR
 LDW bp,$d800
 lda #0
 sta my
zo2: lda #0
 sta mx
zo3: lda my                  ; Mitte: Zeile 12.5, Spalte 20
 sec
 sbc #12
 jsr zmul
 clc
 adc #12
 sta tmp                     ; Quellzeile
 lda mx
 sec
 sbc #20
 jsr zmul
 clc
 adc #20
 sta tmp+1                   ; Quellspalte
 ldx tmp
 cpx #25
 bcs zborder
 cmp #40
 bcs zborder
 lda rl,x
 sta tx
 lda rh,x
 sta tx+1
 ldy tmp+1
 lda (tx),y
 ldx va
 cpx #17                     ; volle Groesse: Buchstaben, sonst Flecken
 bcc :+
 cmp #0
 beq :+
 lda mx
 eor my
 eor tmp+1
 and #3
 tax
 lda zblot,x
: ldy mx
 sta (ap),y
 lda fore
 jmp zput
zborder: lda tmp             ; Rahmen: 3 Zeichen breit, dann Nacht
 clc
 adc #3
 cmp #31
 bcs znight
 lda tmp+1
 clc
 adc #4
 cmp #48
 bcs znight
 ldy mx
 lda #63
 sta (ap),y
 lda bord
 jmp zput
znight: ldy mx
 lda #63
 sta (ap),y
 lda #0
zput: sta (bp),y
 inc mx
 lda mx
 cmp #40
 jne zo3
 lda ap
 clc
 adc #40
 sta ap
 sta bp
 bcc :+
 inc ap+1
 inc bp+1
: inc my
 lda my
 cmp #25
 jne zo2
 jsr zsnd
 inc j
 lda j
 cmp #24
 bne zo4
 rts
zo4: jmp zo1
zstep: .byte 16,17,18,20,22,24,27,30,34,38,43,48,54,60,68,76,86,96,108,120,134,150,170,200
zblot: .byte 65,68,72,66
zmul: php                    ; A (vorzeichenbehaftet) * va / 16, hoechstens 120
 bpl :+
 eor #255
 clc
 adc #1
: ldx va
 jsr mul
 cmp #7
 bcc :+
 lda #120
 bne :++
: asl
 asl
 asl
 asl
 sta tmp+2
 lda prl
 lsr
 lsr
 lsr
 lsr
 ora tmp+2
: plp
 bpl :+
 eor #255
 clc
 adc #1
: rts
; Bildschirm der Landschaft vorbereiten
lmode: jsr k_wait
 lda #$0b
 sta $d011
 lda #0
 sta $d020
 sta $d021
 sta $d015
 ldx #0
: lda #$6e                   ; Farben: 01 dunkel, 10 hell
 sta $5c00,x
 sta $5d00,x
 sta $5e00,x
 sta bmscr,x
 sta bmscr+256,x
 sta bmscr+512,x
 lda #7                      ; 11 gelb
 sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 inx
 bne :-
 lda #$f0                    ; Textteil: hellgrau auf schwarz
: sta $5c00+640,x
 sta bmscr+640,x
 sta $5c00+744,x
 sta bmscr+744,x
 inx
 bne :-
 ldx #39                     ; Name gelb, Hinweise farbig
: lda #$70
 sta $5c00+18*40,x
 sta bmscr+18*40,x
 lda #$c0
 sta $5c00+24*40,x
 sta bmscr+24*40,x
 lda #$e0
 sta $5c00+22*40,x
 sta bmscr+22*40,x
 dex
 bpl :-
 lda #0
 tay
 sta ap
 lda #$60
 sta ap+1
 lda #$a0
 sta bp+1
 sty bp
 ldx #32
: sta mono
 lda #0
 sta (ap),y
 sta (bp),y
 iny
 bne :-
 inc ap+1
 inc bp+1
 dex
 bne :-
 jsr sprinit
 lda #0
 sta bank
 sta zone
 lda #255
 sta zoneo
 lda #1
 sta hmode
 rts
zone: .byte 0
zoneo: .byte 0
; Sprites: Monitor am Himmel (0,1) und Kauzaugen (2,3); Daten am Ende beider Bitmaps ($7F40, $BF40)
sprinit: lda #$fd
 sta $5ff8
 sta bmscr+$3f8
 lda #$fe
 sta $5ff9
 sta bmscr+$3f9
 lda #$ff
 sta $5ffa
 sta bmscr+$3fa
 sta $5ffb
 sta bmscr+$3fb
 ldx #63
: lda eyes8,x
 sta $7fc0,x
 sta $bfc0,x
 dex
 bpl :-
 lda #0
 sta $d025
 lda #1
 sta $d026
 lda fore
 sta $d027
 sta $d028
 lda back                    ; Mattscheibe hinter der Schrift
 sta $d02b
 sta $d02c
 ldx #62
 lda #255
: sta $5bc0,x
 sta $8c40,x
 dex
 bpl :-
 lda #$6f
 sta $5ffc
 sta $5ffd
 lda #$31
 sta bmscr+$3fc
 sta bmscr+$3fd
 lda #7
 sta $d029
 sta $d02a
 lda #$0c
 sta $d01c
 lda #$33
 sta $d01d
 sta $d017
 lda #0
 sta $d01b
 ldx #20                     ; jede Schirmzeile ein Punkt je Zeichen
: stx i
 lda monrow,x
 tax
 jsr grow
 lda i
 asl
 adc i
 sta j
 ldy #0
 sty cc
mo1: ldx #8
: lda (bp),y
 cmp #1
 rol tmp
 iny
 dex
 bne :-
 sty tmp+1
 ldx cc
 lda j
 clc
 adc mooff,x
 tax
 lda tmp
 sta $7f40,x
 sta $bf40,x
 ldy tmp+1
 inc cc
 lda cc
 cmp #5
 bne mo1
 ldx j
 lda #0
 sta $7f40+66,x
 sta $bf40+66,x
 ldx i
 dex
 bpl :--
 rts
mooff: .byte 0,1,2,64,65
monrow: .byte 0,1,2,3,5,6,7,8,10,11,12,13,14,16,17,18,20,21,22,23,24
; ------------------------------------------------------------ Merkzellen: 1 = gelber Turm
mkattr: ldx #0
 txa
: sta ATTR,x
 sta ATTR+256,x
 sta ATTR+512,x
 sta ATTR+768,x
 inx
 bne :-
 ldx #NCELL-1
: lda cell_l,x
 sta ap
 lda cell_h,x
 cmp #>GATT
 bcs :+
 sec
 sbc #>GM-4
 sta ap+1
 txa
 clc
 adc #1
 ldy #0
 sta (ap),y
: dex
 bpl :--
 rts
.define CLIST C_LICHT,C_S1,C_S2,C_S3,C_ZAHL,C_WORT,C_WORT+1,C_WORT+2,C_WORT+3,C_WORT+4,C_LIST,C_LIST+1,C_LIST+2,C_LIST+3,C_NAME,C_NAME+1,C_NAME+2,C_NAME+3,C_NAME+4,C_NAME+5,C_NAME+6,C_NAME+7,C_BES
NCELL=23
cell_l: .lobytes CLIST
cell_h: .hibytes CLIST
cgrp: .byte 0,1,1,1,2,3,3,3,3,3,4,4,4,4,5,5,5,5,5,5,5,5,6
; Wohin will Kuno? Ziel je Stufe
ltarget: lda #0
 sta tgt+1
 ldx stage
 lda tgtx,x
 beq :+
 tax
 dex
 lda cell_l,x
 sta tgt
 lda cell_h,x
 sta tgt+1
: rts
tgtx: .byte 0,0,0,0,1,1,1,3,3,5,5,6,6,6,6,11,11,23,23,0,0
; ------------------------------------------------------------ Hauptschleife der Landschaft
lloop: lda k_frm             ; vergangene Bilder
 sec
 sbc lastf
 cmp #6
 bcc :+
 lda #5
: cmp #1
 bcs :+
 lda #1
: sta nf
 lda k_frm
 sta lastf
 jsr lwalk
 jsr render
 jsr hud
 lda bank                    ; die Unterbrechung schaltet in der Austastung um
 eor #1
 sta bank
 tax
 lda bdd,x
 sta fdd
 lda bd8,x
 sta fd8
 inc flip
: jsr k_pump
 lda flip
 bne :-
 jsr k_frame
 lda #$3b
 sta $d011
 jsr lsky
 jsr sndland
 jsr net
 jsr lkeys
 jmp lloop
flip: .byte 0
fdd: .byte 0
fd8: .byte 0
bdd: .byte $c5,$c6           ; 0: Bank 2 ($A000), 1: Bank 1 ($6000)
bd8: .byte $08,$78
rbase: .byte $60,$a0         ; gezeichnet wird in den anderen
; Monitor im Westen ueber dem Horizont, Augen im Osten: wandern gegen die Drehung
lsky: lda #0
 sta $d010
 lda ang
 clc
 adc #64
 asl
 sta tmp                     ; 0..255 fuer eine halbe Drehung
 lda ang
 clc
 adc #32
 cmp #64
 bcs ls1
 lda ang                     ; Blick nach Osten: Monitor genau voraus
 eor #255
 clc
 adc #1
 asl
 asl
 php
 clc
 adc #144
 sta $d000
 clc
 adc #48
 sta $d002
 plp
 lda #64
 sta $d001
 sta $d003
 lda ang
 cmp #228
 bcc :+
 lda $d000                   ; ueber 255 hinaus
 cmp #100
 bcs :+
 lda #3
 sta $d010
: lda $d000                  ; Scheibe 8 Punkte weiter links
 sec
 sbc #8
 sta $d008
 php
 clc
 adc #48
 sta $d00a
 lda $d001
 sec
 sbc #1
 sta $d009
 sta $d00b
 lda $d010
 beq :+
 lda #$33
: plp
 bcs :+
 and #$ef
: sta $d010
 lda #$33
 sta $d015
 bne ls2
ls1: lda #0
 sta $d015
ls2: lda stage               ; Augen erst spaeter
 cmp #7
 bcc ls9
 lda ang
 sec
 sbc #128-32
 cmp #64
 bcs ls9
 sta tmp
 lda #63
 sec
 sbc tmp
 asl
 asl
 clc
 adc #30
 sta $d004
 clc
 adc #36
 sta $d006
 lda #74
 sta $d005
 sta $d007
 lda k_frm
 and #127
 cmp #6
 bcc ls9
 lda $d015
 ora #$0c
 sta $d015
ls9: rts
; ------------------------------------------------------------ Laufen und Drehen, Bytes anfassen
lwalk: lda k_joy
 sta tmp+4
 lda grab
 beq :+
 rts
: ldx nf
 stx cc
lw1: lda tmp+4
 and #4
 beq :+
 dec ang
 dec ang
: lda tmp+4
 and #8
 beq :+
 inc ang
 inc ang
: lda tmp+4
 and #3
 beq lw8
 lda ang                     ; Schritt in x: cos, in y: sin
 clc
 adc #64
 tax
 lda sintab,x
 jsr lstep
 lda posx
 clc
 adc va
 sta vb
 lda posx+1
 adc va+1
 sta vb+1
 cmp #64
 bcs :+
 ldy posy+1
 tax
 jsr walkok
 bcs :+
 lda vb
 sta posx
 lda vb+1
 sta posx+1
: ldx ang
 lda sintab,x
 jsr lstep
 lda posy
 clc
 adc va
 sta vb
 lda posy+1
 adc va+1
 sta vb+1
 cmp #64
 bcs :+
 tay
 ldx posx+1
 jsr walkok
 bcs :+
 lda vb
 sta posy
 lda vb+1
 sta posy+1
: inc stepc
lw8: jsr heyes               ; Augenhoehe gleitet nach
 sec
 sbc eyh
 beq lw9
 bcc :+
 lsr
 lsr
 clc
 adc #1
 clc
 adc eyh
 sta eyh
 jmp lw9
: sec
 ror
 sec
 ror
 clc
 adc eyh
 sta eyh
lw9: dec cc
 jne lw1
 rts
lstep: cmp #$80              ; A*3/16 mit Vorzeichen -> va, rueckwaerts negiert
 ror
 cmp #$80
 ror
 sta va
 cmp #$80
 ror
 clc
 adc va
 sta va
 lda tmp+4
 and #2
 beq :+
 lda #0
 sec
 sbc va
 sta va
: lda #0
 ldx va
 bpl :+
 lda #255
: sta va+1
 rts
; Darf man auf Feld X,Y? C=1 nein (mehr als 64 hoeher)
walkok: txa
 sta mx
 sty my
 jsr cellp
 ldy #0
 lda (ap),y
 sta hh
 ldx posx+1
 ldy posy+1
 stx mx
 sty my
 jsr cellp
 ldy #0
 lda hh
 sec
 sbc (ap),y
 bcc wo9
 cmp #65
 bcs wo8
wo9: clc
 rts
wo8: jsr sndbump
 sec
 rts
cellp: lda my                ; ap = GM + my*64 + mx
 lsr
 sta ap+1
 lda #0
 ror
 lsr ap+1
 ror
 ora mx
 sta ap
 lda ap+1
 clc
 adc #>GM
 sta ap+1
 rts
heyes: lda posx+1            ; Augenhoehe ueber dem Feld, halbe Bytes
 sta mx
 lda posy+1
 sta my
 jsr cellp
 ldy #0
 lda (ap),y
 lsr
 clc
 adc #38
 rts
; Zielfeld: anderthalb Felder voraus
aim: lda ang
 clc
 adc #64
 tax
 lda sintab,x
 jsr aim1
 clc
 adc posx
 lda tmp+1
 adc posx+1
 sta mx
 ldx ang
 lda sintab,x
 jsr aim1
 clc
 adc posy
 lda tmp+1
 adc posy+1
 sta my
 ora mx
 cmp #64
 bcs :+
 jsr cellp
 lda ap
 sta tcell
 lda ap+1
 sta tcell+1
: rts
aim1: sta tmp                ; A*3 (127 -> 1,5 Felder) -> A tief, tmp+1 hoch
 ldx #0
 cmp #$80
 bcc :+
 dex
: stx tmp+1
 stx tmp+2
 asl
 rol tmp+1
 clc
 adc tmp
 pha
 lda tmp+1
 adc tmp+2
 sta tmp+1
 pla
 rts
lkeys: lda k_key
 cmp #10
 jeq leave
 jsr f13                     ; F1/F3 gehalten: Zeit laeuft, erst Schritt fuer Schritt, dann schnell
 bne :+
 sta gtime
 beq lk2
: tax
 lda gtime
 cmp #255
 beq :+
 inc gtime
: lda gtime
 cmp #1
 beq lkt
 cmp #60
 bcs lkt
 cmp #10
 bcc lk2
 and #3
 bne lk2
lkt: txa
 jsr rewind
lk2: lda k_new
 and #48
 beq lk3
 lda grab
 eor #1
 sta grab
 beq :+
 LDW ap,GM
 jsr islock                  ; verplombt
 bcc :+
 lda #0
 sta grab
 jsr sndbump
 lda #60
 sta plomb
 rts
: jmp sndkey
lk3: lda grab
 bne :+
 rts
: lda k_joy
 and #3
 bne :+
 sta hash
 rts
: inc hash                   ; gehalten: immer schneller
 bne :+
 lda #128
 sta hash
: lda hash
 cmp #1
 beq lk4
 cmp #16
 bcc lk9
 cmp #60
 bcs lk4
 and #3
 bne lk9
lk4: ldx #1                  ; lange gehalten: Viererschritte
 lda hash
 cmp #110
 bcc :+
 ldx #4
: stx stepv
 lda tcell
 sta ap
 lda tcell+1
 sta ap+1
 ldy #0
 lda k_joy
 lsr
 bcc :+
 lda (ap),y
 clc
 adc stepv
 bcc lk5
 lda #255
 bne lk5
: lda (ap),y
 beq lk9
 sec
 sbc stepv
 bcs lk5
 lda #0
lk5: sta (ap),y
 jsr sndval
lk9: rts
plomb: .byte 0
stepv: .byte 1
islock: lda tcell+1
 cmp #>GS
 bne :+
 lda tcell
 cmp #64
 bcs :+
 sec
 rts
: clc
 rts
f13: lda #$fe                ; Zeile 0: F1 Bit 4, F3 Bit 5 -> A: 1, 255 oder 0
 jsr kscan
 ldx #255
 stx $dc00
 and #$30
 cmp #$20
 bne :+
 lda #1
 rts
: cmp #$10
 bne :+
 lda #255
 rts
: lda #0
 rts
; Zeit: A=1 einen Schnappschuss zurueck, 255 einen vor
rewind: tax
 bmi :+
 lda view
 clc
 adc #1
 cmp snapn
 bcs rw9
 sta view
 jmp rwl
: lda view
 beq rw9
 dec view
rwl: jsr sndrew
 lda snapc
 clc
 sbc view
 jsr snadr
 jsr k_fetch
 jsr sprinit
 jmp ltarget
rw9: rts
; F7: zurueck in den Gast. Ab hier gilt der veraenderte Speicher
leave: ldx #$ff
 txs
 lda snapc                   ; spaetere Schnappschuesse verfallen
 sec
 sbc view
 sta snapc
 lda snapn
 sec
 sbc view
 sta snapn
 lda #0
 sta view
 sta $d015
 sta hmode
 jsr sndfrz
 jsr k_wait
 lda #$0b
 sta $d011
 lda #1
 sta k_keymode
 jsr gmode
 lda #1
 jsr zoom
 jsr gmode
 jmp gloop
; ============================================================ Zeichnen: 80 Strahlen, von vorn nach hinten
render: jsr aim
 lda k_frm
 lsr
 lsr
 and #3
 sta fblink
 ldx bank                    ; Zeilenzeiger des verdeckten Bildes
 lda rbase,x
 sta tmp+1
 lda #0
 sta tmp
 ldx #0
: lda tmp
 sta rp,x
 lda tmp+1
 sta rp+1,x
 lda tmp
 clc
 adc #<320
 sta tmp
 lda tmp+1
 adc #>320
 sta tmp+1
 inx
 inx
 cpx #32
 bne :-
 jsr zonecol
 ldx #15                     ; Sichtweite: ohne Licht fast nichts
 lda light
 bne :+
 lda C_LICHT
 bne :+
 ldx #5
: stx rng
 lda #0
 sta col
rc1: jsr setray
 lda th+1                    ; Himmelsrichtung in 256 Schritten: neuer Stern?
 sta tmp
 lda th
 lsr tmp
 ror
 lsr tmp
 ror
 sta strn
 lda col
 lsr
 bcs :+
 ldx #127                    ; linke Haelfte: Puffer leeren
 lda #0
rclr: sta CB,x
 dex
 bpl rclr
: jsr cast
 jsr star
 jsr dobeam
 inc col
 lda col
 lsr
 bcs rc1
 jsr blit
 lda col
 cmp #80
 bne rc1
 rts
beam: .byte 0
dobeam: ldx beam             ; Lichtsaeule: gelbe Punkte, versetzt, steigen langsam auf
 beq db9
 dex
 lda k_frm
 lsr
 lsr
 and #3
 sta tmp
 lda #$30
 sta tmp+1
 lda #$c0
 sta tmp+2
 lda col
 lsr
 bcc db1
 lda #$03
 sta tmp+1
 lda #$0c
 sta tmp+2
db1: txa
 clc
 adc tmp
 and #3
 beq db2
 cmp #2
 bne db3
 lda tmp+1
 bne db4
db2: lda tmp+2
db4: ora CB,x
 sta CB,x
db3: dex
 bpl db1
db9: rts
strn: .byte 0
sto: .byte 0
star: lda strn
 cmp sto
 beq :+
 sta sto
 tax
 lda light
 beq :+
 lda stars,x
 beq :+
 cmp ytop
 bcs :+
 tax
 lda col
 lsr
 lda #$20
 bcc st2
 lda #$02
st2: ora CB,x
 sta CB,x
: rts
; Strahl fuer Spalte col: Schrittweiten und erste Kanten
setray: lda ang
 asl
 rol th+1
 asl
 rol th+1
 ldx col
 clc
 adc phl,x
 sta th
 lda th+1
 adc phh,x
 and #3
 sta th+1
 tay
 lda th
 cpy #1
 beq :+
 cpy #3
 bne :++
: eor #255
: sta tmp                    ; Index fuer sin
 eor #255
 tay                         ; Index fuer cos
 lda phc,x
 sta tmp+1
 ldx icl,y
 jsr mul
 sta ddx
 ldx ich,y
 lda tmp+1
 jsr mul
 sta ddx+1
 lda prl
 clc
 adc ddx
 sta ddx
 bcc :+
 inc ddx+1
: ldy tmp
 lda tmp+1
 ldx icl,y
 jsr mul
 sta ddy
 ldx ich,y
 lda tmp+1
 jsr mul
 sta ddy+1
 lda prl
 clc
 adc ddy
 sta ddy
 bcc :+
 inc ddy+1
: lda posx+1
 sta mx
 lda posy+1
 sta my
 jsr cellp
 lda ap
 sta mp
 lda ap+1
 sta mp+1
 lda th+1                    ; Vorzeichen: cos negativ in 1,2; sin negativ in 2,3
 clc
 adc #1
 and #2
 bne sxneg
 lda #$e6                    ; inc
 sta sxa
 sta sxb
 lda posx
 eor #255
 jmp :+
sxneg: lda #$c6              ; dec
 sta sxa
 sta sxb
 lda posx
: sta tmp
 ldx ddx
 jsr mul
 sta sdx
 lda tmp
 ldx ddx+1
 jsr mul
 sta sdx+1
 lda prl
 clc
 adc sdx
 sta sdx
 bcc :+
 inc sdx+1
: lda th+1
 and #2
 bne syneg
 lda #$e6
 sta sya
 lda #64
 sta syb+1
 lda #0
 sta syc+1
 lda posy
 eor #255
 jmp :+
syneg: lda #$c6
 sta sya
 lda #<(-64)
 sta syb+1
 lda #255
 sta syc+1
 lda posy
: sta tmp
 ldx ddy
 jsr mul
 sta sdy
 lda tmp
 ldx ddy+1
 jsr mul
 sta sdy+1
 lda prl
 clc
 adc sdy
 sta sdy
 bcc :+
 inc sdy+1
: lda ddx+1
 ldx ddx
 jsr sh16
 sta ddx16
 lda ddy+1
 ldx ddy
 jsr sh16
 sta ddy16
 rts
sh16: cmp #16                ; AX/16, hoechstens 255
 bcs :+
 asl
 asl
 asl
 asl
 sta tmp
 txa
 lsr
 lsr
 lsr
 lsr
 ora tmp
 rts
: lda #255
 rts
; Der Strahl laeuft Feld fuer Feld
cast: lda #VH
 sta ytop
 lda #0
 sta beam
 sta d1
ca1: lda sdx                 ; naechste Kante
 cmp sdy
 lda sdx+1
 sbc sdy+1
 bcs cay
 lda sdx
 sta va
 lda sdx+1
 sta va+1
 cmp rng
 jcs cafar
 lda sdx
 clc
 adc ddx
 sta sdx
 lda sdx+1
 adc ddx+1
 bcc :+
 lda #$7f
: sta sdx+1
 lda #2                      ; Ost/West-Seite
 bne caf
cay: lda sdy
 sta va
 lda sdy+1
 sta va+1
 cmp rng
 jcs cafar
 lda sdy
 clc
 adc ddy
 sta sdy
 lda sdy+1
 adc ddy+1
 bcc :+
 lda #$7f
: sta sdy+1
 lda #3
caf: sta face
 cmp #3
 beq :+
 lda sdy                     ; Rest bis zur Querkante gegen 1/16 Feldbreite
 sec
 sbc va
 sta tmp+2
 lda sdy+1
 sbc va+1
 bne ca4
 lda tmp+2
 cmp ddy16
 jmp ca5
: lda sdx
 sec
 sbc va
 sta tmp+2
 lda sdx+1
 sbc va+1
 bne ca4
 lda tmp+2
 cmp ddx16
 jmp ca5
ca4: sec
ca5: lda #0
 bcs :+
 lda #2                      ; Kante: dunkler
: sta edge
 lda va+1                    ; Entfernung in Sechzehntelfeldern
 asl
 asl
 asl
 asl
 sta d2
 lda va
 lsr
 lsr
 lsr
 lsr
 ora d2
 sta d2
; Oberseite des Felds, in dem der Strahl gerade ist (von d1 bis d2)
 ldy #0
 lda (mp),y
 lsr
 sta hh
 cmp eyh
 bcs caup                    ; hoeher als das Auge: Oberseite nicht zu sehen
 lda eyh
 sec
 sbc hh
 tax
 ldy d2
 lda lgt,x
 clc
 adc ldt,y
 tax
 bcs :+
 lda ext,x
 bcc :++
: lda ext+256,x
: clc
 adc #HZ
 bcs caup
 cmp ytop
 bcs caup
 sta yn
 lda hh                      ; Farbe: Boden kariert, Turmdach hell
 bne :+
 lda mx
 eor my
 and #1
 jmp :++
: lda #4
: jsr shade
 jsr fill
caup: lda face               ; ueber die Kante ins naechste Feld
 cmp #2
 bne cysteps
sxa: inc mx
sxb: inc mp
 lda mx
 jmp :+
cysteps:
sya: inc my
 lda mp
 clc
syb: adc #64
 sta mp
 lda mp+1
syc: adc #0
 sta mp+1
 lda my
: and #$c0
 jne caout
 lda d2
 sta d1
 lda mp                      ; Lichtsaeule ueber dem Ziel: bis hierher ist sie frei
 cmp tgt
 bne :+
 lda mp+1
 cmp tgt+1
 bne :+
 lda d1
 cmp #20
 bcc :+
 lda ytop
 sta beam
: ldy #0                      ; Vorderseite des naechsten Turms bei d1
 lda (mp),y
 lsr
 sta hh
 jeq ca9
 cmp eyh
 bcs cahi
 lda eyh
 sec
 sbc hh
 tax
 ldy d1
 lda lgt,x
 clc
 adc ldt,y
 tax
 bcs :+
 lda ext,x
 bcc :++
: lda ext+256,x
: clc
 adc #HZ
 jcs ca9
 bcc cafr
cahi: sbc eyh
 tax
 ldy d1
 lda lgt,x
 clc
 adc ldt,y
 tax
 bcs :+
 lda ext,x
 bcc :++
: lda ext+256,x
: sta yn
 lda #HZ
 sec
 sbc yn
 bcs cafr
 lda #0
cafr: cmp ytop
 bcs ca9
 sta yn
 lda face
 sec
 sbc edge
 jsr shade
 jsr fill
 lda yn                      ; Kante als dunkle Linie
 beq caout
 ldy #0                      ; angepeilt: gelbe Kante
 lda mp
 cmp tcell
 bne :+
 lda mp+1
 cmp tcell+1
 bne :+
 dey
: sty tmp
 ldx yn
 lda col
 lsr
 bcs :+
 lda tmp
 and #$f0
 sta CB,x
 inx
 cpx #VH
 bcs ca9
 sta CB,x
 jmp ca9
: lda CB,x
 and #$f0
 sta CB,x
 lda tmp
 and #$0f
 ora CB,x
 sta CB,x
 inx
 cpx #VH
 bcs ca9
 sta CB,x
ca9: jmp ca1
caout: 
cafar: rts
; Stufe A minus Nebel, Sonderfelder gelb -> c0,c1 (gerade, ungerade Zeile)
shade: sta lev
 lda mp                      ; das Feld vor der Nase
 cmp tcell
 bne :+
 lda mp+1
 cmp tcell+1
 bne :+
 lda lev                     ; nur das Dach blinkt
 cmp #2
 beq :+
 cmp #3
 beq :+
 lda fblink
 cmp #2
 bcs shy
: lda mp+1
 cmp #>GM+4
 bcs :+
 sbc #>GM-4-1
 sta tx+1
 lda mp
 sta tx
 ldy #0
 lda (tx),y
 beq sh1
shy: lda lev                 ; gelb, Seiten gerastert
 cmp #2
 beq shs
 cmp #1
 beq shs
 ldx #5
 bne sh2
shs: ldx #6
 bne sh2
: cmp #>GM+15
 bne sh1
 lda mp
 cmp #$ff
 beq shy
sh1: lda d1
 lsr
 lsr
 lsr
 lsr
 tax
 lda lev
 cmp #1
 bne :+
 cpx #9                      ; Bodenfliesen verschwinden erst spaet
 bcc sh3
: sec
 sbc fog,x
 bcs sh3
 lda #0
sh3: tax
sh2: lda pat0,x
 sta c0
 lda pat1,x
 sta c1
 rts
fog: .byte 0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3
pat0: .byte 0,4,5,6,10,15,14
pat1: .byte 0,0,5,9,10,15,11
; Zeilen yn .. ytop-1 fuellen, ytop = yn
fill: ldx ytop
 dex
 lda yn
 sta ytop
 lda col
 lsr
 bcs fr
 lda c0                      ; links: oberes Halbbyte, speichern
 asl
 asl
 asl
 asl
 sta c0
 lda c1
 asl
 asl
 asl
 asl
 eor c0
 sta tmp                     ; Wechsel je Zeile
 txa
 lsr
 lda c0
 bcc :+
 eor tmp
: 
fl0: sta CB,x
 eor tmp
 cpx yn
 beq :+
 dex
 jmp fl0
: rts
fr: lda c0
 eor c1
 sta tmp
 txa
 lsr
 lda c0
 bcc :+
 eor tmp
: sta tmp+1
fr0: lda CB,x
 ora tmp+1
 sta CB,x
 lda tmp+1
 eor tmp
 sta tmp+1
 cpx yn
 beq :+
 dex
 jmp fr0
: rts
; Puffer -> Bitmap, eine Zeichenspalte
blit: ldy #7
bl0:
 .repeat 16,k
 lda CB+k*8,y
 sta (rp+k*2),y
 .endrepeat
 dey
 bpl bl0
 ldx #30
: lda rp,x
 clc
 adc #8
 sta rp,x
 bcc :+
 inc rp+1,x
: dex
 dex
 bpl :--
 rts
; Farben nach Speicherbereich
zonecol: lda posy+1
 lsr
 lsr
 lsr
 lsr
 sta zone
 lda zoneo
 cmp zone
 beq :+
 dec zcn
 bne :+
 lda zone                    ; erst wenn beide Puffer dran waren
 sta zoneo
 lda #3
 sta zcn
 rts
: lda zone
 cmp zoneo
 beq zc9
 tax
 lda zcol,x
 ldx #0
 ldy bank
 bne zcb
: sta $5c00,x
 sta $5d00,x
 sta $5c00+384,x
 inx
 bne :-
 rts
zcb: sta bmscr,x
 sta bmscr+256,x
 sta bmscr+384,x
 inx
 bne zcb
zc9: rts
zcn: .byte 3
zcol: .byte $4e,$6e,$b5,$28
; ------------------------------------------------------------ Textteil: Adresse, Inhalt, Bedeutung, Karte
.macro HPRINT r,c,adr
 LDW k_s,adr
 ldx #r
 ldy #c
 jsr k_bmprint
.endmacro
lclr: ldx #30                ; Zeile ln: 31 Zeichen
 lda #0
: sta ln,x
 dex
 bpl :-
 sta lnp
 lda #255
 sta ln+31
 rts
ladd: ldy #0                 ; ap anhaengen
 ldx lnp
: lda (ap),y
 bmi :+
 cpx #31
 bcs :+
 sta ln,x
 inx
 iny
 bne :-
: stx lnp
 rts
.macro LADD adr
 LDW ap,adr
 jsr ladd
.endmacro
lnum: jsr k_dec              ; Zahl ohne Vornullen
 ldx #0
: lda k_num,x
 bne :+
 inx
 bne :-
: txa
 clc
 adc #<k_num
 sta ap
 lda #>k_num
 adc #0
 sta ap+1
 jmp ladd
lput: pha                    ; Zeile ln nach Textzeile A
 LDW k_s,ln
 pla
 tax
 ldy #0
 jmp k_bmprint
hud: ldx bank
 lda rbase,x
 sta k_bmp
 jsr lclr                    ; Zeile 16: Adresse und Inhalt
 lda #1
 sta lnp
 LADD th_adr
 lda tcell+1
 sec
 sbc #>GM
 cmp #$0c
 bcc :+
 clc
 adc #$88
: tax
 lda tcell
 jsr lnum
 inc lnp
 LADD th_inh
 lda tcell
 sta bp
 lda tcell+1
 sta bp+1
 ldy #0
 lda (bp),y
 sta hh
 ldx #0
 jsr lnum
 lda hh                      ; druckbar? dann als Zeichen
 beq :+
 cmp #64
 bcs :+
 ldx lnp
 inx
 lda #2
 sta ln,x
 sta ln+2,x
 lda hh
 sta ln+1,x
: lda #17
 jsr lput
; Was ist das?
 jsr whatis
 stx i
 jsr lclr
 inc lnp
 ldx i
 lda wnl,x
 sta ap
 lda wnh,x
 sta ap+1
 jsr ladd
 lda #18
 jsr lput
 jsr lclr
 inc lnp
 ldx i
 lda w1l,x
 sta ap
 lda w1h,x
 sta ap+1
 jsr ladd
 tya
 pha
 lda #19
 jsr lput
 jsr lclr
 inc lnp
 pla
 tay
 lda (ap),y
 cmp #$fe
 bne :+
 iny                         ; zweite Zeile
 tya
 clc
 adc ap
 sta ap
 bcc hu2
 inc ap+1
hu2: jsr ladd
: ldx i                      ; Wort, Liste, Name: gleich ganz vorlesen
 lda hwl,x
 beq :++
 sta bp
 lda hwh,x
 sta bp+1
 jsr lclr
 inc lnp
 LADD th_dort
 ldy #0
 ldx lnp
: lda (bp),y
 cmp #96
 bcs :+
 sta ln,x
 inx
 iny
 cpy #8
 bne :-
: lda #20
 jsr lput
 jsr lclr                    ; Zeit
 inc lnp
 lda view
 bne :+
 LADD th_jetzt
 jmp hu3
: LADD th_vor
 lda view                    ; 16 Bilder je Schritt = 0,32 s
 lsr
 lsr
 clc
 adc view
 ror
 lsr
 ldx #0
 jsr lnum
 LADD th_sek
hu3: lda #21
 jsr lput
 jsr lclr
 inc lnp
 lda tgt+1
 beq hu4
 LADD th_ziel
 jsr compass
 ldx lnp
 sta ln,x
 inc lnp
 inc lnp
 lda va
 ldx #0
 jsr lnum
 LADD th_feld
hu4: lda #22
 jsr lput
 lda grab
 beq :+
 HPRINT 24,1,th_grab
 jmp hu5
: HPRINT 24,1,th_help
hu5: jmp minimap
; Zelle vor der Nase -> X = Text: 0-6 Sonderzellen, 7 System, 8 Tuerme, 9 Schirm, 10 Programm, 11 Mauer, 12 Dachboden, 13 leer, 14 verplombt
whatis: lda plomb
 beq :+
 dec plomb
 ldx #14
 rts
: ldx #NCELL-1
: lda cell_l,x
 cmp tcell
 bne :+
 lda cell_h,x
 cmp tcell+1
 beq wi1
: dex
 bpl :--
 lda tcell+1
 sec
 sbc #>GM
 cmp #3
 bcs :+
 ldx #13
 lda hh
 beq wi9
 ldx #8
 rts
: ldx #7
 cmp #4
 bcc wi9
 ldx #9
 cmp #8
 bcc wi9
 ldx #10
 cmp #12
 bcc wi9
 bne :+
 ldx #11
 lda hh
 cmp #255
 beq wi9
: ldx #12
wi9: rts
wi1: lda cgrp,x
 tax
 rts
wnl: .byte <u0,<u1,<u2,<u3,<u4,<u5,<u6,<u7,<u8,<u9,<u10,<u11,<u12,<u13,<u14
wnh: .byte >u0,>u1,>u2,>u3,>u4,>u5,>u6,>u7,>u8,>u9,>u10,>u11,>u12,>u13,>u14
u0: .byte "LICHT",$ff
u1: .byte "T]RSCHLOSS",$ff
u2: .byte "Z[HLER",$ff
u3: .byte "DAS WORT",$ff
u4: .byte "LISTE DES L\SCHERS",$ff
u5: .byte "DEIN NAME",$ff
u6: .byte "KUNO",$ff
u7: .byte "SYSTEMZELLE",$ff
u8: .byte "IRGENDEIN TURM",$ff
u9: .byte "BILDSCHIRM",$ff
u10: .byte "PROGRAMM",$ff
u11: .byte "MAUER",$ff
u12: .byte "DACHBODEN",$ff
u13: .byte "NICHTS",$ff
u14: .byte "VERPLOMBT",$ff
w1l: .byte <v0,<v1,<v2,<v3,<v4,<v5,<v6,<v7,<v8,<v9,<v10,<v11,<v12,<v13,<v14
w1h: .byte >v0,>v1,>v2,>v3,>v4,>v5,>v6,>v7,>v8,>v9,>v10,>v11,>v12,>v13,>v14
v0: .byte "0 = AUS. ALLES ANDERE = AN.",$fe,"FEUER, DANN HOCH.",$ff
v1: .byte "EINE ZIFFER VON DREIEN.",$fe,"DAS BILD KENNT SIE.",$ff
v2: .byte "LEIDER NUR 9. NACH OBEN IST",$fe,"NOCH PLATZ BIS 255.",$ff
v3: .byte "WAR MAL EIN WORT.",$fe,"F1 DREHT DIE ZEIT ZUR]CK.",$ff
v4: .byte "WER HIER STEHT, WIRD GEL\SCHT.",$fe,"EIN BUCHSTABE [NDERT ALLES.",$ff
v5: .byte "SO NENNT DICH KUNO.",$fe,"[NDERN IST ERLAUBT. SPASS AUCH.",$ff
v6: .byte "1 = SITZT FEST. 0 = FREI.",$fe,"ER HAT DEN MANTEL SCHON AN.",$ff
v7: .byte "DAVON LEBT DIE MASCHINE.",$fe,"BITTE NICHT ANFASSEN.",$ff
v8: .byte "NIEMAND WEISS, WOF]R DAS IST.",$fe,"SEIT 1982.",$ff
v9: .byte "EIN ZEICHEN AUF DEM SCHIRM.",$fe,"[NDERST DU IHN, STEHT ER DA.",$ff
v10: .byte "HIER WOHNT BASIC.",$fe,"ZEILE F]R ZEILE.",$ff
v11: .byte "255. H\HER GEHT ES NICHT.",$fe,"TIEFER SCHON.",$ff
v12: .byte "38911 BYTES FREI. BEINAHE.",$ff
v13: .byte "EINE NULL. SEHR FLACH.",$ff
v14: .byte "FINGER WEG, DAVON LEBT ER.",$ff
hwl: .byte 0,0,0,<C_WORT,<C_LIST,<C_NAME,0,0,0,0,0,0,0,0,0
hwh: .byte 0,0,0,>C_WORT,>C_LIST,>C_NAME
th_dort: .byte "DORT STEHT: ",$ff
th_adr: .byte "ADRESSE ",$ff
th_inh: .byte "INHALT ",$ff
th_jetzt: .byte "ZEIT: JETZT",$ff
th_vor: .byte "ZEIT: VOR ",$ff
th_sek: .byte " SEKUNDEN",$ff
th_ziel: .byte "GELBER TURM: ",$ff
th_feld: .byte " FELDER",$ff
th_grab: .byte "HOCH/RUNTER [NDERT  FEUER LOSLASSEN    ",$ff
th_help: .byte "FEUER ANFASSEN  F1/F3 ZEIT  F7 ZUR]CK  ",$ff
; Pfeil zum Ziel (A) und Entfernung in Feldern (va)
compass: lda tgt             ; Zielspalte / -zeile
 and #63
 sec
 sbc posx+1
 sta tmp+2
 lda tgt+1
 sec
 sbc #>GM
 asl
 asl
 sta tmp+3
 lda tgt
 asl
 rol
 rol
 and #3
 ora tmp+3
 sec
 sbc posy+1
 sta tmp+3
 lda tmp+2                   ; groesserer Betrag
 bpl :+
 eor #255
 clc
 adc #1
: sta va
 lda tmp+3
 bpl :+
 eor #255
 clc
 adc #1
: cmp va
 bcc :+
 sta va
: lda ang                    ; voraus = dx*cos + dy*sin, rechts = dy*cos - dx*sin
 clc
 adc #64
 tay
 lda sintab,y
 sta c0
 ldy ang
 lda sintab,y
 sta c1
 lda tmp+2
 ldx c0
 jsr smul
 sta vb
 lda tmp+3
 ldx c1
 jsr smul
 clc
 adc vb
 sta vb                      ; voraus
 lda tmp+3
 ldx c0
 jsr smul
 sta vb+1
 lda tmp+2
 ldx c1
 jsr smul
 eor #255
 sec
 adc vb+1
 sta vb+1                    ; rechts
 bpl :+
 eor #255
 clc
 adc #1
: sta tmp
 lda vb
 bpl :+
 eor #255
 clc
 adc #1
: cmp tmp
 bcc :++
 lda vb
 bmi :+
 lda #86
 rts
: lda #87
 rts
: lda vb+1
 bmi :+
 lda #89
 rts
: lda #88
 rts
smul: sta tmp+4              ; vorzeichenbehaftet A*X/128 -> A (|A| < 64)
 stx tmp+5
 eor tmp+5
 php
 lda tmp+5
 bpl :+
 eor #255
 clc
 adc #1
: tax
 lda tmp+4
 bpl :+
 eor #255
 clc
 adc #1
: jsr mul
 asl prl
 rol
 plp
 bpl :+
 eor #255
 clc
 adc #1
: rts
; Karte 64x64 Punkte, Spalten 31-38, Zeilen 16-23
minimap: lda k_bmp
 clc
 adc #>(16*320+31*8)
 sta bp+1
 lda #<(16*320+31*8)
 sta bp
 lda #0
 sta ap
 lda #>GM
 sta ap+1
 lda #8
 sta cc
mm1: lda #0
 sta j                       ; Punktzeile
mm2: lda #0
 sta i                       ; Byte
mm3: ldy #7
 ldx #0
: lda (ap),y
 cmp #1
 ror tmp
 dey
 bpl :-
 lda ap
 clc
 adc #8
 sta ap
 bcc :+
 inc ap+1
: lda i
 asl
 asl
 asl
 ora j
 tay
 lda tmp
 sta (bp),y
 inc i
 lda i
 cmp #8
 bne mm3
 inc j
 lda j
 cmp #8
 bne mm2
 lda bp
 clc
 adc #<320
 sta bp
 lda bp+1
 adc #>320
 sta bp+1
 dec cc
 bne mm1
 lda posx+1                  ; Standort und Ziel blinken
 ldy posy+1
 jsr mmdot
 lda tgt+1
 beq :+
 lda k_frm
 and #16
 beq :+
 lda tgt+1
 sec
 sbc #>GM
 asl
 asl
 sta tmp
 lda tgt
 asl
 rol
 rol
 and #3
 ora tmp
 tay
 lda tgt
 and #63
 jsr mmdot
: rts
mmdot: sta tmp               ; 3x3-Punkt umkehren
 tya
 lsr
 lsr
 lsr
 tax
 lda k_bmp
 clc
 adc #>(16*320+31*8)
 sta bp+1
 lda #<(16*320+31*8)
 sta bp
: cpx #0
 beq :+
 lda bp
 clc
 adc #<320
 sta bp
 lda bp+1
 adc #>320
 sta bp+1
 dex
 jmp :-
: tya
 and #7
 sta tmp+1
 lda tmp
 and #$38
 ora tmp+1
 tay
 lda tmp
 and #7
 tax
 lda mbit,x
 eor (bp),y
 sta (bp),y
 tya
 and #7
 beq :+
 dey
 lda mbit,x
 eor (bp),y
 sta (bp),y
 iny
: tya
 and #7
 cmp #7
 beq :+
 iny
 lda mbit,x
 eor (bp),y
 sta (bp),y
: rts
mbit: .byte $c0,$e0,$70,$38,$1c,$0e,$07,$03
