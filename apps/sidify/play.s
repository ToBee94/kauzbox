; Sechs Stimmen: 0 Bass, 1 Melodie, 2 Akkord oben (SID 1); 3 Akkord unten, 4 Akkord Mitte, 5 Schlagzeug (SID 2)
NMIV=$fffa
.segment "LOWBSS"
vn: .res 6                   ; klingende Note (MIDI, 0 = aus)
vp: .res 6                   ; naechste Note
vt: .res 6                   ; Bilder bis zum Anschlag (harter Neustart)
va: .res 6                   ; Alter der Note
vl: .res 6                   ; Pegel 0-15 fuer Anzeige und Sustain
vpk: .res 6
sreg: .res 50                ; Schattenregister
sidon: .res 1
dst: .res 1                  ; Schlagzeug: Zeiger in dtab, 0 = still
wrp: .res 2                  ; Schreibstelle im Ring (0-1023)
nerr: .res 1
prev: .res 1
vfr: .res 1
rasst: .res 1
xs16: .res 1
.segment "CODE"
; ------------------------------------------------ IRQ: Zeile 251 Bild und SID, 58 Verschiebung, 219 Anzeige ruhig
irq: lda rasst
 beq ir0
 cmp #1
 beq ir1
 lda #$18-$08                ; 38 Spalten, mehrfarbig, ohne Verschiebung
 sta $d016
 lda #0
 sta rasst
 lda #251
 sta $d012
 jmp k_irqx
ir1: lda xs16
 sta $d016
 inc rasst
 lda #219
 sta $d012
 jmp k_irqx
ir0: lda #1
 sta rasst
 lda #58
 sta $d012
 lda sidon
 beq ir9
 ldx #24
: ldy sorder,x
 lda sreg,y
 sta $d400,y
 dex
 bpl :-
 lda one
 bne ir9
 ldx #24
: ldy sorder,x
 lda sreg+25,y
 sta $d420,y
 dex
 bpl :-
ir9: jmp k_irqdef
sorder: .byte 18,11,4,24,23,22,21,20,19,17,16,15,14,13,12,10,9,8,7,6,5,3,2,1,0      ; Steuerregister zuletzt
playinit: ldx #5
 lda #0
: sta vn,x
 sta vp,x
 sta vt,x
 dex
 bpl :-
 sta mode
 sta rasst
 sei
 lda #<irq
 sta k_irqv
 lda #>irq
 sta k_irqv+1
 lda #$7f
 sta $dd0d
 lda $dd0d
 lda #<nmi
 sta NMIV
 lda #>nmi
 sta NMIV+1
 lda #251
 sta $d012
 cli
 jsr setinst
 jmp setmode
hush: ldx #5                 ; alle Noten aus
 lda #0
: sta vn,x
 sta vt,x
 sta vl,x
 dex
 bpl :-
 sta dst
 ldx #2
: ldy r7,x
 lda sreg+4,y
 and #$fe
 sta sreg+4,y
 lda sreg+29,y
 and #$fe
 sta sreg+29,y
 dex
 bpl :-
 rts
r7: .byte 0,7,14
vreg: .byte 0,7,14,25,32,39
; ------------------------------------------------ Klang: je Satz Bass, Melodie, Akkord: Steuerung, AD, SR, PW, PW-Tempo, Oktave
insts:
 .byte $41,$09,$a8,$07,8,0,  $41,$08,$b9,$04,20,0, $41,$29,$58,$03,6,0       ; KLASSIK
 .byte $11,$00,$f6,$08,0,0,  $11,$00,$f7,$08,0,0,  $11,$20,$87,$08,0,0       ; ORGEL
 .byte $41,$07,$86,$08,0,0,  $41,$07,$97,$08,0,0,  $41,$08,$46,$02,0,12      ; CHIP (Akkord als Arpeggio)
 .byte $21,$0a,$99,$08,0,0,  $21,$48,$a9,$08,0,0,  $21,$8a,$5a,$08,0,0       ; NEBEL
ifilt:                       ; je Satz und SID: Frequenz hi, Resonanz/Wege, Art+Lautstaerke
 .byte $50,$f1,$1f, $60,$43,$1f
 .byte 0,0,$0f,     0,0,$0f
 .byte 0,0,$0f,     0,0,$0f
 .byte $30,$97,$1f, $28,$73,$1f
irole: .byte 0,6,12,12,12
setinst: lda inst            ; X = inst*18
 asl
 sta t0
 asl
 asl
 asl
 clc
 adc t0
 sta instx
 lda t0
 clc
 adc inst
 asl
 tax
 lda mode
 cmp #1
 beq sinx
 lda ifilt,x
 sta sreg+22
 lda ifilt+1,x
 sta sreg+23
 lda ifilt+2,x
 sta sreg+24
 lda nmon                    ; Gesang ueber SID 2: die Begleitung leiser
 beq :+
 lda sreg+24
 and #$f0
 ora #9
 sta sreg+24
: lda ifilt+3,x
 sta sreg+47
 lda ifilt+4,x
 sta sreg+48
 lda ifilt+5,x
 sta sreg+49
 lda mode                    ; Gesang aus dem Sampler: beide SIDs etwas zurueck
 cmp #2
 bne sinx
 lda nmon
 bne sinx
 lda sreg+24
 and #$f0
 ora #10
 sta sreg+24
 lda sreg+49
 and #$f0
 ora #10
 sta sreg+49
sinx: inc hdrdirty
 lda #0
 sta dst
revoice: ldx #4              ; laufende Noten neu anschlagen
: lda vn,x
 beq :+
 sta vp,x
 jsr hardr
: dex
 bpl :--
 inc hdrdirty
 rts
.segment "LOWBSS"
instx: .res 1
hdrdirty: .res 1
.segment "CODE"
; harter Neustart der Stimme X: Tor zu, Huellkurve schnell auf 0, in 2 Bildern anschlagen
hardr: ldy vreg,x
 lda sreg+4,y
 and #$fe
 sta sreg+4,y
 lda #0
 sta sreg+5,y
 sta sreg+6,y
 lda #2
 sta vt,x
 rts
note: sta vp,x               ; A Note an Stimme X
 lda #0
 sta vl,x
 jmp hardr
noff: lda #0
 cmp vn,x
 beq :+
 sta vn,x
 sta vl,x
 ldy vreg,x
 lda sreg+4,y
 and #$fe
 sta sreg+4,y
: lda #0
 sta vt,x
 rts
voices: lda playing
 bne :+
 rts
: lda tf                     ; Melodie aus der Verzoegerung
 sec
 sbc #MDEL
 and #15
 tay
 sty t0
 ldx #1
 lda mqn,y
 bne :+
 jsr noff
 jmp vo1
: lda mqo,y
 beq :+
 lda mqn,y
 jsr note
: ldy t0
 lda mql,y
 jsr level
vo1: lda tf
 sec
 sbc #BDEL
 and #15
 tay
 sty t0
 ldx #0
 lda bqn,y
 bne :+
 jsr noff
 jmp vo2
: lda bqo,y
 beq :+
 lda bqn,y
 jsr note
: ldy t0
 lda bql,y
 jsr level
vo2: lda cgate               ; Akkord
 jne vakk
 ldx #2
 jsr noff
 ldx #3
 jsr noff
 ldx #4
 jsr noff
 jmp vo3
vakk: jsr csort              ; Stimme 2 = oben, 3 = unten, 4 = Mitte
 lda one
 beq vakk2
 lda cs+1                    ; ein SID: Stimme 2 spielt den Akkord als schnelles Arpeggio und dazwischen das Schlagzeug
 sta vn+3
 sta vn+4
 lda dst
 bne vakk1
 lda dnew
 beq :+
 cmp #3
 bne vakk1
: lda #9
 sta vl+2
 lda vn+2
 bne :+
 lda vt+2
 bne vo3x
: lda cstr
 ora conn
 bne :+
 lda vn+2
 bne vo3x
: ldx #2
 lda cs+2
 jsr note
vo3x: jmp vo3
vakk1: lda #0
 sta vn+2
 sta vt+2
 jmp vo3
vakk2: ldx #2
vch1: stx t3
 lda cs,x
 ldy cvoi,x
 sta t1
 ldx cstr
 bne vch2
 cmp vn,y                    ; klingt schon
 bne :+
 lda vt,y
 beq vch3
: lda t1
 cmp vp,y                    ; kommt gleich
 bne vch2
 lda vt,y
 bne vch3
vch2: tya
 tax
 lda t1
 jsr note
vch3: ldx t3
 ldy cvoi,x
 lda #9
 sta vl,y
 dex
 bpl vch1
vo3: ldx dnew                ; Schlagzeug
 beq vo4
 cpx #3                      ; ein SID: Hihat weglassen, der Akkord ist wichtiger
 bne :+
 lda one
 bne vo4
: lda dstart-1,x
 sta dst
 lda #0
 sta vfr
 lda #15
 sta vl+5
 stx vn+5
vo4: ; ------------------------------------ Bild je Stimme
 lda mode
 cmp #1
 bne :+
 rts
: inc arpd                  ; Arpeggio-Schritt alle zwei Bilder
 lda arpd
 lsr
 bcc :+
 inc arpc
 lda arpc
 cmp #3
 bcc :+
 lda #0
 sta arpc
: ldx #4
vf1: stx t3
 lda vt,x
 beq vf2
 dec vt,x
 bne vf9
 lda vp,x                    ; Anschlag
 sta vn,x
 lda #0
 sta va,x
 jsr iptr
 ldy vreg,x
 stx t2
 ldx t0
 lda insts+1,x
 sta sreg+5,y
 lda insts+2,x
 sta sreg+6,y
 lda insts+3,x
 sta sreg+3,y
 lda #0
 sta sreg+2,y
 lda insts,x
 sta sreg+4,y
 ldx t2
vf2: lda vn,x
 beq vf9
 inc va,x
 jsr vfreq
vf9: ldx t3
 dex
 bpl vf1
 jmp drumf
csort: ldx #2
: lda cq,x
 sta cs,x
 dex
 bpl :-
 jsr cso1
cso1: lda cs+1
 cmp cs+2
 bcc :+
 ldy cs+2
 sta cs+2
 sty cs+1
: lda cs
 cmp cs+1
 bcc :+
 ldy cs+1
 sta cs+1
 sty cs
: rts
cvoi: .byte 3,4,2
.segment "LOWBSS"
cs: .res 3
arpc: .res 1
arpd: .res 1
.segment "CODE"
; Pegel A der Stimme X: relativ zum hoechsten Wert der Note, 3 dB je Stufe
level: ldy sco
 beq :+
 sta vl,x                    ; Partitur: Pegel fertig vom Handy
 rts
: cmp vpk,x
 bcc :+
 sta vpk,x
: ldy va,x
 cpy #2
 bcs :+
 sta vpk,x
: sta t1
 lda vpk,x
 sec
 sbc t1
 lsr
 lsr
 lsr
 sta t1
 lda #15
 sec
 sbc t1
 bcs :+
 lda #1
: cmp #1
 bcs :+
 lda #1
: sta vl,x
 rts
iptr: lda instx              ; t0 = Zeiger in insts fuer Stimme X
 clc
 adc irole,x
 sta t0
 rts
; Frequenz, Vibrato, Pulsbreite, Sustain
vfreq: jsr iptr
 ldy t0
 lda insts+5,y
 cmp #12
 beq vqa
 lda one
 beq vq1
 cpx #2
 bne vq1
 ldy arpc
 lda cs,y
 bne vq2
vqa: cpx #2                      ; Arpeggio: jede Stimme laeuft versetzt durch den Akkord
 bcc vq1
 txa
 clc
 adc arpc
 tay
 lda arpw-2,y
 tay
 lda cs,y
 bne vq2
vq1: lda vn,x
vq2: clc
 adc trans
 sec
 sbc #12+21
 bcs :+
 lda #0
: cmp #96
 bcc :+
 lda #95
: tay
 lda TUNL,y
 sta s0
 lda TUNH,y
 sta s0+1
 cpx #1
 bne vq5
 lda va,x                    ; Vibrato der Melodie nach 12 Bildern
 cmp #12
 bcc vq5
 and #7
 tay
 lda vibt,y
 beq vq5
 bmi vq4
 tay
: clc
 lda s0
 adc s0+1
 sta s0
 bcc :+
 inc s0+1
: dey
 bne :--
 beq vq5
vq4: tay
: sec
 lda s0
 sbc s0+1
 sta s0
 bcs :+
 dec s0+1
: iny
 bne :--
vq5: ldy vreg,x
 lda s0
 sta sreg,y
 lda s0+1
 sta sreg+1,y
 stx t2
 ldx t0
 clc
 lda sreg+2,y                ; Pulsbreite wandert
 adc insts+4,x
 sta sreg+2,y
 lda sreg+3,y
 adc #0
 cmp #$0c
 bcc :+
 lda insts+3,x
: sta sreg+3,y
 lda insts+2,x               ; Sustain folgt der Lautstaerke des Originals
 sta t1
 ldx t2
 cpx #2
 bcs vq9
 lda va,x
 cmp #6
 bcc vq9
 lda #15
 sec
 sbc vl,x
 asl
 asl
 asl
 asl
 sta t4
 lda t1
 and #$f0
 sec
 sbc t4
 bcc :+
 bne :++
: lda #$10
: sta t4
 lda sreg+6,y
 and #$f0
 cmp t4                      ; nur leiser, nie lauter (das kann der SID nicht)
 bcc vq9
 beq vq9
 lda t1
 and #$0f
 ora t4
 sta sreg+6,y
vq9: rts
vibt: .byte 0,1,1,1,0,$ff,$ff,$ff
arpw: .byte 0,1,2,0,1,2
; ------------------------------------------------ Schlagzeug: Folge aus Steuerung, Frequenz hi; 0 = Ende
dstart: .byte 1,1+2*8,1+2*18
dtab: .byte 0
 .byte $81,$30,$41,$1a,$41,$0e,$41,$09,$41,$07,$40,$06,$40,$05,0,0
 .byte $81,$50,$41,$18,$81,$48,$81,$40,$80,$3c,$80,$38,$80,$38,$80,$38,$80,$38,0,0
 .byte $81,$f0,$80,$e0,$80,$f0,0,0
drumf: ldy dst
 beq df9
 ldx #39
 lda one
 beq :+
 ldx #14
: stx t2
 lda vfr
 bne :+
 lda #$00
 sta sreg+5,x
 lda #8
 sta sreg+3,x
 ldx vn+5
 lda dsr-1,x
 ldx t2
 sta sreg+6,x
: inc vfr
 lda dtab,y
 beq :+
 sta sreg+4,x
 lda dtab+1,y
 sta sreg+1,x
 lda #0
 sta sreg,x
 iny
 iny
 sty dst
 rts
: sta dst
 lda #$80
 sta sreg+4,x
df9: rts
dsr: .byte $f6,$d7,$83
; ------------------------------------------------ Umschalten SID <-> Original
setmode: lda sids
 and #1
 sta one
 jsr hstop
 jsr hfsel
 ldy #0
 lda mode
 beq :+
 bcc sm0
 iny                         ; ohne Sampler: 4 Bit ueber die SIDs
 sty nmon
 cmp #1
 jeq sm1
 sty one                     ; Gesang: SID 2 gibt Samples aus, SID 1 spielt allein
 bne sma
sm0: cmp #1                  ; Original aus dem Sampler: die SIDs schweigen
 bne :+
 sty nmon
 sty sidon
 jsr nmiaus
 inc hdrdirty
 jmp k_sidoff
: sty nmon
sma: jsr nmiaus
 ldx #49
: sta sreg,x
 dex
 bpl :-
 jsr setinst
 lda #1
 sta sidon
 lda nmon
 beq :+
 jsr k_sidoff
 jmp sm2
: lda #0
 ldx #24
: sta $d420,x
 dex
 bpl :-
 rts
sm1: lda #0
 sta sidon
 jsr k_sidoff
sm2: ldx #2                  ; drei Stimmen als Gleichstrom: macht die 4-Bit-Lautstaerke hoerbar
: ldy r7,x
 lda #$f0
 sta $d426,y
 lda #$49
 sta $d424,y
 lda mode
 cmp #1
 bne :+
 lda #$f0
 sta $d406,y
 lda #$49
 sta $d404,y
: dex
 bpl :--
 ldx #0
 lda #7
: .repeat 4,i
 sta RINGA+256*i,x
 sta RINGB+256*i,x
 .endrepeat
 inx
 bne :-
 lda #<RINGA
 sta nmia+1
 sta nmib+1
 sta nmic+1
 lda #>RINGA
 sta nmia+2
 lda #>RINGB
 sta nmib+2
 sta nmic+2
 lda #0
 sta wrp
 sta nerr
 lda #1
 sta wrp+1
 lda #128
 sta prev
 lda #<nmi
 ldx #>nmi
 ldy mode
 cpy #1
 beq :+
 lda #<nmiv
 ldx #>nmiv
: sta NMIV
 stx NMIV+1
 lda #40                     ; 41 us: 24 kHz
 sta $dd04
 lda #0
 sta $dd05
 lda #$81
 sta $dd0d
 lda #$11
 sta $dd0e
 inc hdrdirty
 rts
nmiaus: lda #$7f
 sta $dd0d
 lda $dd0d
 lda #0
 sta $dd0e
 rts
nmi: pha
nmia: lda RINGA
 sta $d418
nmib: lda RINGB
 sta $d438
 inc nmib+1
 inc nmia+1
 bne nmi1
 inc nmia+2
 inc nmib+2
 lda nmia+2
 and #3
 bne nmi1
 lda #>RINGA
 sta nmia+2
 lda #>RINGB
 sta nmib+2
nmi1: lda $dd0d
 pla
 rti
nmiv: pha                    ; nur SID 2
nmic: lda RINGB
 sta $d438
 inc nmic+1
 inc nmia+1
 bne :+
 inc nmia+2
 inc nmic+2
 lda nmia+2
 and #3
 bne :+
 lda #>RINGA
 sta nmia+2
 lda #>RINGB
 sta nmic+2
: lda $dd0d
 pla
 rti
; Ring auffuellen: je Sample drei Ausgaben (linear dazwischen), 5 Bit auf zwei SIDs verteilt, Rundungsfehler wandert mit
feed: lda #0
 sta t3                      ; Zahl neuer Samples
fd1: sec                     ; Vorrat = wrp - Lesestelle (mod 1024)
 lda nmia+1
 sta t0
 lda nmia+2
 and #3
 sta t1
 lda nmia+1
 cmp t0
 bcc fd1
 lda wrp
 sec
 sbc t0
 sta t0
 lda wrp+1
 sbc t1
 and #3
 sta t1
; gewuenscht: 850 Ausgaben Vorrat (35 ms) -> fehlende/3 Samples
 sec
 lda #<850
 sbc t0
 sta t0
 lda #>850
 sbc t1
 bcs :+
 rts
: sta t1
 ldx #0                      ; /3
: sec
 lda t0
 sbc #3
 sta t0
 lda t1
 sbc #0
 sta t1
 bcc :+
 inx
 bne :-
: stx t3
 cpx #0
 bne :+
 rts
: LDW k_c,INB
 clc
 lda pos
 adc #<OFFO
 sta k_r
 lda pos+1
 adc #>OFFO
 sta k_r+1
 lda pos+2
 adc base
 ldx mode
 cpx #2
 bne :+
 clc
 adc #$20                    ; Gesang liegt zwei Plaetze weiter
: sta k_r+2
 lda t3
 sta k_n
 lda #0
 sta k_n+1
 lda #$91
 jsr dma
 ldx #0
fd2: ldy prev                ; (2a+b)/3, (a+2b)/3, b
 lda third2,y
 ldy INB,x
 clc
 adc third1,y
 jsr outs
 ldy prev
 lda third1,y
 ldy INB,x
 clc
 adc third2,y
 jsr outs
 lda INB,x
 sta prev
 jsr outs
 inx
 cpx t3
 bne fd2
 clc
 lda pos
 adc t3
 sta pos
 bcc :+
 inc pos+1
 bne :+
 inc pos+2
: rts
outs: ldy mode
 cpy #1
 bne outv
 clc
 adc nerr
 bcc :+
 lda #255
: sta t4
 and #7
 sta nerr
 lda t4
 lsr
 lsr
 lsr
 tay
 lda wrp
 sta fsa+1
 sta fsb+1
 lda wrp+1
 clc
 adc #>RINGA
 sta fsa+2
 adc #>(RINGB-RINGA)
 sta fsb+2
 lda hia,y
fsa: sta RINGA
 lda hib,y
fsb: sta RINGB
 inc wrp
 bne :+
 ldy wrp+1
 iny
 tya
 and #3
 sta wrp+1
: rts
outv: clc                    ; Gesang: 4 Bit auf SID 2, Rundungsfehler wandert mit
 adc nerr
 bcc :+
 lda #255
: sta t4
 and #15
 sta nerr
 lda wrp
 sta fsv+1
 lda wrp+1
 clc
 adc #>RINGB
 sta fsv+2
 lda t4
 lsr
 lsr
 lsr
 lsr
fsv: sta RINGB
 inc wrp
 bne :+
 ldy wrp+1
 iny
 tya
 and #3
 sta wrp+1
: rts
hia: .repeat 32,i
 .byte (i+1)/2
 .endrepeat
hib: .repeat 32,i
 .byte i/2
 .endrepeat
third1: .repeat 256,i
 .byte i/3
 .endrepeat
third2: .repeat 256,i
 .byte (i*2)/3
 .endrepeat
