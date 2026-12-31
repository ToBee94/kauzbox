; ============================================================ Evolution: 32 Genome, Turnierauswahl, jede Rechnung laeuft in den Pausen des Bildes
; Genom: 0 Tempo, 1-8 Hub, 9-16 Phase, 17-24 Form der acht Muskeln
POPN = 32
GN = 25
SPR = $080000                 ; Arten (je 2 KB): spdata
FOS = $100000                 ; Fossilien: je Art 4096 Generationen zu 64 Byte
.segment "ZEROPAGE"
rnd0: .res 1
rnd1: .res 1
evs: .res 1                   ; 0 neues Kind, 1 laeuft
evc: .res 2
evi: .res 1
cutl: .res 1
cuth: .res 1
kp: .res 2
kq: .res 2
.segment "DATA"
spdata:                       ; ---- eine Art, am Stueck im REU
spbody: .res 64               ; Koerper mit Laengen
spgen: .res 2                 ; Generation
spcnt: .res 1                 ; Versuche in dieser Generation
spini: .res 1                 ; <32: Urpopulation wird noch gebaut
spbest: .res 2                ; beste Weite
spbi: .res 1                  ; ihr Platz
spown: .res 1                 ; Handy oder 255
sphn: .res 1                  ; Punkte der Kurve
sphs: .res 1                  ; Generationen je Punkt
sphc: .res 1
sprnd: .res 2
spcol: .res 1
 .res 2
hbl: .res 80                  ; Kurve: beste Weite
hbh: .res 80
hal: .res 80                  ; Kurve: Mittel
hah: .res 80
scl: .res POPN
sch: .res POPN
gen_pad: .res 1
pop: .res POPN*32
SPLEN = * - spdata
.assert SPLEN <= 2048, error, "Art zu gross"
child: .res 32
newbest: .res 1               ; Meldung an die Anzeige
newgen: .res 1
evals: .res 4                 ; Laeufe insgesamt
cursp: .res 1
.segment "CODE"
; wie k_rnd, eigener Zustand
rnd: lda rnd1
 lsr
 lda rnd0
 ror
 eor rnd1
 sta rnd1
 ror
 eor rnd0
 sta rnd0
 eor rnd1
 sta rnd1
 rts
popp: sta kp                  ; A Platz -> kp
 lda #0
 sta kp+1
 ldx #5
: asl kp
 rol kp+1
 dex
 bne :-
 clc
 lda kp
 adc #<pop
 sta kp
 lda kp+1
 adc #>pop
 sta kp+1
 rts
; Turnier: der beste von drei -> A
pickb: jsr rnd
 and #POPN-1
 sta t0
 jsr pk1
pk1: jsr rnd
 and #POPN-1
 tax
 ldy t0
 lda scl,y                    ; besser als t0?
 cmp scl,x
 lda sch,y
 sbc sch,x
 bcs :+
 stx t0
: lda t0
 rts
pickw: jsr rnd                ; der schlechteste von drei
 and #POPN-1
 sta t0
 jsr pw1
pw1: jsr rnd
 and #POPN-1
 tax
 ldy t0
 lda scl,x
 cmp scl,y
 lda sch,x
 sbc sch,y
 bcs :+
 stx t0
: lda t0
 rts
; neue Art: Koerper liegt in spbody
spinit: LDW bp,spbody
 jsr bodylen
 lda #0
 sta spgen
 sta spgen+1
 sta spcnt
 sta spini
 sta spbest
 sta spbest+1
 sta spbi
 sta sphn
 sta sphc
 sta evs
 lda #1
 sta sphs
 sta newbest
 rts
; ein Kind fertig machen: child
breed: lda spini
 cmp #POPN
 bcs br1
 ldy #0
 sty cutl
 sty cuth                       ; Urpopulation: Zufall
: sty t1
 jsr rnd
 ldy t1
 sta child,y
 iny
 cpy #GN
 bne :-
 rts
br1: ldx #POPN-1              ; der Schlechteste der Population: Massstab fuer den vorzeitigen Abbruch
 lda #255
 sta cutl
 sta cuth
: lda scl,x
 cmp cutl
 lda sch,x
 sbc cuth
 bcs :+
 lda scl,x
 sta cutl
 lda sch,x
 sta cuth
: dex
 bpl :--
 jsr pickb
 jsr popp
 lda kp
 sta kq
 lda kp+1
 sta kq+1
 jsr pickb
 jsr popp
 ldy #0
br2: sty t1
 jsr rnd
 sta t2
 ldy t1
 lsr
 bcs :+
 lda (kp),y
 jmp :++
: lda (kq),y
: sta child,y
 lda t2
 lsr
 cmp #20                      ; Mutation 40 von 256
 bcs br3
 jsr rnd
 and #3
 bne :+
 jsr rnd
 ldy t1
 sta child,y
 jmp br3
: jsr rnd
 and #63
 sec
 sbc #32
 clc
 ldy t1
 adc child,y
 sta child,y
br3: iny
 cpy #GN
 bne br2
 rts
; ein Haeppchen Evolution. Wesen 10 muss geladen sein (evin/evout)
EVSIM = 10
evin: lda #EVSIM
 jmp simload
evout: lda #EVSIM
 jmp simnew
evo: lda evs
 bne ev1
 jsr breed
 LDW bp,spbody
 LDW gp,child
 jsr setup
 LDW evc,STEPS
 inc evs
 rts
ev1: jsr step
 lda evc
 bne :+
 dec evc+1
: dec evc
 lda evc
 ora evc+1
 beq evend
 ldx #3                       ; nach 128 und 256 Bildern: Hoffnungslose abbrechen
 lda evc+1
 beq :+
 lda evc
 cmp #<(STEPS-128)
 bne ev1x
 beq :++
: ldx #2
 lda evc
 cmp #<(STEPS-256)
 bne ev1x
: stx di
 jsr score
 ldx di
 lda cuth
 sta t3
 lda cutl
: lsr t3
 ror
 dex
 bne :-
 sta t2
 lda t0
 cmp t2
 lda t1
 sbc t3
 bcc evend2
ev1x: rts
evend: jsr score
evend2: dec evs               ; Lauf zu Ende
 lda t0
 sta dxl
 lda t1
 sta dxh
 inc evals
 bne :+
 inc evals+1
 bne :+
 inc evals+2
: ldx spini
 cpx #POPN
 bcs ev2
 inc spini
 txa
 bpl ev3
ev2: jsr pickw                ; ersetzt den schlechtesten von drei, wenn es nicht schlechter ist
 tax
 lda dxl
 cmp scl,x
 lda dxh
 sbc sch,x
 bcc ev5
ev3: lda dxl
 sta scl,x
 lda dxh
 sta sch,x
 stx evi
 txa
 jsr popp
 ldy #GN-1
: lda child,y
 sta (kp),y
 dey
 bpl :-
 lda spbest                   ; Rekord?
 cmp dxl
 lda spbest+1
 sbc dxh
 bcc ev4
 lda spbi                     ; Rekordhalter ueberschrieben (nur bei Gleichstand)
 bpl ev5
ev4: lda dxl
 sta spbest
 lda dxh
 sta spbest+1
 lda evi
 sta spbi
 lda #1
 sta newbest
ev5: inc spcnt
 lda spcnt
 cmp #POPN
 beq :+
 rts
: lda #0
 sta spcnt
 lda #1
 sta newgen
 jsr fossil                   ; Meister der Generation ins Archiv, dann erst zaehlen
 jsr hist
 inc spgen
 bne :+
 inc spgen+1
: rts
; Kurve: 80 Punkte, bei vollem Blatt wird jeder zweite gestrichen
hist: inc sphc
 lda sphc
 cmp sphs
 bcs :+
 rts
: lda #0
 sta sphc
 sta t0                       ; Mittel der Population
 sta t1
 sta t2
 ldx #POPN-1
: clc
 lda t0
 adc scl,x
 sta t0
 lda t1
 adc sch,x
 sta t1
 bcc :+
 inc t2
: dex
 bpl :--
 ldx #5
: lsr t2
 ror t1
 ror t0
 dex
 bne :-
 ldx sphn
 cpx #80
 bne hi3
 ldx #0
hi2: txa
 asl
 tay
 lda hbl,y
 sta hbl,x
 lda hbh,y
 sta hbh,x
 lda hal,y
 sta hal,x
 lda hah,y
 sta hah,x
 inx
 cpx #40
 bne hi2
 stx sphn
 asl sphs
hi3: lda spbest
 sta hbl,x
 lda spbest+1
 sta hbh,x
 lda t0
 sta hal,x
 lda t1
 sta hah,x
 inc sphn
 rts
; ------------------------------------------------------------ Fossilien: Art cursp, Generation X/Y (low/high) -> k_r
fosadr: stx t0                ; *64
 tya
 and #15
 sta t1
 lda #0
 sta t2
 ldx #6
: asl t0
 rol t1
 rol t2
 dex
 bne :-
 lda cursp                    ; Art*4 Baenke
 asl
 asl
 clc
 adc t2
 adc #^FOS
 sta k_r+2
 lda t1
 sta k_r+1
 lda t0
 sta k_r
 rts
fosbuf = fbuf
.segment "DATA"
fbuf: .res 64                 ; 0-31 Genom, 32/33 Weite
.segment "CODE"
fossil: lda spbi
 jsr popp
 ldy #GN-1
: lda (kp),y
 sta fbuf,y
 dey
 bpl :-
 lda spbest
 sta fbuf+32
 lda spbest+1
 sta fbuf+33
 ldx spgen
 ldy spgen+1
 cpy #16
 bcc :+
 ldx #255
 ldy #15
: jsr fosadr
 LDW k_c,fbuf
 LDW k_n,64
 jmp k_stash
fosget: jsr fosadr            ; X/Y Generation -> fbuf
 LDW k_c,fbuf
 LDW k_n,64
 jmp k_fetch
; Art A sichern / holen
sppos: lda cursp
 asl
 asl
 asl
 sta k_r+1
 lda cursp
 lsr
 lsr
 lsr
 lsr
 lsr
 clc
 adc #^SPR
 sta k_r+2
 lda #0
 sta k_r
 LDW k_c,spdata
 LDW k_n,SPLEN
 rts
spsave: lda rnd0
 sta sprnd
 lda rnd1
 sta sprnd+1
 jsr sppos
 jmp k_stash
spload: jsr sppos
 jmp k_fetch
