; Demo-Aufnahme: 16 Takte, 8 kHz, 8 Bit. Bass, Melodie, drei Akkordtoene, Schlagzeug -> REU $010900
STEP=1200
SEGN=40                      ; Huellkurve alle 5 ms
NV=8                         ; 0 Melodie 1 Bass 2-4 Akkord 5 Kick 6 Snare 7 Hihat
.segment "LOWBSS"
yil: .res NV
yih: .res NV
ypl: .res NV
yph: .res NV
yel: .res NV                 ; Huellkurve 8.8
yeh: .res NV
yeg: .res NV                 ; Reststuecke bis Notenende
yegh: .res NV
yrem: .res 2                 ; Sechzehntel bis zur naechsten Note
yix: .res 2
ystep: .res 1
ysegc: .res 1
yv: .res 1
ylfo: .res 1
ykd: .res 2
ylf: .res 2
ylast: .res 1
.segment "CODE"
ydec: .byte 8,7,8,8,8,4,3,2
yamp: .byte 36,42,14,14,14,60,40,26
ywav: .byte >w_mel,>w_bas,>w_cho,>w_cho,>w_cho,>w_sin,0,0
ylfot: .byte 0,1,2,1,0,$ff,$fe,$ff
synth: lda #0
 sta ystep
 sta yrem
 sta yrem+1
 sta yix
 sta yix+1
 ldx #NV-1
: sta yeh,x
 sta yel,x
 dex
 bpl :-
 lda #$a5
 sta ylf
 sta ylf+1
 REUA $010000+OFFO
sy1: jsr systep              ; ein Sechzehntel
 lda k_r
 pha
 lda k_r+1
 pha
 lda k_r+2
 pha
 lda ystep
 jsr prepbar
 pla
 sta k_r+2
 pla
 sta k_r+1
 pla
 sta k_r
 LDW k_c,MIXL
 LDW k_n,STEP
 lda #$90
 jsr dma
 clc
 lda k_r
 adc #<STEP
 sta k_r
 lda k_r+1
 adc #>STEP
 sta k_r+1
 bcc :+
 inc k_r+2
: inc ystep
 bne sy1
 lda #<(256*STEP)
 sta len
 lda #>(256*STEP)
 sta len+1
 lda #^(256*STEP)
 sta len+2
 jmp savelen
; Note fuer Stimme X setzen: A MIDI, Y Sechzehntel
synote: sty t0
 tay
 lda syil-21,y
 sta yil,x
 lda syih-21,y
 sta yih,x
 lda #0
 sta ypl,x
 sta yph,x
 sta yel,x
 sta yegh,x
 lda yamp,x
 sta yeh,x
 lda t0                      ; x 30 Stuecke, etwas kuerzer
 asl
 asl
 asl
 asl
 rol yegh,x
 asl
 rol yegh,x
 sec
 sbc t0
 sec
 sbc t0
 bcs :+
 dec yegh,x
: sec
 sbc #3
 bcs :+
 dec yegh,x
: sta yeg,x
 rts
systep: ldx #0               ; Melodie und Bass aus der Partitur
sn1: lda yrem,x
 bne sn3
 ldy yix,x
 cpx #0
 bne :+
 lda smel,y
 pha
 lda smel+1,y
 bne :++
: lda sbas,y
 pha
 lda sbas+1,y
: sta yrem,x
 tay
 inc yix,x
 inc yix,x
 pla
 beq sn3
 jsr synote
sn3: dec yrem,x
 inx
 cpx #2
 bne sn1
 lda ystep
 and #7
 bne sn4
 lda ystep                   ; Akkord zweimal je Takt
 lsr
 lsr
 lsr
 lsr
 sta t1
 asl
 adc t1
 sta t1
 ldx #2
: stx t2
 ldy t1
 lda scho,y
 ldy #8
 jsr synote
 inc t1
 ldx t2
 inx
 cpx #5
 bne :-
sn4: ldy ystep
 lda sdru,y
 beq sn5
 clc
 adc #4
 tax
 lda yamp,x
 sta yeh,x
 lda #60
 sta yeg,x
 lda #0
 sta yegh,x
 sta yel,x
 sta yph,x
 cpx #5
 bne sn5
 lda #<900
 sta ykd
 lda #>900
 sta ykd+1
sn5: LDW ptr,MIXL
 lda #STEP/SEGN
 sta ysegc
sy3: ldx #NV-1               ; Anfangswert: Mitte minus 111 je klingender Stimme
 lda #128
: ldy yeh,x
 bne :+
 ldy yel,x
 beq :++
: sec
 sbc #111
: dex
 bpl :---
 ldy #SEGN-1
: sta (ptr),y
 dey
 bpl :-
 ldx #0
sy4: stx yv
 lda yeh,x
 ora yel,x
 beq sy5
 jsr syseg
sy5: ldx yv
 inx
 cpx #NV
 bne sy4
 inc ylfo
 clc
 lda ptr
 adc #SEGN
 sta ptr
 bcc :+
 inc ptr+1
: dec ysegc
 bne sy3
 rts
; ein Stueck Stimme X nach (ptr)
syseg: lda yeh,x
 ora #$80
 sta p1
 eor #$ff
 sta p2
 lda #>sqta
 sta p1+1
 lda #>sqtb
 sta p2+1
 cpx #6
 bcc :+
 jmp synoise
: lda yil,x
 sta s0
 lda yih,x
 sta s0+1
 cpx #5
 bne sg2
 clc                         ; Kick: Tonhoehe faellt von 155 auf 45 Hz
 lda ykd
 adc #<369
 sta s0
 lda ykd+1
 adc #>369
 sta s0+1
 lda ykd+1
 lsr
 sta t1
 lda ykd
 ror
 lsr t1
 ror
 lsr t1
 ror
 sta t0
 sec
 lda ykd
 sbc t0
 sta ykd
 lda ykd+1
 sbc t1
 sta ykd+1
 jmp sg4
sg2: cpx #0
 bne sg4
 lda ylfo                    ; Vibrato 5 Hz
 lsr
 lsr
 and #7
 tay
 lda ylfot,y
 beq sg4
 bmi :+
 tay
: tay
 bmi sg3
: clc
 lda s0
 adc s0+1
 sta s0
 bcc :+
 inc s0+1
: dey
 bne :--
 beq sg4
sg3: sec
 lda s0
 sbc s0+1
 sta s0
 bcs :+
 dec s0+1
: iny
 bne sg3
sg4: lda ywav,x
 sta sgw+2
 lda ypl,x
 sta s1
 lda yph,x
 sta s1+1
 ldy #0
sgl: sty t0
 ldx s1+1
sgw: ldy w_mel,x
 lda (p1),y
 sec
 sbc (p2),y
 ldy t0                      ; C=1: Versatz 111 je Stimme steckt im Anfangswert
 adc (ptr),y
 sta (ptr),y
 clc
 lda s1
 adc s0
 sta s1
 lda s1+1
 adc s0+1
 sta s1+1
 iny
 cpy #SEGN
 bne sgl
 ldx yv
 lda s1
 sta ypl,x
 lda s1+1
 sta yph,x
syenv: ldy ydec,x            ; Huellkurve klingt ab
 lda yeg,x
 bne :+
 lda yegh,x
 bne :+
 ldy #1                      ; Note zu Ende: schnell weg
 bne se1
: lda yeg,x
 bne :+
 dec yegh,x
: dec yeg,x
se1: lda yeh,x
 sta t1
 lda yel,x
: lsr t1
 ror
 dey
 bne :-
 sta t0
 sec
 lda yel,x
 sbc t0
 sta yel,x
 lda yeh,x
 sbc t1
 sta yeh,x
 rts
; Snare (Rauschen + 185 Hz) und Hihat (hoehenbetontes Rauschen)
synoise: ldy #0
sz1: sty t0
 lda ylf+1
 lsr
 ror ylf
 bcc :+
 eor #$b4
: sta ylf+1
 lda ylf
 cpx #6
 beq sz2
 tay                         ; Hihat: Differenz
 lsr
 sta t1
 lda ylast
 lsr
 sta t2
 sty ylast
 lda t1
 clc
 adc #128
 sec
 sbc t2
 tay
 jmp sz3
sz2: lsr                     ; Snare: halb Rauschen, halb Ton
 sta t1
 lda ypl,x
 clc
 adc #<1516
 sta ypl,x
 lda yph,x
 adc #>1516
 sta yph,x
 tay
 lda w_sin,y
 lsr
 clc
 adc t1
 tay
sz3: lda (p1),y
 sec
 sbc (p2),y
 ldy t0                      ; C=1: Versatz 111 je Stimme steckt im Anfangswert
 adc (ptr),y
 sta (ptr),y
 iny
 cpy #SEGN
 bne sz1
 jmp syenv
