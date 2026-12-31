; ============================================================ Analyse: Lied laden, im virtuellen 6502 laufen lassen, Protokoll, Streifen und Takt in die REU
; REU: $100000 Plattenbilder  $200000/$500000 Protokoll (128 Byte je Bild)  $800000/$840000 Streifen (3 Stimmen) + Anschlaege  $900000 Gaeste  $A00000 Sammlung (16 x 64 KB)
NMAX = 15000                  ; Bilder je Lied (5 Minuten)
NLIB = 16
.segment "ZEROPAGE"
ip: .res 2
ip2: .res 2
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
.segment "DATA"
ast: .res 2                   ; 0 leer 1 laedt 2 rechnet 3 fertig 4 abgelehnt
dtrk: .res 2
alo: .res 2                   ; fertig gerechnete Bilder
ahi: .res 2
lst: .res 2                   ; Ladeschritt
lsh: .res 2
adk: .res 1                   ; Deck in Arbeit (255 keins)
adks: .res 1                  ; *32
vbusy: .res 1                 ; 0 frei 1 init 2 play laeuft
initl: .res 2
inith: .res 2
playl: .res 2
playh: .res 2
isong: .res 2
spd: .res 2
loadl: .res 2
loadh: .res 2
dofs: .res 2                  ; Beginn der Daten in der Datei
remh: .res 2                  ; restliche Laenge
reml: .res 2
lcnt: .res 1
n418: .res 1
adlt: .res 1                  ; Bilder in Folge mit vielen $D418
greg: .res 64
pgate: .res 8                 ; je Deck 4: Gate vorher
elev: .res 8                  ; Huellkurve
eatt: .res 8
aons: .res 1
stbuf: .res 48                ; Streifenzelle je Deck 24
btl: .res 2                   ; Takt: Schlag in 1/16 Bild, 0 = unbekannt
bth: .res 2
bp0l: .res 2                  ; erster Schlag
bp0h: .res 2
bten: .res 4                  ; BPM*10 (lo, lo, hi, hi)
bst: .res 1
blg: .res 2
bbl: .res 2
bmx: .res 3
bsum: .res 3
bwin: .res 1
bcnt: .res 2
msgn: .res 1                  ; Meldung, 0 keine
msgt: .res 1
hdr: .res 128
bas: .res 6                   ; Tonhoehe der Stimmen aufsummiert (fuer die Bassstimme)
basv: .res 2
.segment "RODATA"
eat: .byte 255,255,255,212,134,91,75,64,51,20,10,6,5,2,1,1
edc: .byte 1,9,48,84,127,159,173,183,196,230,243,248,249,254,255,255
hgt: .byte $00,$10,$18,$18,$38,$38,$3c,$3c,$7c,$7c,$7e,$7e,$fe,$fe,$ff,$ff   ; Pegel -> Zeilen
.segment "CODE"
dkbit: .byte 0,32
; X = Deck, A = Lied
dload: sta dtrk,x
 lda #1
 sta ast,x
 lda #0
 sta lst,x
 sta lsh,x
 sta alo,x
 sta ahi,x
 sta btl,x
 sta bth,x
 sta bp0l,x
 sta bp0h,x
 sta bten,x
 sta bten+2,x
 jsr dreset
 cpx adk                      ; lief dort noch etwas: weg damit
 bne :+
 lda #0
 sta vbusy
 sta bst
 lda #255
 sta adk
: rts
; ---- eine Portion Arbeit, bis das Bild um ist
ana: lda k_frm
 cmp vfr
 beq :+
 rts
: lda bst
 beq :+
 jsr bstep
 jmp ana
: lda vbusy
 bne an5
 jsr anpick                   ; -> X, 255 nichts zu tun
 cpx #255
 bne :+
 rts
: cpx adk
 beq an2
 txa
 pha
 lda adk
 bmi :+
 jsr vflush
: pla
 sta adk
 tax
 lda dkbit,x
 sta adks
 txa
 asl
 asl
 sta adk4
 txa
 clc
 adc #$90
 sta gimg
 jsr vload
an2: ldx adk
 lda ast,x
 cmp #1
 bne :+
 jsr lstep
 jmp ana
: lda #0                      ; naechstes Bild des Liedes
 sta lcnt
 sta n418
 sta aons
 sta ga
 sta gx
 sta gy
 lda #3
 sta vlim
 lda playh,x
 tay
 lda playl,x
 sty tX
 ldx tX
 jsr vcall
 lda #2
 sta vbusy
an5: jsr vrun
 cmp #0
 bne :+
 rts
: cmp #2
 bne :+
 lda #0
 sta vbusy
 lda #M_CRASH
 jmp areject
: lda vbusy
 cmp #1
 bne :+
 lda #0
 sta vbusy
 jsr iniend
 jmp ana
: lda #0
 sta vbusy
 jsr endfr
 jmp ana
anpick: ldx #255              ; das Deck mit dem kleineren Vorsprung
 lda ast
 jsr aneed
 bcc ap1
 ldx #0
 lda ast+1
 jsr aneed
 bcc ap9
 lda ast                      ; Laden geht vor
 cmp #1
 beq ap9
 lda ast+1
 cmp #1
 beq ap2
 sec                          ; Vorsprung A - Vorsprung B
 lda alo
 sbc ps2
 sta t0
 lda ahi
 sbc ps3
 sta t1
 sec
 lda alo+1
 sbc ps2+1
 sta t2
 lda ahi+1
 sbc ps3+1
 cmp t1
 bcc ap2
 rts
ap1: lda ast+1
 jsr aneed
 bcc ap9
ap2: ldx #1
ap9: rts
aneed: cmp #1
 beq :+
 cmp #2
 beq :+
 clc
 rts
: sec
 rts
areject: ldx adk              ; A = Meldung
 sta msgn
 sta k_sbuf+3                 ; auch auf die Handys
 lda #250
 sta msgt
 lda #4
 sta ast,x
 lda dtrk,x
 sta k_sbuf+2
 ldx #255
 ldy #2
 lda #2
 jmp k_send
; ---- Ladeschritte
clrst: sta $df06              ; Bank A, Seite Y: 8 KB Null (feste C64-Adresse)
 sty $df05
 lda #<zero
 sta $df02
 lda #>zero
 sta $df03
 lda #0
 sta $df04
 sta $df07
 sta $df09
 lda #$20
 sta $df08
 lda #$80
 sta $df0a
 lda #$90
 sta $df01
 lda #0
 sta $df0a
 rts
.segment "DATA"
zero: .byte 0
.segment "CODE"
lstep: ldy $d012               ; grosse DMA nur, wenn kein Rasterwechsel naht (Zeile 212-255)
 cpy #212
 bcs :+
 rts
: lda lst,x
 cmp #32
 bcs ls2
 inc lst,x                    ; 0-7 Gast loeschen, 8-31 Streifen und Anschlaege
 cmp #8
 bcs :+
 asl
 asl
 asl
 asl
 asl
 tay
 lda gimg
 jmp clrst
: sec
 sbc #8
 pha
 and #7
 asl
 asl
 asl
 asl
 asl
 tay
 pla
 lsr
 lsr
 lsr
 sta t0
 lda sbank,x
 ora t0
 jmp clrst
sbank: .byte $80,$84
ls2: jne ls3
 inc lst,x
 lda sbank,x                  ; Anschlaege: 16 KB
 ora #3
 ldy #0
 jsr clrst
 ldx adk
 lda sbank,x
 ora #3
 ldy #$20
 jsr clrst
 ldx #2                       ; RTS an die ueblichen Ausgaenge des Betriebssystems
: lda eatab,x
 sta k_r
 lda #$ea
 sta k_r+1
 lda gimg
 sta k_r+2
 LDW k_c,rtsb
 LDW k_n,1
 txa
 pha
 jsr k_stash
 pla
 tax
 dex
 bpl :-
 LDW k_c,hdr                  ; Kopf holen und pruefen
 lda #0
 sta k_r
 sta k_r+1
 ldx adk
 lda dtrk,x
 clc
 adc #$a0
 sta k_r+2
 LDW k_n,128
 jsr k_fetch
 jsr chkhdr
 beq :+
 jmp areject
: rts
eatab: .byte $31,$7e,$81
.segment "DATA"
rtsb: .byte $60
.segment "CODE"
; Kopf in hdr pruefen -> A = Meldung oder 0
chkhdr: ldx adk
 lda hdr+1
 cmp #'S'+32
 bne hx1
 lda hdr+2
 cmp #'I'+32
 bne hx1
 lda hdr+3
 cmp #'D'+32
 bne hx1
 lda hdr
 cmp #'R'+32
 bne :+
 lda #M_RSID
 rts
: cmp #'P'+32
 beq :+
hx1: lda #M_KEIN
 rts
: lda hdr+4
 bne hx1
 lda hdr+5
 beq hx1
 cmp #5
 bcs hx1
 cmp #2
 bcc hx2
 lda hdr+$77                  ; Kennzeichen: MUS, NTSC
 and #1
 bne hx1
 lda hdr+$77
 and #$0c
 cmp #8
 bne :+
 lda #M_NTSC
 rts
: lda hdr+5
 cmp #3
 bcc hx2
 lda hdr+$7a
 ora hdr+$7b
 beq hx2
 lda #M_2SID
 rts
hx2: lda hdr+6
 bne hx1
 lda hdr+7
 sta dofs,x
 cmp #$76
 beq :+
 cmp #$7c
 bne hx1
: lda hdr+12
 ora hdr+13
 bne :+
 lda #M_NOPL
 rts
: lda hdr+13
 sta playl,x
 lda hdr+12
 sta playh,x
 lda hdr+16                   ; Lied 1-256
 bne :+
 lda hdr+17
 bne :++
: lda #1
: sec
 sbc #1
 sta isong,x
 cmp #32
 bcc :+
 lda #31
: tay                         ; Tempobit
 lsr
 lsr
 lsr
 eor #3
 sta t0
 tya
 and #7
 tay
 lda ptab2,y
 ldy t0
 and hdr+18,y
 sta spd,x
 lda dtrk,x                   ; Laenge
 tay
 lda libl,y
 sec
 sbc dofs,x
 sta reml,x
 lda libh,y
 sbc #0
 sta remh,x
 bcs :+
 jmp hx1
: lda hdr+9
 sta loadl,x
 lda hdr+8
 sta loadh,x
 ora loadl,x
 bne :+
 lda dofs,x                   ; Ladeadresse steht vor den Daten (hoechstens hdr+125)
 tay
 lda hdr,y
 sta loadl,x
 lda hdr+1,y
 sta loadh,x
 lda dofs,x
 clc
 adc #2
 sta dofs,x
 sec
 lda reml,x
 sbc #2
 sta reml,x
 lda remh,x
 sbc #0
 sta remh,x
 jcc hx1
: lda reml,x
 ora remh,x
 jeq hx1
 lda loadh,x
 cmp #2
 jcc hx1
 clc
 lda loadl,x
 adc reml,x
 sta t0
 lda loadh,x
 adc remh,x
 bcc :+
 ora t0
 jne hx1
: lda hdr+11
 sta initl,x
 lda hdr+10
 sta inith,x
 ora initl,x
 bne :+
 lda loadl,x
 sta initl,x
 lda loadh,x
 sta inith,x
: lda #0
 rts
ptab2: .byte 1,2,4,8,16,32,64,128
; ---- 33..: Daten kopieren, 512 Byte je Schritt; 255: init
ls3: cmp #33
 bne ls5
 lda reml,x
 sta k_n
 lda #0
 sta k_n+1
 lda remh,x
 cmp #2
 bcc :+
 lda #0
 sta k_n
 lda #2
: sta k_n+1
 ora k_n
 beq ls4
 LDW k_c,cbuf
 lda dofs,x
 sta k_r
 lda lsh,x
 sta k_r+1
 lda dtrk,x
 clc
 adc #$a0
 sta k_r+2
 jsr k_fetch
 ldx adk
 lda loadl,x
 sta k_r
 lda loadh,x
 clc
 adc lsh,x
 sta k_r+1
 lda gimg
 sta k_r+2
 jsr k_stash
 ldx adk
 lda lsh,x
 clc
 adc #2
 sta lsh,x
 sec
 lda reml,x
 sbc k_n
 sta reml,x
 lda remh,x
 sbc k_n+1
 sta remh,x
 rts
ls4: lda #34
 sta lst,x
 rts
ls5: jsr vload                ; Gast frisch aus der REU, dann init
 lda #$2f
 sta gzp
 lda #$37
 sta gzp+1
 ldx adk
 ldy adks
 lda #0
 sta gi
 sta gc
 sta gv
 sta gx
 sta gy
 sta lcnt
 sta aons
 sta n418
 sta adlt
 sta cia
 sta cia+1
 sta bas
 sta bas+1
 sta bas+2
 sta bas+3
 sta bas+4
 sta bas+5
 lda #25
 sta t0
 lda #0
: sta greg,y
 iny
 dec t0
 bne :-
 txa
 asl
 asl
 tay
 lda #0
 sta pgate,y
 sta pgate+1,y
 sta pgate+2,y
 sta elev,y
 sta elev+1,y
 sta elev+2,y
 sta eatt,y
 sta eatt+1,y
 sta eatt+2,y
 lda isong,x
 sta ga
 lda #40
 sta vlim
 lda inith,x
 tay
 lda initl,x
 sty tX
 ldx tX
 jsr vcall
 lda #1
 sta vbusy
 rts
; ---- init fertig: Tempo pruefen
iniend: ldx adk
 lda #2
 sta ast,x
 lda cia+1
 beq ie1
 cmp #$4b                     ; Zeitgeber: 50 Hz sind $4CC7 = 19655
 bcc ie2
 cmp #$50
 bcs ie3
 rts
ie1: lda spd,x                ; Zeitgeber verlangt, aber nicht gestellt: 60 Hz
 bne ie3
 rts
ie2: lda spd,x
 beq :+
 lda #M_MULTI
 jmp areject
ie3: lda spd,x
 beq :+
 lda #M_60HZ
 jmp areject
: rts
; ---- Schreibzugriff auf den SID: A = Register, wv = Wert
sidw: sta tA
 ldy lcnt
 inc lcnt
 cpy #48
 bcs :+
 tya
 asl
 tay
 lda tA
 sta arec+27,y
 lda wv
 sta arec+28,y
: lda tA
 ora adks
 tay
 lda wv
 sta greg,y
 ldy tA
 cpy #24
 bne :+
 inc n418
 rts
: lda gvt,y                   ; Steuerregister?
 bmi sw9
 ora adk4
 tax
 lda wv
 and #1
 bne :+
 sta pgate,x
 rts
: lda pgate,x                 ; Anschlag
 bne sw9
 inc pgate,x
 lda #1
 sta eatt,x
 ldx gvt,y
 lda aons
 ora ptab2,x
 sta aons
sw9: rts
gvt: .byte 255,255,255,255,0,255,255,255,255,255,255,1,255,255,255,255,255,255,2,255,255,255,255,255,255
.segment "DATA"
adk4: .res 1
.segment "CODE"
; ---- ein Bild des Liedes ist gerechnet: ablegen
endfr: lda n418               ; mehr als 4 Lautstaerken je Bild, 4 Bilder lang: gesampelte Klaenge
 cmp #5
 bcc :+
 inc adlt
 lda adlt
 cmp #4
 bcc :++
 lda #M_DIGI
 jmp areject
: lda #0
 sta adlt
: lda lcnt
 cmp #49
 bcc :+
 lda #255
: sta arec
 lda aons
 sta arec+1
 ldy adks
 ldx #0
: lda greg,y
 sta arec+2,x
 iny
 inx
 cpx #25
 bne :-
 lda adk
 asl
 asl
 sta adk4
 lda #0
 sta arec+126
 sta t3                       ; Gewicht der Anschlaege
 ldx #0                       ; ---- Huellkurven und Streifen
ef1: stx t2
 txa
 ora adk4
 tay
 lda rofs,x
 tax                          ; X = Registerbeginn
 lda arec+6,x                 ; Steuerregister
 lsr
 bcc ef4
 lda eatt,y
 beq ef3
 lda arec+7,x                 ; Anstieg
 lsr
 lsr
 lsr
 lsr
 tax
 lda elev,y
 clc
 adc eat,x
 bcc ef6
 lda #0
 sta eatt,y
 lda #255
 bne ef6
ef3: lda arec+8,x             ; Halten
 and #$f0
 sta t0
 lsr
 lsr
 lsr
 lsr
 ora t0
 sta t0
 lda arec+7,x
 and #15
 tax
 lda elev,y
 cmp t0
 bcc ef6
 jsr emul
 cmp t0
 bcs ef6
 lda t0
 jmp ef6
ef4: lda arec+8,x             ; Ausklingen
 and #15
 tax
 lda elev,y
 jsr emul
ef6: sta elev,y
 lsr
 lsr
 lsr
 lsr
 ldx t2
 sta arec+123,x
 tay
 lda hgt,y
 sta t0
 ldy rofs,x                   ; Rauschen?
 lda arec+6,y
 bpl :+
 lda arec+126
 ora ptab2,x
 sta arec+126
: lda aons
 and ptab2,x
 beq ef7
 lda #255
 sta t0
 inc t3
 lda arec+6,y                 ; Rauschen oder tiefe Toene zaehlen dreifach
 bmi :+
 lda arec+3,y
 cmp #5
 bcs ef7
: inc t3
 inc t3
ef7: ldy adk                   ; Bassstimme: mittlere Tonhoehe der ersten 1024 Bilder, Stille zaehlt als hoch
 lda ahi,y
 cmp #4
 bcs ef9
 ldy rofs,x
 lda arec+123,x
 beq :+
 lda arec+3,y
 cmp #63
 bcc :++
: lda #63
: clc
 adc bas,x
 sta bas,x
 bcc :+
 inc bas+3,x
:
ef9: jsr spix
 ldx t2
 inx
 cpx #3
 jne ef1
 ldx adk                      ; ---- Protokollsatz ablegen
 lda #0
 sta k_r
 lda ahi,x
 lsr
 sta k_r+2
 lda alo,x
 ror
 sta k_r+1
 ror k_r
 lda k_r
 and #$80
 sta k_r
 lda k_r+2
 clc
 adc lbank,x
 sta k_r+2
 LDW k_c,arec
 LDW k_n,128
 jsr k_stash
 ldx adk                      ; Anschlaege
 lda t3
 cmp #8
 bcc :+
 lda #7
: sta arec
 lda alo,x
 sta k_r
 lda ahi,x
 sta k_r+1
 lda sbank,x
 ora #3
 sta k_r+2
 LDW k_n,1
 jsr k_stash
 ldx adk
 lda alo,x
 and #3
 cmp #3
 bne :+
 jsr sstash
 ldx adk
: inc alo,x
 bne :+
 inc ahi,x
: lda ahi,x
 cmp #>NMAX
 bne :+
 lda alo,x
 cmp #<NMAX
 bne :+
 lda #3
 sta ast,x
: lda ahi,x                   ; Takt suchen nach 1024 und noch einmal nach 4096 Bildern
 ldy alo,x
 bne :+
 cmp #4
 beq ef8
 cmp #16
 bne :+
 lda synon,x
 ora lpon,x
 beq ef8
: rts
ef8: lda #6                   ; Takt suchen, sobald die Rasterzeile es erlaubt
 sta bst
 rts
rofs: .byte 0,7,14
lbank: .byte $20,$50
emul: sta mq                  ; A * edc,X / 256, Y und t bleiben
 lda edc,x
 sta mr
 lda #0
 ldx #8
 lsr mq
: bcc :+
 clc
 adc mr
: ror
 ror mq
 dex
 bne :--
 rts
.segment "ZEROPAGE"
mq: .res 1
mr: .res 1
.segment "CODE"
; Streifen: zwei Punkte breit je Bild, X = Stimme, t0 = Zeilenmaske
spix: txa
 asl
 asl
 asl
 ldy adk
 beq :+
 clc
 adc #24
: sta t1
 lda alo,y
 and #3
 tay
 bne sp2                      ; neue Zelle
 ldx t1
 lda #0
 .repeat 8,i
 sta stbuf+i,x
 .endrepeat
 ldx t2
sp2: lda arec+126             ; Rauschen: duenner
 and ptab2,x
 beq :+
 lda spm2,y
 bne :++
: lda spm1,y
: sta mq
 ldx t1
 ldy #8
: lsr t0
 bcc :+
 lda stbuf,x
 ora mq
 sta stbuf,x
: inx
 dey
 bne :--
 rts
spm1: .byte $c0,$30,$0c,$03
spm2: .byte $80,$20,$08,$02
sstash: lda #0                ; drei Zellen in die REU: Spalte 20 + Bild/4
 sta t2
ss1: ldx adk
 lda ahi,x
 lsr
 sta t1
 lda alo,x
 ror
 lsr t1
 ror
 clc
 adc #20
 bcc :+
 inc t1
: asl
 rol t1
 asl
 rol t1
 asl
 rol t1
 sta k_r
 lda t1
 sta k_r+1
 lda sbank,x
 ora t2
 sta k_r+2
 lda t2
 asl
 asl
 asl
 cpx #1
 bcc :+
 adc #23
: clc
 adc #<stbuf
 sta k_c
 lda #>stbuf
 adc #0
 sta k_c+1
 LDW k_n,8
 jsr k_stash
 inc t2
 lda t2
 cmp #3
 bne ss1
 rts
; ---- Takt finden. Fenster der Anschlaege in BB, Abstaende von vier Schlaegen 70-142 Bilder (170-85 BPM)
BB = $c000
bstart: lda $d012
 cmp #212
 bcs :+
 rts
: jsr vflush            ; der Cache macht Platz
 ldx adk
 lda ahi,x
 cmp #16
 bcc :+
 lda #16
: sta bwin                    ; Seiten
 sta k_n+1
 lda #0
 sta k_n
 sta k_r
 sta k_r+1
 lda sbank,x
 ora #3
 sta k_r+2
 LDW k_c,BB
 jsr k_fetch
 lda #70
 sta blg
 lda #0
 sta blg+1
 sta bmx
 sta bmx+1
 sta bmx+2
 lda #1
 sta bst
 rts
bstep: lda bst
 cmp #6
 beq bstart
 cmp #1
 bne bs2
 lda #0                       ; ---- grob: vier und acht Schlaege
 sta bsum
 sta bsum+1
 sta bsum+2
 jsr bcorr
 asl blg
 rol blg+1
 jsr bcorr
 lsr blg+1
 ror blg
 jsr bbest
 inc blg
 lda blg
 cmp #143
 bne bs9
 lda bmx
 ora bmx+1
 ora bmx+2
 bne :+
 lda #5                       ; gar nichts
 sta bst
 rts
: lda bbl                     ; fein: sechzehn Schlaege = 4 * Abstand, -4..+4
 sta blg
 lda #0
 sta blg+1
 asl blg
 rol blg+1
 asl blg
 rol blg+1
 sec
 lda blg
 sbc #4
 sta blg
 bcs :+
 dec blg+1
: lda #0
 sta bmx
 sta bmx+1
 sta bmx+2
 lda #9
 sta bcnt
 inc bst
bs9: rts
bs2: cmp #2
 bne bs3
 lda #0
 sta bsum
 sta bsum+1
 sta bsum+2
 jsr bcorr
 jsr bbest
 inc blg
 bne :+
 inc blg+1
: dec bcnt
 bne bs9
 inc bst
 rts
bs3: cmp #3
 bne bs5
 jsr bphase
 inc bst
 rts
bs5: cmp #4
 bne bs4
 jsr bphpg
 bne bs9
 jsr bphend
 inc bst
 rts
bs4: lda #0
 sta bst
 jmp vload
bbest: ldx #2                 ; bsum > bmx?
 sec
 lda bmx
 sbc bsum
 lda bmx+1
 sbc bsum+1
 lda bmx+2
 sbc bsum+2
 bcs :++
: lda bsum,x
 sta bmx,x
 dex
 bpl :-
 lda blg
 sta bbl
 lda blg+1
 sta bbl+1
: rts
; Summe Anschlag(i)*Anschlag(i+blg) -> bsum dazu
bcorr: lda #0
 sta ip
 lda #>BB
 sta ip+1
 lda blg
 sta ip2
 lda blg+1
 clc
 adc #>BB
 sta ip2+1
 lda bwin                     ; Seiten - 1 - blg hi
 clc
 sbc blg+1
 sta t0
 beq bc9
 bmi bc9
 ldy #0
bc1: lda (ip),y
 beq bc2
 asl
 asl
 asl
 ora (ip2),y
 tax
 lda mul8,x
 clc
 adc bsum
 sta bsum
 bcc bc2
 inc bsum+1
 bne bc2
 inc bsum+2
bc2: iny
 bne bc1
 inc ip+1
 inc ip2+1
 dec t0
 bne bc1
bc9: rts
mul8: .repeat 8,i
 .repeat 8,j
 .byte i*j
 .endrepeat
 .endrepeat
; ---- Lage der Schlaege: Anschlaege nach (Bild mod Schlag) sammeln
bphase: ldx #0
 txa
: sta bacc,x
 inx
 cpx #96
 bne :-
 sta t0                       ; Lage in 1/16 Bild
 sta t1
 sta ip
 lda #>BB
 sta ip+1
 lda bwin
 sta bpgn
 lda #0
 sta bphs
 sta bphs+1
 rts
bphpg: lda bphs               ; eine Seite; Z=1: letzte
 sta t0
 lda bphs+1
 sta t1
 lda bwin
 sec
 sbc bpgn
 clc
 adc #>BB
 sta ip+1
 lda #0
 sta ip
 ldy #0
bh1: lda (ip),y
 beq bh2
 sta t3
 lda t1                       ; Fach = Lage >> 4
 asl
 asl
 asl
 asl
 sta mq
 lda t0
 lsr
 lsr
 lsr
 lsr
 ora mq
 tax
 lda bacc,x
 clc
 adc t3
 sta bacc,x
 bcc bh2
 inc bacc+48,x
bh2: clc
 lda t0
 adc #16
 sta t0
 bcc :+
 inc t1
: sec
 lda t0
 sbc bbl
 tax
 lda t1
 sbc bbl+1
 bcc :+
 sta t1
 stx t0
: iny
 jne bh1
 lda t0
 sta bphs
 lda t1
 sta bphs+1
 dec bpgn
 rts
bphend: lda #0
 sta t0
 sta t1
 ldx #47
: lda t0
 cmp bacc,x
 lda t1
 sbc bacc+48,x
 bcs :+
 lda bacc,x
 sta t0
 lda bacc+48,x
 sta t1
 stx t2
: dex
 bpl :--
 lda #0
 sta t1
 lda t2
 asl
 asl
 asl
 asl
 rol t1
 ldx adk
 sta bp0l,x
 lda t1
 sta bp0h,x
 lda bbl
 sta btl,x
 lda bbl+1
 sta bth,x
 LDW mm,480000&$ffff          ; BPM*10 = 480000 / Schlag
 lda #^480000
 sta mm+2
 lda #0
 sta mm+3
 lda bbl
 sta md
 lda bbl+1
 sta md+1
 jsr div32
 ldx adk
 lda mm
 sta bten,x
 lda mm+1
 sta bten+2,x
 ldy #0                       ; tiefste Stimme
 lda bas+4
 cmp bas+3
 bcs :+
 ldy #1
: lda bas+5
 cmp bas+3,y
 bcs :+
 ldy #2
: tya
 sta basv,x
 jmp newtempo
.segment "DATA"
bacc: .res 96
bphs: .res 2
bpgn: .res 1
; ---- Rechenhilfen
.segment "ZEROPAGE"
mm: .res 4                    ; Zahl / Quotient
md: .res 2                    ; Teiler / Faktor
me: .res 3                    ; Rest
.segment "CODE"
div32: lda #0                 ; mm = mm / md, Rest me
 sta me
 sta me+1
 ldx #32
dv1: asl mm
 rol mm+1
 rol mm+2
 rol mm+3
 rol me
 rol me+1
 bcs dv2
 lda me+1
 cmp md+1
 bcc dv3
 bne dv2
 lda me
 cmp md
 bcc dv3
dv2: lda me
 sbc md
 sta me
 lda me+1
 sbc md+1
 sta me+1
 inc mm
dv3: dex
 bne dv1
 rts
mul16: lda #0                 ; mm(32) = mm(16) * md(16)
 sta mm+2
 sta mm+3
 ldx #17
 clc
mu1: ror mm+3
 ror mm+2
 ror mm+1
 ror mm
 bcc mu2
 clc
 lda mm+2
 adc md
 sta mm+2
 lda mm+3
 adc md+1
 sta mm+3
mu2: dex
 bne mu1
 rts
