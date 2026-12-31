; ============================================================ Die beiden Decks: Lage, Tempo, Tonhoehe, Schleifen, Scratchen, Mischen. Ausgabe als Liste, die der IRQ schreibt
.segment "ZEROPAGE"
dk: .res 1
dks: .res 1
ev: .res 1
er: .res 1
qn: .res 1
qrdy: .res 1
.segment "DATA"
; ---- je Deck (Index 0/1)
play: .res 2                  ; Motor an
mot: .res 2                   ; 0-32 Drehzahl
rb0: .res 2                   ; eingestelltes Tempo 8.16
rb1: .res 2
rb2: .res 2
ef0: .res 2                   ; wirkliches Tempo, mit Vorzeichen
ef1_: .res 2
ef2: .res 2
ps0: .res 2                   ; Lage 16.16
ps1: .res 2
ps2: .res 2
ps3: .res 2
tem: .res 2                   ; Tempo -64..64 (1/256)
pit: .res 2                   ; Halbtoene -12..12
flt: .res 2                   ; -32..32: dumpf / duenn
mute: .res 2                  ; Bit je Stimme
scron: .res 2                 ; Hand auf der Platte
scrv: .res 2                  ; Geschwindigkeit 1/32
sctm: .res 2
synon: .res 2
lpon: .res 2                  ; Schleife: Zahl der Schlaege, 0 aus
lps1: .res 2                  ; Anfang 16.8
lps2: .res 2
lps3: .res 2
lpl1: .res 2                  ; Laenge 16.8
lpl2: .res 2
lpl3: .res 2
cu2: .res 2                   ; Merkpunkt
cu3: .res 2
cuset: .res 2
pf0: .res 2                   ; Tonhoehenfaktor 8.8
pf1: .res 2
opf0: .res 2
opf1: .res 2
pitd: .res 2                  ; 1 = Tonhoehe veraendert
rsy: .res 2                   ; alle Register neu schreiben
jmpf: .res 2                  ; Sprung
fdf: .res 2                   ; Frequenz geschrieben
vol: .res 2                   ; 0-15
olda: .res 2
oldb: .res 2
cphl: .res 2                  ; Lage im Schlag (1/16 Bild), Schlagnummer
cphh: .res 2
cbtl: .res 2
cbth: .res 2
sh: .res 64                   ; Schatten der Register, wie das Lied sie will
omap: .res 64                 ; Register -> Ausgabe
; ---- gemeinsam
xfad: .res 1                  ; 0 (nur A) - 32 (nur B)
swap: .res 1
nfr: .res 2
.segment "RODATA"
rcls: .byte 1,1,0,0,2,0,3, 1,1,0,0,2,0,3, 1,1,0,0,2,0,3, 4,4,4,5   ; 1 Frequenz 2 Steuerung 3 SR 4 Filter 5 Lautstaerke
rvoi: .byte 1,1,1,1,1,1,1,2,2,2,2,2,2,2,4,4,4,4,4,4,4,0,0,0,0
.segment "CODE"
; Deck X zuruecksetzen (X bleibt)
dreset: lda #0
 sta play,x
 sta mot,x
 sta ps0,x
 sta ps1,x
 sta ps2,x
 sta ps3,x
 sta scron,x
 sta synon,x
 sta lpon,x
 sta cu2,x
 sta cu3,x
 sta cuset,x
 sta mute,x
 sta cphl,x
 sta cphh,x
 sta cbtl,x
 sta cbth,x
 lda #1
 sta jmpf,x
 rts
playini: ldx #1
: jsr dreset
 lda #0
 sta tem,x
 sta pit,x
 sta flt,x
 sta rb0,x
 sta rb1,x
 sta ast,x
 sta alo,x
 sta ahi,x
 sta btl,x
 sta bth,x
 sta rsy,x
 lda #1
 sta rb2,x
 sta pf1,x
 dex
 bpl :-
 lda #16
 sta xfad
 lda #0
 sta swap
 sta qn
 sta qrdy
mkmap:                        ; Zuordnung der Register, Bass vertauscht oder nicht
 ldx #63
: txa
 sta omap,x
 dex
 bpl :-
 lda swap
 bne :+
 rts
: ldy basv                    ; Bass von A -> Stimme des Basses von B auf SID 2
 lda rofs,y
 sta t0
 ldy basv+1
 lda rofs,y
 ora #32
 sta t1
 ldx t0
 ldy t1
 lda #7
 sta t2
: tya
 sta omap,x
 txa
 sta omap,y
 inx
 iny
 dec t2
 bne :-
 rts
doswap: lda swap
 eor #1
 sta swap
 jsr mkmap
 lda #1
 sta rsy
 sta rsy+1
 rts
; ---- Tempo neu: X = Deck
newtempo: ldx #0
 jsr nt1
 ldx #1
nt1: lda synon,x              ; im Gleichlauf: vom anderen Deck
 beq :+
 rts
: lda #0
 sta rb0,x
 lda tem,x
 sta rb1,x
 ldy #1
 asl
 bcc :+
 dey
: tya
 sta rb2,x
 txa                          ; folgt das andere?
 eor #1
 tax
 lda synon,x
 bne syncr
 rts
; Tempo von X nach dem anderen Deck: rb[x] = rb[m] * P[x] / P[m]
syncr: txa
 pha
 eor #1
 tay
 lda btl,x
 ora bth,x
 beq sy9
 lda btl,y
 ora bth,y
 beq sy9
 lda rb0,y
 sta mm
 lda rb1,y
 sta mm+1
 lda btl,x
 sta md
 lda bth,x
 sta md+1
 lda rb2,y
 pha
 tya
 pha
 jsr mul16
 pla
 tay
 pla                          ; ganzer Teil 0 oder 1
 beq :+
 clc
 lda mm+2
 adc md
 sta mm+2
 lda mm+3
 adc md+1
 sta mm+3
: lda btl,y
 sta md
 lda bth,y
 sta md+1
 jsr div32
 pla
 tax
 lda mm
 sta rb0,x
 lda mm+1
 sta rb1,x
 lda mm+2
 sta rb2,x
 rts
sy9: pla
 tax
 rts
; ---- SYNC fuer Deck X: Tempo und Lage. C=1 geht nicht
dosync: lda synon,x
 beq :+
 lda #0
 sta synon,x
 txa
 pha
 jsr nt1
 pla
 tax
 clc
 rts
: txa
 eor #1
 tay
 lda btl,x
 ora bth,x
 beq ds9
 lda btl,y
 ora bth,y
 beq ds9
 lda synon,y                  ; nicht gegenseitig
 beq :+
 lda #0
 sta synon,y
: lda #1
 sta synon,x
 jsr syncr
 jsr align
 clc
 rts
ds9: sec
 rts
; Lage von X an den Schlag des anderen: Soll = Lage(m) * P[x] / P[m]
align: stx t3
 txa
 eor #1
 tax
 jsr beat
 ldx t3
 jsr beat
 lda t3
 eor #1
 tay
 lda cphl,y
 sta mm
 lda cphh,y
 sta mm+1
 ldx t3
 lda btl,x
 sta md
 lda bth,x
 sta md+1
 tya
 pha
 jsr mul16
 pla
 tay
 lda btl,y
 sta md
 lda bth,y
 sta md+1
 jsr div32
 ldx t3
 sec                          ; Abstand auf +- einen halben Schlag
 lda mm
 sbc cphl,x
 sta t0
 lda mm+1
 sbc cphh,x
 sta t1
 bpl al1
 clc                          ; < -P/2 ? + P
 lda bth,x
 lsr
 sta t2
 lda btl,x
 ror
 adc t0
 lda t2
 adc t1
 bpl al2
 clc
 lda t0
 adc btl,x
 sta t0
 lda t1
 adc bth,x
 sta t1
 jmp al2
al1: lda bth,x
 lsr
 sta t2
 lda btl,x
 ror
 sec
 sbc t0
 lda t2
 sbc t1
 bpl al2
 sec
 lda t0
 sbc btl,x
 sta t0
 lda t1
 sbc bth,x
 sta t1
al2: ldy #0                   ; t1:t0 / 16 Bilder dazu -> 16.8 Verschiebung um 4 Bit
 lda t1
 bpl :+
 dey
: sty t2
 .repeat 4
 asl t0
 rol t1
 rol t2
 .endrepeat
 clc
 lda ps1,x
 adc t0
 sta ps1,x
 lda ps2,x
 adc t1
 sta ps2,x
 lda ps3,x
 adc t2
 bpl :+
 lda #0
 sta ps2,x
: sta ps3,x
 lda #1
 sta jmpf,x
 rts
; ---- Lage im Schlag: X = Deck -> cph (1/16 Bild), cbt (Nummer)
beat: lda btl,x
 sta md
 lda bth,x
 sta md+1
 ora md
 bne :+
 sta cphl,x
 sta cphh,x
 rts
: txa
 pha
 lda ps1,x
 sta mm
 lda ps2,x
 sta mm+1
 lda ps3,x
 sta mm+2
 lda #0
 sta mm+3
 ldy #4
: lsr mm+2
 ror mm+1
 ror mm
 dey
 bne :-                       ; 16.8 >> 4 = 1/16 Bild
 sec
 lda mm
 sbc bp0l,x
 sta mm
 lda mm+1
 sbc bp0h,x
 sta mm+1
 lda mm+2
 sbc #0
 sta mm+2
 bcs :+
 clc                          ; vor dem ersten Schlag
 lda mm
 adc md
 sta mm
 lda mm+1
 adc md+1
 sta mm+1
 lda #0
 sta mm+2
: jsr div32
 pla
 tax
 lda me
 sta cphl,x
 lda me+1
 sta cphh,x
 lda mm
 sta cbtl,x
 lda mm+1
 sta cbth,x
 rts
; ---- Schleife: X = Deck, A = Schlaege (0 aus)
doloop: cmp lpon,x
 bne :+
 lda #0
: pha
 lda btl,x
 ora bth,x
 bne :+
 pla
 lda #0
 sta lpon,x
 rts
: pla
 sta lpon,x
 cmp #0
 jeq dl9
 pha
 jsr beat
 lda cphl,x                   ; Anfang = Lage - Teil des Schlags
 sta t0
 lda cphh,x
 sta t1
 lda #0
 sta t2
 .repeat 4
 asl t0
 rol t1
 rol t2
 .endrepeat
 sec
 lda ps1,x
 sbc t0
 sta lps1,x
 lda ps2,x
 sbc t1
 sta lps2,x
 lda ps3,x
 sbc t2
 sta lps3,x
 bcs :+
 lda #0
 sta lps1,x
 sta lps2,x
 sta lps3,x
: lda btl,x
 sta t0
 lda bth,x
 sta t1
 lda #0
 sta t2
 .repeat 4
 asl t0
 rol t1
 rol t2
 .endrepeat
 pla                          ; 1 2 4 8
: lsr
 bcs :+
 asl t0
 rol t1
 rol t2
 jmp :-
: lda t0
 sta lpl1,x
 lda t1
 sta lpl2,x
 lda t2
 sta lpl3,x
dl9: rts
; ---- Merkpunkt
docue: lda play,x
 beq :+
gocue: lda #0
 sta ps0,x
 sta ps1,x
 lda cu2,x
 sta ps2,x
 lda cu3,x
 sta ps3,x
 lda #1
 sta jmpf,x
 rts
: lda ps2,x                   ; steht: setzen
 sta cu2,x
 lda ps3,x
 sta cu3,x
 lda #1
 sta cuset,x
 rts
; ============================================================ einmal je Bild: Liste fuer den IRQ bauen
decks: lda #0
 sta qn
 jsr volumes
 ldx #0
 jsr deck
 ldx #1
 jsr deck
 lda #1
 sta qrdy
 rts
volumes: lda #15              ; Ueberblender: in der Mitte beide voll
 sta t0
 sta t1
 lda xfad
 cmp #17
 bcc :+
 lda #32
 sbc xfad
 cmp #15
 bcs :++
 sta t0
 bcc :++
: cmp #15
 bcs :+
 sta t1
: lda t0
 cmp vol
 beq :+
 sta vol
 inc rsy
: lda t1
 cmp vol+1
 beq :+
 sta vol+1
 inc rsy+1
: rts
deck: stx dk
 lda dkbit,x
 sta dks
 lda ast,x
 cmp #2
 beq :+
 cmp #3
 beq :+
 jmp silent
: lda alo,x
 ora ahi,x
 bne :+
 jmp silent
: lda scron,x                 ; ---- wirkliches Tempo
 beq dk1
 lda sctm,x
 bne :+
 sta scrv,x
 beq :++
: dec sctm,x
: lda scrv,x                  ; /32 -> 8.16: * 2048
 sta ef2,x
 lda #0
 sta ef0,x
 sta ef1_,x
 ldy #5
: lda ef2,x
 cmp #$80
 ror ef2,x
 ror ef1_,x
 dey
 bne :-
 jmp dk4
dk1: lda play,x               ; Motor laeuft an oder aus
 beq :+
 lda mot,x
 cmp #32
 bcs :++
 adc #2
 sta mot,x
 bne :++
: lda mot,x
 beq :+
 dec mot,x
: lda mot,x
 cmp #32
 bcc :+
 lda rb0,x
 sta ef0,x
 lda rb1,x
 sta ef1_,x
 lda rb2,x
 sta ef2,x
 jmp dk5
: sta t3                      ; rb * mot / 32
 lda #0
 sta t0
 sta t1
 sta t2
 ldy #5
: lsr t3
 bcc :+
 clc
 lda t0
 adc rb0,x
 sta t0
 lda t1
 adc rb1,x
 sta t1
 lda t2
 adc rb2,x
 sta t2
: lsr t2
 ror t1
 ror t0
 dey
 bne :--
 lda t0
 sta ef0,x
 lda t1
 sta ef1_,x
 lda t2
 sta ef2,x
dk4: lda ef1_,x               ; ---- Tonhoehe folgt der Drehzahl
 sta mm
 lda ef2,x
 sta mm+1
 bpl :+
 sec
 lda #0
 sbc mm
 sta mm
 lda #0
 sbc mm+1
 sta mm+1
: jmp dk6
dk5: lda #0                   ; Nenndrehzahl: Tonhoehe bleibt
 sta mm
 lda #1
 sta mm+1
dk6: lda pit,x
 beq dk7
 clc
 adc #12
 tay
 lda ptl,y
 sta md
 lda pth,y
 sta md+1
 jsr mul16
 ldx dk
 lda mm+1
 sta mm
 lda mm+2
 sta mm+1
dk7: lda mm
 sta pf0,x
 lda mm+1
 sta pf1,x
 ldy #0
 cmp #1
 bne :+
 lda mm
 beq :++
: iny
: tya
 cmp pitd,x
 beq :+
 sta pitd,x
 inc rsy,x
: lda ps2,x                   ; ---- Lage
 sta olda,x
 lda ps3,x
 sta oldb,x
 ldy #0
 lda ef2,x
 bpl :+
 dey
: sty t0
 clc
 lda ps0,x
 adc ef0,x
 sta ps0,x
 lda ps1,x
 adc ef1_,x
 sta ps1,x
 lda ps2,x
 adc ef2,x
 sta ps2,x
 lda ps3,x
 adc t0
 sta ps3,x
 bpl :+
 lda #0                       ; vor dem Anfang
 sta ps0,x
 sta ps1,x
 sta ps2,x
 sta ps3,x
: lda lpon,x                  ; Schleife
 beq dk8
 lda scron,x
 bne dk8
 sec
 lda ps1,x
 sbc lps1,x
 sta t0
 lda ps2,x
 sbc lps2,x
 sta t1
 lda ps3,x
 sbc lps3,x
 bcc dk8
 sta t2
 sec
 lda t0
 sbc lpl1,x
 sta t0
 lda t1
 sbc lpl2,x
 sta t1
 lda t2
 sbc lpl3,x
 bcc dk8
 sta t2
 bne :+                       ; weit dahinter (von Hand): an den Anfang
 clc
 lda t0
 adc lps1,x
 sta ps1,x
 lda t1
 adc lps2,x
 sta ps2,x
 lda t2
 adc lps3,x
 sta ps3,x
 jmp :++
: lda lps1,x
 sta ps1,x
 lda lps2,x
 sta ps2,x
 lda lps3,x
 sta ps3,x
: inc jmpf,x
dk8: sec                      ; Ende des Protokolls
 lda ps2,x
 sbc alo,x
 lda ps3,x
 sbc ahi,x
 bcc dk9
 lda ast,x
 cmp #3
 bne :+
 lda #0                       ; Lied zu Ende: von vorn
 sta ps1,x
 sta ps2,x
 sta ps3,x
 inc jmpf,x
 jmp dk9
: lda alo,x                   ; Rechnung noch nicht so weit: warten
 sec
 sbc #1
 sta ps2,x
 lda ahi,x
 sbc #0
 sta ps3,x
 lda #0
 sta ps1,x
dk9: lda jmpf,x               ; ---- welche Bilder schreiben?
 bne dkj
 sec
 lda ps2,x
 sbc olda,x
 sta t0
 lda ps3,x
 sbc oldb,x
 bcc dks1                     ; rueckwaerts
 bne dks1
 lda t0
 beq dkf                      ; keins
 cmp #5
 bcs dks1
 sta nfr
dkl: ldx dk                   ; vorwaerts: jedes Bild der Reihe nach
 inc olda,x
 bne :+
 inc oldb,x
: lda olda,x
 ldy oldb,x
 jsr getrec
 jsr list
 dec nfr
 bne dkl
 jmp dkf
dkj: lda #0
 sta jmpf,x
 lda ps2,x
 ldy ps3,x
 jsr getrec
 lda prec+1                   ; Sprung auf einen Anschlag: Gate vorher zu
 sta nfr
 ldy #0
: lsr nfr
 bcc :+
 ldx rofs,y
 lda prec+6,x
 and #$fe
 pha
 inx
 inx
 inx
 inx
 pla
 sty nfr+1
 jsr emit
 ldy nfr+1
: iny
 cpy #3
 bne :--
 jsr state
 jmp dkf
dks1: lda ps2,x
 ldy ps3,x
 jsr getrec
 jsr state
dkf: ldx dk                   ; ---- Nacharbeit
 lda rsy,x
 beq :+
 lda #0
 sta rsy,x
 jsr resync
: ldx dk
 lda pitd,x
 beq dkz
 lda pf0,x
 cmp opf0,x
 bne :+
 lda pf1,x
 cmp opf1,x
 bne :+
 lda fdf,x
 beq dkz
: jsr freqs
dkz: ldx dk
 lda #0
 sta fdf,x
 lda pf0,x
 sta opf0,x
 lda pf1,x
 sta opf1,x
 jmp beat
silent: lda jmpf,x            ; leeres Deck: einmal alles aus
 bne :+
 rts
: lda #0
 sta jmpf,x
 lda #24
 sta nfr
: ldx nfr
 lda #0
 jsr emit
 dec nfr
 bpl :-
 rts
; Protokollsatz A/Y (Bild) des Decks dk -> prec
getrec: sta t0
 tya
 lsr
 ldx dk
 sta t1
 lda t0
 ror
 sta $df05
 lda #0
 ror
 sta $df04
 lda t1
 clc
 adc lbank,x
 sta $df06
 lda #<prec
 sta $df02
 lda #>prec
 sta $df03
 lda #128
 sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 lda #$91
 sta $df01
 lda prec+123                 ; Aussteuerung: lauteste Stimme * 6
 cmp prec+124
 bcs :+
 lda prec+124
: cmp prec+125
 bcs :+
 lda prec+125
: asl
 sta t0
 asl
 adc t0
 sta vulev,x
 rts
list: lda prec
 beq li9
 bmi state
 asl
 sta li8+1
 ldy #0
: sty nfr+1
 ldx prec+27,y
 lda prec+28,y
 jsr emit
 ldy nfr+1
 iny
 iny
li8: cpy #0
 bne :-
li9: rts
state: ldy #24                ; Endzustand des Bildes, Steuerregister zuletzt
: ldx sord,y
 lda prec+2,x
 sty nfr+1
 jsr emit
 ldy nfr+1
 dey
 bpl :-
 rts
resync: ldy #24
: ldx sord,y
 txa
 ora dks
 tax
 lda sh,x
 ldx sord,y
 sty nfr+1
 jsr emit
 ldy nfr+1
 dey
 bpl :-
 rts
sord: .byte 18,20,19,17,16,15,14,11,13,12,10,9,8,7,4,6,5,3,2,1,0,24,23,22,21
; ---- ein Register des Liedes ausgeben: X = Register, A = Wert
emit: sta ev
 stx er
 txa
 ora dks
 tay
 lda ev
 sta sh,y
 lda rcls,x
 jeq em9
 cmp #2
 beq em2
 bcc em1
 cmp #4
 beq em4
 bcs em5
 ldy dk                       ; 3 SR: stumm = 0
 lda mute,y
 and rvoi,x
 jeq em9
 lda #0
 sta ev
 beq em9
em1: ldy dk                   ; 1 Frequenz: spaeter gesammelt
 lda pitd,y
 beq em9
 sta fdf,y
 rts
em2: ldy dk                   ; 2 stumm: Gate zu
 lda mute,y
 and rvoi,x
 beq em9
 lda ev
 and #$fe
 sta ev
 jmp em9
em4: ldy dk                   ; 4 Filter: der Regler geht vor
 lda flt,y
 beq em9
 cpx #21
 beq em8
 cpx #22
 beq :+
 lda #$97
 sta ev
 bne em9
: tax
 bpl :+
 eor #255
 clc
 adc #1
 tax
 lda flow,x
 jmp :++
: lda fhig,x
: sta ev
 jmp em9
em8: rts
em5: ldy dk                   ; 5 Lautstaerke: obere Haelfte vom Lied oder vom Regler
 lda flt,y
 beq :++
 bmi :+
 lda #$40
 bne :+++
: lda #$10
 bne :++
: lda ev
 and #$f0
: sta mq
 lda ev
 and #15
 ldx vol,y
 cpx #15
 beq :+
 sta mr
 txa
 asl
 asl
 asl
 asl
 ora mr
 tax
 lda vtab,x
: ora mq
 sta ev
em9: lda er
 ora dks
 tay
 ldx qn
 cpx #250
 bcs :+
 lda omap,y
 sta qr,x
 lda ev
 sta qv,x
 inc qn
: rts
; Frequenzen mit pf malnehmen und ausgeben
freqs: lda #2
 sta nfr
fq1: ldy nfr
 lda rofs,y
 ora dks
 sta nfr+1
 tay
 lda sh,y
 sta mm
 lda sh+1,y
 sta mm+1
 ldx dk
 lda pf0,x
 sta md
 lda pf1,x
 sta md+1
 jsr mul16
 lda mm+3
 beq :+
 lda #255
 sta mm+1
 sta mm+2
: ldy nfr+1
 ldx qn
 cpx #250
 bcs :+
 lda omap,y
 sta qr,x
 lda mm+1
 sta qv,x
 inx
 iny
 lda omap,y
 sta qr,x
 lda mm+2
 sta qv,x
 inx
 stx qn
: dec nfr
 bpl fq1
 rts
