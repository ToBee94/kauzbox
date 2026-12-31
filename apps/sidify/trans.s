; Aus dem Spektrum L werden Bass, Melodie, Akkord. Festhalten mit Hysterese. Vorlage: dieselbe Rechnung in Python, siehe Test.
MDEL=7                       ; Verzoegerungen in Bildern, damit alles gleichzeitig klingt
BDEL=8
LDEL=10
mqn=MQ
mqo=MQ+16
mql=MQ+32
bqn=MQ+48
bqo=MQ+64
bql=MQ+80
.segment "LOWBSS"
trb: .res 0
ref: .res 1
bref: .res 1
cm: .res 1                   ; Melodie 0-59, $ff keine
mc: .res 1
mr: .res 1
mcool: .res 1
mlh: .res 4
cb: .res 1
bc: .res 1
br: .res 1
bcool: .res 1
blh: .res 4
chs: .res 24                 ; 12 x 16 Bit (lo 12, hi 12)
cc: .res 1                   ; Akkord 0-11 Dur, 12-23 Moll
cn: .res 1
cand: .res 1
cq: .res 3                   ; Akkordtoene als MIDI
conn: .res 1                 ; 1 = Akkord hat gerade gewechselt
cgate: .res 1
eh: .res 1
el: .res 1
hah: .res 3
lah: .res 3
sref: .res 1
kref: .res 1
dhold: .res 1
dnew: .res 1                 ; 1 Kick 2 Snare 3 Hihat
tre: .res 0
tf: .res 1                   ; laufende Nummer
bt: .res 1
best: .res 1
bsc: .res 2
vv: .res 12
.segment "CODE"
trreset: lda #0
 ldx #tre-trb-1
: sta trb,x
 dex
 bpl :-
 ldx #95
: sta MQ,x
 dex
 bpl :-
 ldx #63
: sta INCH,x
 dex
 bpl :-
 lda #90
 sta ref
 sta bref
 lda #$ff
 sta cm
 sta mc
 sta cb
 sta bc
 lda #112
 sta sref
 lda #100
 sta kref
 rts
; ---- X = Kandidat: C=1 wenn L[X] oertliches Maximum
.macro PEAK no
 lda L,x
 cmp L-1,x
 jcc no
 lda L+1,x
 cmp L,x
 jcs no
.endmacro
bwt: .repeat 25,k
 .byte 40-k+(k>>2)
 .endrepeat
mwt: .repeat 60,k
 .if k<24
 .byte 0
 .elseif k<48
 .byte (k-24)/2
 .else
 .byte 12
 .endif
 .endrepeat
transcribe: inc tf
 lda playing
 bne :+
 rts
: lda tf
 and #3
 bne :+
 dec ref
 dec bref
: lda bref
 cmp #64
 bcs :+
 lda #64
: ldx #23
tr1: cmp L,x
 bcs :+
 lda L,x
: dex
 bpl tr1
 sta bref
 lda ref
 cmp #64
 bcs :+
 lda #64
: ldx #35
tr2: cmp L+24,x
 bcs :+
 lda L+24,x
: dex
 bpl tr2
 sta ref
; ------------------------------------------------ Bass
 lda bref
 sec
 sbc #43
 cmp #81
 bcs :+
 lda #81
: sta bt
 lda #$ff
 sta best
 lda #0
 sta bsc
 ldx #24
ba1: lda L,x
 cmp bt
 bcc ba2
 PEAK ba2
 lda L,x
 clc
 adc bwt,x
 cpx cb
 bne :+
 clc
 adc #10
: cmp bsc
 bcc ba2
 sta bsc
 stx best
ba2: dex
 bpl ba1
 ldx best
 bmi ba4
 cpx #12
 bcc ba4
 lda L-12,x                  ; Oktave tiefer auch da?
 clc
 adc #14
 cmp L,x
 bcc ba4
 beq ba4
 lda L-12,x
 cmp L-13,x
 bcc ba4
 lda L-11,x
 cmp L-12,x
 bcs ba4
 txa
 sbc #11                     ; C=0
 sta best
ba4: lda bcool
 beq :+
 dec bcool
: ldy #0                     ; Y = Anschlag
 lda best
 cmp cb
 bne :+
 sty br
 jmp ba7
: tax
 bpl :+
 inc br
 lda br
 cmp #3
 bcc ba7
 lda #$ff
 sta cb
 bne ba7
: cmp bc
 bne ba7
 sta cb
 iny
ba7: lda best
 sta bc
 ldx cb
 bmi ba9
 cpy #0
 bne ba8
 lda bcool
 bne ba8b
 lda blh+3
 beq ba8b
 clc
 adc #6
 cmp L,x
 beq :+
 bcs ba8b
: iny
ba8: lda L,x
 sta blh
 sta blh+1
 sta blh+2
 sta blh+3
 lda #7
 sta bcool
 bne ba9
ba8b: lda blh+2
 sta blh+3
 lda blh+1
 sta blh+2
 lda blh
 sta blh+1
 lda L,x
 sta blh
ba9: lda tf                  ; in die Verzoegerung
 and #15
 sta t0
 tya
 ldy t0
 sta bqo,y
 lda #0
 ldx cb
 bmi :+
 lda L,x
 sta bql,y
 txa
 clc
 adc #33
: sta bqn,y
; ------------------------------------------------ Melodie
 lda ref
 sec
 sbc #46
 cmp #64
 bcs :+
 lda #64
: sta bt
 lda ref
 sec
 sbc #14
 sta t1
 lda #$ff
 sta best
 lda #0
 sta bsc
 ldx #59
me1: lda L,x
 cmp bt
 jcc me2
 PEAK me2
 lda L,x                     ; Oberton eines tieferen Tons?
 clc
 adc #12
 cmp L-12,x
 bcc me2
 cmp L-19,x
 bcc me2
 adc #3
 cmp L-24,x
 bcc me2
 lda INCH,x
 beq :+
 lda L,x
 cmp t1
 bcs :+
 cpx cm
 bne me2
: lda L,x
 clc
 adc mwt,x
 cpx cm
 bne :+
 clc
 adc #10
: cmp bsc
 bcc me2
 sta bsc
 stx best
me2: dex
 cpx #26
 bcs me1
 ldx best
 bmi me4
 cpx #38
 bcc me4
 lda INCH-12,x
 bne me4
 lda L-12,x
 clc
 adc #20
 cmp L,x
 bcc me4
 lda L-12,x
 cmp L-13,x
 bcc me4
 lda L-11,x
 cmp L-12,x
 bcs me4
 cpx #53
 bcs :+
 lda L+7,x
 clc
 adc #24
 cmp L,x
 bcc me4
 lda L-5,x
 cmp L+7,x
 bcs me4
: txa
 sec
 sbc #12
 sta best
me4: lda mcool
 beq :+
 dec mcool
: ldy #0
 lda best
 cmp cm
 bne :+
 sty mr
 jmp me7
: tax
 bpl :+
 inc mr
 lda mr
 cmp #3
 bcc me7
 lda #$ff
 sta cm
 bne me7
: cmp mc
 bne me7
 sta cm
 iny
me7: lda best
 sta mc
 ldx cm
 bmi me9
 cpy #0
 bne me8
 lda mcool
 bne me8b
 lda mlh+3
 clc
 adc #8
 cmp L,x
 beq :+
 bcs me8b
: iny
me8: lda L,x
 sta mlh
 sta mlh+1
 sta mlh+2
 sta mlh+3
 lda #7
 sta mcool
 bne me9
me8b: lda mlh+2
 sta mlh+3
 lda mlh+1
 sta mlh+2
 lda mlh
 sta mlh+1
 lda L,x
 sta mlh
me9: lda tf
 and #15
 sta t0
 tya
 ldy t0
 sta mqo,y
 lda #0
 ldx cm
 bmi :+
 lda L,x
 sta mql,y
 txa
 clc
 adc #33
: sta mqn,y
; ------------------------------------------------ Akkord: 12 Tonklassen, geglaettet, 24 Schablonen
 ldx #11
 lda #0
: sta vv,x
 dex
 bpl :-
 lda ref
 sec
 sbc #60
 sta t1
 ldx #15
 ldy #0                      ; (15+9) mod 12
ch1: txa
 sec
 sbc cm
 bcs :+
 eor #$ff
 adc #1
: cmp #2
 bcs :+
 lda cm
 bpl ch3
: lda L,x
 sec
 sbc t1
 bcc ch3
 beq ch3
 cmp #64
 bcc :+
 lda #63
: stx t2
 tax
 lda ext,x
 clc
 adc vv,y
 sta vv,y
 ldx t2
ch3: iny
 cpy #12
 bne :+
 ldy #0
: inx
 cpx #44
 bne ch1
 ldx cb
 bmi :+
 lda pc12+33,x
 tax
 lda vv,x
 clc
 adc #32
 sta vv,x
: ldx #11
ch4: lda chs+12,x            ; chs += v*32 - chs/8
 sta t0
 lda chs,x
 .repeat 3
 lsr t0
 ror
 .endrepeat
 sta t1
 sec
 lda chs,x
 sbc t1
 sta chs,x
 lda chs+12,x
 sbc t0
 sta chs+12,x
 lda #0
 sta t0
 lda vv,x
 .repeat 5
 asl
 rol t0
 .endrepeat
 clc
 adc chs,x
 sta chs,x
 lda t0
 adc chs+12,x
 sta chs+12,x
 dex
 bpl ch4
 lda #0
 sta bsc
 sta bsc+1
 sta best
 ldx #0                      ; X = Schablone
ch5: stx t4
 lda #7
 cpx #12
 bcc :+
 txa
 sbc #12
 tax
 clc
: ldy #4                     ; gr. Terz
 lda t4
 cmp #12
 bcc :+
 dey
: sty t3
 lda chs+12,x                ; Grundton zaehlt 1 1/4
 sta s0+1
 lda chs,x
 sta s0
 jsr q2
 lda s0
 sta s1
 lda s0+1
 sta s1+1
 jsr q2
 jsr adds
 txa
 clc
 adc t3
 jsr third
 txa
 clc
 adc #7
 jsr third
 ldx t4
 cpx cc
 bne :+
 lda s1                      ; der laufende Akkord hat 1/16 Vorsprung
 sta s0
 lda s1+1
 sta s0+1
 jsr q2
 jsr q2
 jsr adds
: lda bsc
 cmp s1
 lda bsc+1
 sbc s1+1
 bcs :+
 lda s1
 sta bsc
 lda s1+1
 sta bsc+1
 stx best
: inx
 cpx #24
 bne ch5
 lda #0
 sta conn
 ldx best
 cpx cc
 bne :+
 lda #0
 sta cn
 beq ch8
: cpx cand
 beq :+
 stx cand
 lda #0
 sta cn
: inc cn
 lda cn
 cmp #4
 bcc ch8
 stx cc
 lda #0
 sta cn
 lda #1
 sta conn
ch8: jsr chnotes
 lda bsc+1                   ; genug Akkord da?
 cmp #12
 lda #0
 rol
 sta cgate
; Spektrum in die Verzoegerung
 jsr lqadr
 ldy #59
: lda L,y
 sta (ptr),y
 dey
 bpl :-
 rts
q2: lsr s0+1
 ror s0
 lsr s0+1
 ror s0
 rts
adds: clc
 lda s1
 adc s0
 sta s1
 lda s1+1
 adc s0+1
 sta s1+1
 rts
third: cmp #12
 bcc :+
 sbc #12
: tay
 lda chs,y
 sta s0
 lda chs+12,y
 sta s0+1
 jsr q2
 jmp adds
lqadr: lda tf                ; ptr = LQ + (tf&15)*64
lqad2: and #15
 lsr
 sta ptr+1
 lda #0
 ror
 lsr ptr+1
 ror
 sta ptr
 lda ptr+1
 clc
 adc #>LQ
 sta ptr+1
 rts
; Akkordtoene in die Lage G3-F#4, INCH fuer die Melodiesuche
chnotes: ldx #2
: ldy cq,x
 lda #0
 sta INCH-33,y
 dex
 bpl :-
 ldy #4
 ldx cc
 cpx #12
 bcc :+
 dey
: sty t0
 lda pc12,x
 jsr cn1
 sta cq
 lda pc12,x
 clc
 adc t0
 jsr cn1
 sta cq+1
 lda pc12,x
 clc
 adc #7
 jsr cn1
 sta cq+2
 rts
cn1: cmp #12                 ; Klasse -> 55..66
 bcc :+
 sbc #12
: cmp #7
 bcs :+
 adc #12
: clc
 adc #48
 tay
 lda #1
 sta INCH-33,y
 tya
 rts
; ------------------------------------------------ Schlagzeug im Zeitbereich, 1 Bild voraus
drums: lda #0
 sta dnew
 lda playing
 beq dru0
 lda pos+2
 bpl :+
dru0: rts
: LDW k_c,INB                ; 162 Samples Original ab pos+160
 clc
 lda pos
 adc #<(OFFO+160)
 sta k_r
 lda pos+1
 adc #>(OFFO+160)
 sta k_r+1
 lda pos+2
 adc base
 sta k_r+2
 LDW k_n,162
 lda #$91
 jsr dma
 lda #0
 sta s0
 sta s0+1
 ldx #0                      ; Summe |x0 - 2 x1 + x2|/2
 stx t2                      ; laeuft als |(x0+x2)/2 - x1|
dr1: lda INB,x
 clc
 adc INB+2,x
 ror
 sec
 sbc INB+1,x
 bcs :+
 eor #$ff
 adc #1
: clc
 adc s0
 sta s0
 bcc :+
 inc s0+1
: inx
 cpx #160
 bne dr1
 lsr s0+1                    ; /8 -> Logarithmus
 ror s0
 lsr s0+1
 ror s0
 lsr s0+1
 ror s0
 jsr log16
 sta eh
 clc                         ; 1-kHz-Strom: Spanne ueber 20 ms
 lda pos
 adc #160
 sta s1
 lda pos+1
 adc #0
 sta s1+1
 lda pos+2
 adc #0
 ldy #3
: lsr
 ror s1+1
 ror s1
 dey
 bne :-
 sta s1+2
 lda s1
 sta k_r
 clc
 lda s1+1
 adc #>$200
 sta k_r+1
 lda base
 adc #14
 sta k_r+2
 LDW k_c,INB
 LDW k_n,20
 lda #$91
 jsr dma
 lda #255
 sta t0
 lda #0
 sta t1
 ldx #19
dr2: lda INB,x
 cmp t0
 bcs :+
 sta t0
: cmp t1
 bcc :+
 sta t1
: dex
 bpl dr2
 sec
 lda t1
 sbc t0
 sta s0
 lda #0
 sta s0+1
 jsr log16
 sta el
 lda tf
 and #7
 bne :+
 dec sref
 dec kref
: lda sref
 cmp #112
 bcs :+
 lda #112
: cmp eh
 bcs :+
 lda eh
: sta sref
 lda kref
 cmp #100
 bcs :+
 lda #100
: cmp el
 bcs :+
 lda el
: sta kref
; Sprung gegen das Maximum der letzten drei Bilder
 lda hah
 cmp hah+1
 bcs :+
 lda hah+1
: cmp hah+2
 bcs :+
 lda hah+2
: clc
 adc #14
 sta t0                      ; eh >= t0: Hoehenanschlag
 lda lah
 cmp lah+1
 bcs :+
 lda lah+1
: cmp lah+2
 bcs :+
 lda lah+2
: clc
 adc #9
 sta t1
 ldx #0
 lda dhold
 beq :+
 dec dhold
 jmp dr8
: lda eh
 cmp t0
 bcc dr3
 clc
 adc #10
 bcs :+
 cmp sref
 bcc dr3
 beq dr3
: ldx #2
 bne dr7
dr3: lda el
 cmp t1
 bcc dr4
 clc
 adc #8
 cmp kref
 bcc dr4
 beq dr4
 ldx #1
 bne dr7
dr4: lda eh
 cmp t0
 bcc dr7
 clc
 adc #45
 cmp sref
 bcc dr7
 beq dr7
 ldx #3
dr7: cpx #0
 beq dr8
 lda #3
 sta dhold
dr8: stx dnew
 lda hah+1
 sta hah+2
 lda hah
 sta hah+1
 lda eh
 sta hah
 lda lah+1
 sta lah+2
 lda lah
 sta lah+1
 lda el
 sta lah
 rts
; 16*log2(s0) -> A
log16: ldy #0
 lda s0+1
 beq :++
: iny
 lsr s0+1
 ror s0
 lda s0+1
 bne :-
: ldx s0
 tya
 asl
 asl
 asl
 asl
 clc
 adc lgt,x
 rts
