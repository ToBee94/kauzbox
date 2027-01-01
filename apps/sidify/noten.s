; Partitur vom Handy (server/public/apps/sidify-noten.js): 40 Byte je 20 ms in Bank Song+8, davor 40 Byte Kopf ("KN", 1, Bilder lo hi, Tempo, Tonart).
; score fuellt dieselben Stellen wie transcribe, die Spieler und das Bild merken keinen Unterschied
.segment "LOWBSS"
sco: .res 1                  ; 1 = Partitur statt eigener Analyse
nda: .res 2                  ; je Platz ($20, $30): 1 Partitur da
oda: .res 2                  ; Bit 0 Original da, Bit 1 Gesang da, in 16 Bit: Bit 2 Gesang, Bit 3 Original
sfr: .res 2                  ; zuletzt gespieltes Bild
sgo: .res 2
nrow: .res 40
cstr: .res 1                 ; Akkord neu anschlagen
sids: .res 1                 ; 1 oder 2
one: .res 1                  ; 1 = alles muss auf SID 1 passen
.segment "CODE"
slot: lda base               ; X = Platz des laufenden Lieds, C=1: Demo
 ldx #0
 cmp #$20
 beq :+
 inx
 cmp #$30
 beq :+
 sec
 rts
: clc
 rts
; Zeile (Bild sfr, 0 = erstes) nach nrow
getrow: clc                  ; (sfr+1)*40
 lda sfr
 adc #1
 sta s2
 lda sfr+1
 adc #0
 sta s2+1
 lda #0
 sta s2+2
 ldx #3
: asl s2
 rol s2+1
 rol s2+2
 dex
 bne :-
 lda s2
 sta s1
 lda s2+1
 sta s1+1
 lda s2+2
 sta s1+2
 asl s2
 rol s2+1
 rol s2+2
 asl s2
 rol s2+1
 rol s2+2
 clc
 lda s1
 adc s2
 sta k_r
 lda s1+1
 adc s2+1
 sta k_r+1
 lda s1+2
 adc s2+2
 adc base
 adc #8
 sta k_r+2
rowin: LDW k_c,nrow
 LDW k_n,40
 lda #$91
 jmp dma
; Frequenztabelle auf die Stimmung des Lieds ziehen (Kopf Byte 8: f*n/4096), damit SID und Original zusammen passen
stimm: lda #0
 sta t0
 lda sco
 beq :+
 lda base
 clc
 adc #8
 sta k_r+2
 LDW k_r,0
 jsr rowin
 lda nrow+8
 sta t0
: ldy #95
st2: lda sifl,y
 sta TUNL,y
 sta s0
 lda sifh,y
 sta TUNH,y
 sta s0+1
 lda t0
 beq st7
 bpl :+
 eor #$ff
 clc
 adc #1
: sta t1
 lda #0                      ; s1 = f*|n|
 sta s1
 sta s1+1
 sta s1+2
 ldx #8
st3: asl s1
 rol s1+1
 rol s1+2
 asl t1
 bcc :+
 clc
 lda s1
 adc s0
 sta s1
 lda s1+1
 adc s0+1
 sta s1+1
 bcc :+
 inc s1+2
: dex
 bne st3
 ldx #4                      ; /4096
: lsr s1+2
 ror s1+1
 dex
 bne :-
 lda t0
 bmi :+
 clc
 lda s0
 adc s1+1
 sta TUNL,y
 lda s0+1
 adc s1+2
 sta TUNH,y
 jmp st7
: sec
 lda s0
 sbc s1+1
 sta TUNL,y
 lda s0+1
 sbc s1+2
 sta TUNH,y
st7: dey
 bpl st2
 rts
score: inc tf
 lda #0
 sta dnew
 sta conn
 sta cstr
 lda playing
 bne :+
 rts
: lda tf                     ; diese Stelle liest voices gleich
 sec
 sbc #MDEL
 and #15
 tay
 lda #0
 sta mqo,y
 sta mqn,y
 lda tf
 sec
 sbc #BDEL
 and #15
 tay
 lda #0
 sta bqo,y
 sta bqn,y
 sta cgate
 lda pos+2
 bpl :+
 lda #$ff
 sta sfr
 sta sfr+1
 rts
: sta s1+2                   ; Bild = pos/160
 lda pos+1
 sta s1+1
 lda pos
 ldx #5
: lsr s1+2
 ror s1+1
 ror
 dex
 bne :-
 sta s1
 ldx #16
 lda #0
: asl s1
 rol s1+1
 rol
 cmp #5
 bcc :+
 sbc #5
 inc s1
: dex
 bne :--
 lda s1
 sta sgo
 lda s1+1
 sta sgo+1
 sec                         ; Abstand 0-3: Bild fuer Bild, sonst springen
 lda sgo
 sbc sfr
 tay
 lda sgo+1
 sbc sfr+1
 bne :+
 cpy #4
 bcc sk1
: lda sgo
 sec
 sbc #1
 sta sfr
 lda sgo+1
 sbc #0
 sta sfr+1
sk1: lda sfr
 cmp sgo
 bne :+
 lda sfr+1
 cmp sgo+1
 beq sk3
: inc sfr
 bne :+
 inc sfr+1
: jsr getrow
 ldx nrow+9
 beq :+
 stx dnew
: lda nrow+8
 bpl :+
 sta cstr
: jsr sgon
 jmp sk1
sk3: lda mode                ; der Gesang kommt vom Original: Stimme 2 stuetzt solange den Akkord
 cmp #2
 bne :+
 lda nrow+10
 and #4
 beq :+
 lda nrow+5
 sta nrow+2
 lda #9
 sta nrow+3
 lda cstr
 sta sgf+1
: lda nrow+2                 ; Melodie
 ldx #1
 ldy #0
 jsr sgneu
 lda tf
 sec
 sbc #MDEL
 and #15
 tay
 lda nrow+2
 sta mqn,y
 lda sgf+1
 sta mqo,y
 lda nrow+3
 and #15
 sta mql,y
 lda nrow
 ldx #0
 jsr sgneu
 lda tf
 sec
 sbc #BDEL
 and #15
 tay
 lda nrow
 sta bqn,y
 lda sgf
 sta bqo,y
 lda nrow+1
 and #15
 sta bql,y
 lda #0
 sta sgf
 sta sgf+1
 lda nrow+4                  ; Akkord
 cmp cc
 beq :+
 sta cc
 inc conn
: ldx #2
: lda nrow+5,x
 sta cq,x
 dex
 bpl :-
 lda nrow+8
 and #1
 sta cgate
 lda #66                     ; Bild: Stufen 0-8 als Pegel fuer column
 sta ref
 lda tf
 sec
 sbc #LDEL
 jsr lqad2
 ldx #0
 ldy #0
: lda nrow+11,x
 pha
 asl
 asl
 asl
 and #$78
 sta (ptr),y
 iny
 pla
 lsr
 and #$78
 sta (ptr),y
 iny
 inx
 cpx #25
 bne :-
 rts
.segment "LOWBSS"
sgf: .res 2                  ; Anschlag Bass, Melodie
.segment "CODE"
sgon: lda nrow+1
 bpl :+
 sta sgf
: lda nrow+3
 bpl :+
 sta sgf+1
: rts
; Note A der Stimme X klingt noch nicht (nach Sprung, Klangwechsel): anschlagen
sgneu: cmp #0
 beq sn9
 cmp vn,x
 beq sn9
 cmp vp,x
 bne :+
 ldy vt,x
 bne sn9
: inc sgf,x
sn9: rts
; ------------------------------------------------ Liegt der zweite SID auf $D420? Stimme 3 als Saegezahn, $D41B/$D43B lesen
sidtest: jsr k_sidoff
 lda #2
 sta sids
 lda #$ff
 sta $d40e
 sta $d40f
 lda #$20
 sta $d412
 ldx #$1b
 jsr sidrun
 bcc st9                     ; laesst sich nicht lesen: zwei annehmen
 lda #0
 sta $d42e
 sta $d42f
 lda #$08
 sta $d432
 ldx #$1b
 jsr sidrun
 bcc st1                     ; $D420 hat SID 1 angehalten: nur ein Satz Register
 lda #$ff
 sta $d42e
 sta $d42f
 lda #$20
 sta $d432
 ldx #$3b
 jsr sidrun
 bcs st9
st1: lda #1
 sta sids
st9: jmp k_sidoff
sidrun: lda #0               ; C=1: $D400+X aendert sich
 sta t0
 lda $d400,x
 sta t1
 ldy #200
: lda $d400,x
 cmp t1
 beq :+
 sta t1
 inc t0
: dey
 bne :--
 lda t0
 cmp #8
 rts
; ------------------------------------------------ Was gibt es? Betriebsart A erlaubt: C=0
modeok: cmp #0
 beq mo1
 sta t0
 lda sco
 beq mo2                     ; ohne Partitur liegt das Original immer da
 jsr slot
 lda oda,x
 ldy hua
 beq :+
 ldx t0                      ; ueber den Sampler geht es immer
 and hmbit-1,x
 bne mo1
 jsr slot
 lda oda,x
: ldx t0
 and mobit-1,x
 beq mo0
 cpx #2
 bne mo1
 lda sids
 cmp #2
 bne mo0
mo1: clc
 rts
mo2: lda t0
 cmp #2
 bcc mo1
mo0: sec
 rts
mobit: .byte 1,2
