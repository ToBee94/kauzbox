; Stimmapparat: je SID drei Dreiecke auf den Formanten F1-F3, alle zusammen neu gestartet mit jeder Stimmlippen-Periode.
; CIA2 A/B laufen im Takt der beiden Tonhoehen (NMI): Testbit setzt die Phase zurueck, dann Tor auf.
; CIA1 A/B schliessen die Tore von F2 und F3 nach ihrer Pegelzeit (IRQ): kurz offen = leise. So braucht kein Kanal eine eigene Lautstaerke.
.segment "ZEROPAGE":zeropage
m1: .res 2                   ; Zeiger fuer die Viertelquadrat-Multiplikation
m2: .res 2
m3: .res 2
m4: .res 2
vt1: .res 2                  ; je SID: Steuerwerte waehrend Test und danach
vt3: .res 2
vg1: .res 2
vg2: .res 2
vg3: .res 2
gfl: .res 2                  ; erstes Tor-Ende
gfh: .res 2
gdl: .res 2                  ; Abstand zum zweiten
gdh: .res 2
gtwo: .res 2                 ; 1 = es gibt ein zweites
gst: .res 2
von: .res 2                  ; Stimme klingt
noi: .res 2                  ; Rauschen laeuft
iq: .res 1
nq: .res 1
cf: .res 8                   ; aktuelles Sprachbild
pz: .res 2                   ; Tonhoehe in 1/256 Halbton
pr: .res 2                   ; Periode
g2: .res 2
g3: .res 2
chip: .res 1
ro: .res 1
.segment "LOWBSS"
oldirq: .res 2
.segment "CODE"
nmi: pha
 lda $dd0d
 sta nq
 lsr
 bcc nm2
 lda von
 beq nm2
 lda vt1
 sta $d404
 sta $d40b
 lda vt3
 sta $d412
 lda vg1
 sta $d404
 lda vg2
 sta $d40b
 lda vg3
 sta $d412
 lda gfl
 sta $dc04
 lda gfh
 sta $dc05
 lda #$19
 sta $dc0e
 lda #1
 sta gst
nm2: lda nq
 and #2
 beq nm9
 lda von+1
 beq nm9
 lda vt1+1
 sta $d424
 sta $d42b
 lda vt3+1
 sta $d432
 lda vg1+1
 sta $d424
 lda vg2+1
 sta $d42b
 lda vg3+1
 sta $d432
 lda gfl+1
 sta $dc06
 lda gfh+1
 sta $dc07
 lda #$19
 sta $dc0f
 lda #1
 sta gst+1
nm9: pla
 rti
sirq: pha
 lda $dc0d
 sta iq
 lsr
 bcc si4
 lda gst
 beq si3
 dec gst
 lda #$10
oa1: sta $d40b
 lda gtwo
 beq si4
 lda gdl
 sta $dc04
 lda gdh
 sta $dc05
 lda #$19
 sta $dc0e
 bne si4
si3: lda #$10
oa2: sta $d412
si4: lda iq
 and #2
 beq si7
 lda gst+1
 beq si6
 dec gst+1
 lda #$10
ob1: sta $d42b
 lda gtwo+1
 beq si7
 lda gdl+1
 sta $dc06
 lda gdh+1
 sta $dc07
 lda #$19
 sta $dc0f
 bne si7
si6: lda #$10
ob2: sta $d432
si7: lda $d019
 and #1
 beq si9
 sta $d019
 txa
 pha
 tya
 pha
 lda dog
 beq :+
 dec dog
 bne :+
 jsr engstop
: jmp k_irqdef
si9: pla
 rti
; Zeiger fuer mul8; muss vor Analyse und Gesang laufen
mulinit: lda #>sql
 sta m1+1
 lda #>srl
 sta m2+1
 lda #>sqh
 sta m3+1
 lda #>srh
 sta m4+1
 rts
; A * Y -> A hoch, X tief
mul8: sta m1
 sta m3
 eor #$ff
 sta m2
 sta m4
 lda (m1),y
 sec
 sbc (m2),y
 tax
 lda (m3),y
 sbc (m4),y
 rts
engstart: jsr mulinit
 sei
 lda #$7f
 sta $dd0d
 sta $dc0d
 lda $dd0d
 lda $dc0d
 lda $fffe                   ; nur einmal merken
 cmp #<sirq
 bne :+
 lda $ffff
 cmp #>sirq
 beq es1
: lda $fffe
 sta oldirq
 lda $ffff
 sta oldirq+1
es1: lda #<sirq
 sta $fffe
 lda #>sirq
 sta $ffff
 lda #<nmi
 sta $fffa
 lda #>nmi
 sta $fffb
 ldx #1
 lda #0
: sta von,x
 sta noi,x
 sta gst,x
 sta gtwo,x
 dex
 bpl :-
 tax
: sta $d400,x                ; Huellkurven 0/0/0/0, alles still
 sta $d420,x
 inx
 cpx #25
 bne :-
 lda #0                      ; Tastverhaeltnis egal, Perioden erst einmal lang
 sta $dd04
 sta $dd06
 lda #$20
 sta $dd05
 sta $dd07
 lda #$11
 sta $dd0e
 sta $dd0f
 lda #8
 sta $dc0e
 sta $dc0f
 lda #$83
 sta $dd0d
 sta $dc0d
 lda #4
 sta dog
 cli
 rts
; aus dem IRQ oder von Hand: Zeitgeber aus, still, alte Vektoren
engstop: php
 sei
 lda #$7f
 sta $dd0d
 sta $dc0d
 lda $dd0d
 lda $dc0d
 lda oldirq
 sta $fffe
 lda oldirq+1
 sta $ffff
 lda #0
 sta dog
 sta von
 sta von+1
 ldx #24
: sta $d400,x
 sta $d420,x
 dex
 bpl :-
 plp
 rts
; beide Stimmen schweigen
stumm: lda #0
 sta cf+7
 ldx #0
 jsr stimme
 lda #0
 sta cf+7
 ldx #1
; ---- X = SID, cf = Sprachbild, pz = Tonhoehe: alle Register und Zeiten fuer dieses Bild
stimme: stx chip
 ldy regof,x
 sty ro
 ldx cf+2
 lda fal,x
 sta $d400,y
 lda fah,x
 sta $d401,y
 ldx cf+3
 lda fbl,x
 sta $d407,y
 lda fbh,x
 sta $d408,y
 lda cf+7
 and #15
 beq st1                     ; stumm: auch kein Rauschen
 sta $d418,y
 lda cf+7
 and #$f0
 beq st1
 sta $d414,y                 ; Rauschen: Stimme 3 durch den Bandpass
 lda #0
 sta $d415,y
 lda cf+6
 sta $d416,y
 lda #$54
 sta $d417,y
 lda cf+7
 and #15
 ora #$20
 sta $d418,y
 lda #$ff
 sta $d40e,y
 sta $d40f,y
 ldx chip
 lda noi,x
 bne st2
 inc noi,x
 lda #$81
 sta vt3,x
 sta vg3,x
 sta $d412,y
 bne st2
st1: ldx chip
 lda #0
 sta $d417,y
 lda cf+7
 and #15
 sta $d418,y
 lda noi,x
 beq :+
 lda #0
 sta noi,x
 sta $d414,y
 lda #$10
 sta vg3,x
 sta vt3,x
 sta $d412,y
: ldx cf+4
 lda fcl,x
 sta $d40e,y
 lda fch,x
 sta $d40f,y
st2: ldx chip
 lda cf+7
 and #15
 beq st3
 lda cf+1
 bne st4
st3: lda #0                  ; stimmlos: Tore zu, die Kreise klingen aus
 sta von,x
 lda #$10
 sta $d404,y
 sta $d40b,y
 lda noi,x
 bne :+
 lda #$10
 sta $d412,y
: rts
st4: lda pz+1                ; Periode mit Zwischenwert
 sec
 sbc #20
 bcs :+
 lda #0
: cmp #80
 bcc :+
 lda #80
: tax
 sec
 lda petl,x
 sbc petl+1,x
 sta pr
 lda peth,x
 sbc peth+1,x
 ldy pz
 stx t5
 jsr mul8                    ; hoher Teil * Bruch
 sta g2+1
 stx g2
 lda pr
 ldy pz
 jsr mul8
 clc
 adc g2
 sta g2
 bcc :+
 inc g2+1
: ldx t5
 sec
 lda petl,x
 sbc g2
 sta pr
 lda peth,x
 sbc g2+1
 sta pr+1
 ldx chip
 bne :+
 sta $dd05
 lda pr
 sta $dd04
 jmp st5
: sta $dd07
 lda pr
 sta $dd06
st5: sec                     ; laengste Torzeit = Periode - 300
 lda pr
 sbc #<300
 sta pr
 lda pr+1
 sbc #>300
 sta pr+1
 ldy cf+5
 lda gtl,y
 sta g2
 lda gth,y
 sta g2+1
 lda pr
 cmp g2
 lda pr+1
 sbc g2+1
 bcs :+
 lda pr
 sta g2
 lda pr+1
 sta g2+1
: ldy cf+6
 lda gtl,y
 sta g3
 lda gth,y
 sta g3+1
 lda pr
 cmp g3
 lda pr+1
 sbc g3+1
 bcs :+
 lda pr
 sta g3
 lda pr+1
 sta g3+1
: lda #$18
 sta vt1,x
 lda #$11
 sta vg1,x
 ldy #$11                    ; sehr leise Formanten gar nicht oeffnen
 lda cf+5
 cmp #3
 bcs :+
 dey
: sty vg2,x
 lda noi,x
 bne st7
 lda #$18
 sta vt3,x
 ldy #$11
 lda cf+6
 cmp #3
 bcs :+
 dey
: sty vg3,x
 sec                         ; Reihenfolge der beiden Tor-Enden
 lda g3
 sbc g2
 tay
 lda g3+1
 sbc g2+1
 bcs st6
 sec                         ; F3 zuerst
 lda g2
 sbc g3
 tay
 lda g2+1
 sbc g3+1
 jsr setdel
 lda g3
 sta gfl,x
 lda g3+1
 sta gfh,x
 ldy #$12
 lda #$0b
 bne st8
st6: jsr setdel
 lda g2
 sta gfl,x
 lda g2+1
 sta gfh,x
 ldy #$0b
 lda #$12
st8: cpx #0
 bne :+
 sty oa1+1
 sta oa2+1
 beq st9
: clc
 adc #$20
 sta ob2+1
 tya
 clc
 adc #$20
 sta ob1+1
 bne st9
st7: lda #0                  ; Stimme 3 rauscht: nur ein Tor
 sta gtwo,x
 lda g2
 sta gfl,x
 lda g2+1
 sta gfh,x
 lda #$0b
 cpx #0
 bne :+
 sta oa1+1
 beq st9
: lda #$2b
 sta ob1+1
st9: lda #1
 sta von,x
 rts
setdel: sta gdh,x            ; Abstand mindestens 24 Takte
 cmp #0
 bne :+
 cpy #24
 bcs :+
 ldy #24
: tya
 sta gdl,x
 lda #1
 sta gtwo,x
 rts
regof: .byte 0,$20
