; Klang in 16 Bit ueber "Ultimate Audio" ($DF20-$DFFF, im Menue einschalten). Gesang: Bank $60, Original: Bank $80, beide gepackt vom Handy.
; Je Bild entpackt hfeed bis zu drei Bloecke (512 Werte, 32 kHz) in zwei Ringe zu 64 KB, der Sampler liest sie im Kreis
; Gesang-Block 132 Byte: Stand (lo,hi,Stufe,0), 128 Byte zu zwei Werten mit 16 kHz, der C64 rechnet die Zwischenwerte
; Original-Block 392 Byte: Stand Mitte, Stand Seite, 256 Byte Mitte mit 32 kHz, 128 Byte Seite mit 16 kHz
HBV=$60
HBO=$80
HRL=$58                      ; Ringe links, rechts
HRR=$59
HTP=$70                      ; Tabellen $7000-$7FFF: je Halbbyte eine Seite, 0 Schritt lo, 64 hi, 128 naechste Stufe
MLO=$6f00
MHI=$9f00
ULO=$ca00
UHI=$cb00
HIN=$c0f8
HSI=$c1fc
SLO=$c280                    ; Seite bzw. Gesang mit 16 kHz, davor drei alte Werte
SHI=$c304
HLB=$cc00
.import __PAGED_LOAD__,__PAGED_SIZE__
.assert __PAGED_LOAD__+__PAGED_SIZE__<=MLO,lderror,"Programm reicht in die Puffer von hifi.s"
HRB=$ce00
.segment "ZEROPAGE":zeropage
hpa: .res 2
hpb: .res 2
hpc: .res 2
hml: .res 1
hmh: .res 1
hsl: .res 1
hsh: .res 1
hmi: .res 1
hsi: .res 1
ha: .res 2
hb: .res 2
ht: .res 1
.segment "LOWBSS"
hua: .res 1                  ; 1 = Sampler da
hplay: .res 1                ; 1 = Stimmen laufen
hrate: .res 1
hinc: .res 3                 ; pos je Bild: 1/65536, lo, hi weggelassen (immer < 256): Bruch lo, Bruch hi, ganz
hpf: .res 2                  ; Bruchteil von pos
hlimv: .res 3                ; geladen: Gesang, Original
hlimo: .res 3
hsrc: .res 3                 ; naechster Block, Abstand vom Anfang der Datei
hwr: .res 2                  ; Schreibstelle im Ring (Byte)
hahead: .res 2               ; Werte Vorrat
hfrm: .res 1
hhalf: .res 1
ovol: .res 1                 ; Original 0-7
vvol: .res 1                 ; Gesang 0-7
nmon: .res 1                 ; 1 = Ausgabe ueber NMI laeuft
mtouch: .res 1               ; Betriebsart von Hand gewaehlt
hdiv: .res 9
.segment "CODE"
hstep:
 .word 16,18,20,23,26,29,33,37,42,48,54,61,68,77,87,98
 .word 111,125,141,159,180,203,229,259,292,329,372,420,474,535,603,681
 .word 768,867,979,1105,1247,1407,1588,1792,2023,2283,2577,2908,3282,3704,4181,4719
 .word 5325,6010,6783,7656,8640,9752,11006,12422,14019,15822,17857,20154,22746,25672,28974,32700
hadj: .byte <(-1),<(-1),0,0,1,2,3,4
vvt: .byte 8,13,19,26,34,43,53,63
; ------------------------------------------------ Ist der Sampler da? Messen, wie schnell er laeuft
hinit: lda #6
 sta vvol
 lda #7
 sta ovol
 lda #0
 sta hua
 sta hplay
 sta nmon
 sta mtouch
 ldx #50
: lda $df21
 cmp #$10
 bne hi9
 dex
 bne :-
 ldx #0                      ; Stille fuer die Messung
 txa
: sta MLO,x
 inx
 bne :-
 ldx #0
: txa
 pha
 sta k_r+1
 lda #0
 sta k_r
 lda #HRL
 sta k_r+2
 LDW k_c,MLO
 LDW k_n,256
 jsr k_stash
 pla
 tax
 inx
 cpx #128
 bne :-
 lda #193                    ; 32 kHz beim Ultimate 64 und beim C64 Ultimate
 sta hrate
 jsr hmess
 bcs hi9
 lda hinc+2                  ; aeltere Kerne zaehlen schneller
 cmp #165
 bcc :+
 lda #205
 sta hrate
 jsr hmess
 bcs hi9
: lda #1
 sta hua
 jmp hgen
hi9: rts
; 16384 Werte abspielen und die Takte zaehlen: hinc = 4096*19656*65536/Takte. C=1: kein Ton gekommen
hmess: sei
 lda #$7f
 sta $dd0d
 lda $dd0d
 lda #0
 sta $dd0e
 sta $dd0f
 sta $df20
 sta $df21
 lda #$ff
 sta $dd04
 sta $dd05
 sta $dd06
 sta $dd07
 sta $df3f
 ldx #0
 ldy #HRL
 jsr hset
 lda #0
 sta $df21
 sta $df2a                   ; Laenge 32768 Byte
 sta $df2b
 sta $df29
 lda #$80
 sta $df2a
 lda #$51                    ; B zaehlt Unterlaeufe von A
 sta $dd0f
 lda #$11
 sta $dd0e
 lda #$15                    ; 16 Bit, Meldung am Ende, los
 sta $df20
: lda $df20
 and #$fe
 bne :+
 lda $dd07
 cmp #$ff
 bne hm8
 lda $dd06
 cmp #$e0                    ; 2 Sekunden
 bcs :-
hm8: jsr hmaus
 sec
 rts
: lda #0
 sta $dd0e
 sec
 lda #$ff
 sbc $dd04
 sta hdiv+6                  ; Teiler
 lda #$ff
 sbc $dd05
 sta hdiv+7
 lda #$ff
 sbc $dd06
 sta hdiv+8
 jsr hmaus
 lda #0                      ; 19656*2^28 = $4CC8 << 28
 sta hdiv
 sta hdiv+1
 sta hdiv+2
 sta hinc
 sta hinc+1
 sta hinc+2
 sta ha
 sta ha+1
 sta hb
 lda #$c8
 sta hdiv+3
 lda #$4c
 sta hdiv+4
 ldx #44                     ; 16 Bit Zahl und 28 Nullen
hdv: asl hdiv+3
 rol hdiv+4
 rol ha
 rol ha+1
 rol hb
 sec
 lda ha
 sbc hdiv+6
 tay
 lda ha+1
 sbc hdiv+7
 sta hb+1
 lda hb
 sbc hdiv+8
 bcc :+
 sta hb
 lda hb+1
 sta ha+1
 sty ha
: rol hinc
 rol hinc+1
 rol hinc+2
 dex
 bne hdv
 lda hinc+2                  ; glaubhaft sind 120-220
 cmp #120
 bcc :+
 cmp #220
 bcs :++
 clc
 rts
: sec
: rts
hmaus: lda #0
 sta $df20
 sta $df21
 sta $dd0e
 sta $dd0f
 lda #$ff
 sta $df3f
 lda $dd0d
 cli
 rts
; Stimme X (0, $20) auf Ring Y
hset: lda #1
 sta $df24,x
 tya
 sta $df25,x
 lda #0
 sta $df26,x
 sta $df27,x
 sta $df2e,x
 sta $df31,x
 sta $df32,x
 sta $df33,x
 sta $df36,x
 sta $df37,x
 sta $df2a,x
 sta $df2b,x
 lda #1
 sta $df29,x
 sta $df35,x
 lda hrate
 sta $df2f,x
 rts
; Tabellen der Schritte
hgen: lda #0
 sta hpa
 lda #64
 sta hpb
 lda #128
 sta hpc
 ldx #0                      ; Stufe
hg1: txa
 asl
 tay
 lda hstep,y
 sta ha
 sta hb
 lda hstep+1,y
 sta ha+1
 lsr                         ; hb = Schritt/4 (Zuwachs), ha = Schritt/8 (Anfang)
 ror hb
 lsr
 ror hb
 sta hb+1
 lsr
 sta ha+1
 lda hb
 ror
 sta ha
 ldy #0                      ; Groesse 0-7
hg2: sty ht
 tya
 ora #HTP
 jsr hgp
 stx hg3+1
 ldy hg3+1
 lda ha
 sta (hpa),y
 lda ha+1
 sta (hpb),y
 jsr hgn
 lda ht
 ora #HTP+8
 jsr hgp
 sec
 lda #0
 sbc ha
 sta (hpa),y
 lda #0
 sbc ha+1
 sta (hpb),y
 jsr hgn
 clc
 lda ha
 adc hb
 sta ha
 lda ha+1
 adc hb+1
 sta ha+1
 ldy ht
 iny
 cpy #8
 bne hg2
 inx
 cpx #64
 bne hg1
hg3: lda #0
 rts
hgp: sta hpa+1
 sta hpb+1
 sta hpc+1
 rts
hgn: stx hg4+1               ; naechste Stufe, 0-63
 ldy ht
 lda hadj,y
 clc
hg4: adc #0
 bpl :+
 lda #0
: cmp #64
 bcc :+
 lda #63
: ldy hg4+1
 sta (hpc),y
 rts
; ------------------------------------------------ Soll der Sampler das spielen? C=0 ja
hfsel: lda hua
 beq hs0
 lda sco
 beq hs0
 jsr slot
 bcs hs0
 ldy mode
 beq hs0
 lda oda,x
 and hmbit-1,y
 beq hs0
 clc
 rts
hs0: sec
 rts
hmbit: .byte 8,4
hstop: lda hplay
 beq :+
 lda #0
 sta hplay
 ldx #$60
hsp1: sta $df21,x
 sta $df20,x
 jsr hnx
 bcs hsp1
: rts
hnx: pha                     ; naechste der vier Stimmen: X=$60,$40,$20,0
 txa
 sec
 sbc #$20
 tax
 pla
 rts
hvol: lda hplay              ; Lautstaerke der Stimmen
 beq hsp9
 ldx mode
 ldy ovol-1,x
 lda vvt,y
 ldx #$60
: sta $df21,x
 jsr hnx
 bcs :-
hsp9: rts
; ab pos spielen: pos auf den Blockanfang, Ring vorfuellen, los
hstart: lda pos
 and #$80
 sta pos
 asl                         ; Block = pos/128
 lda pos+1
 rol
 sta s1
 lda pos+2
 rol
 sta s1+1
 lda #0
 sta hpf
 sta hpf+1
 sta hwr
 sta hwr+1
 sta hahead
 sta hahead+1
 sta s2+2
 ldx #2
: sta SLO,x
 sta SHI,x
 dex
 bpl :-
 lda s1                      ; *4
 sta s2
 lda s1+1
 sta s2+1
 ldx #2
 jsr hsh2
 ldy mode
 cpy #1
 beq :+
 lda s2                      ; Gesang: *(128+4)
 sta hsrc
 lda s2+1
 sta hsrc+1
 lda s2+2
 sta hsrc+2
 ldx #5
 jsr hsh2
 jsr hadd
 jmp hst3
: ldx #1                     ; Original: *(256+128+8)
 jsr hsh2
 lda s2
 sta hsrc
 lda s2+1
 sta hsrc+1
 lda s2+2
 sta hsrc+2
 ldx #4
 jsr hsh2
 jsr hadd
 ldx #1
 jsr hsh2
 jsr hadd
hst3: jsr hblk
 jsr hblk
 jsr hblk
 ldx #$60                    ; vier Stimmen, damit es neben den SIDs laut genug ist: Original zwei links, zwei rechts, Gesang alle in der Mitte
hst4: ldy #HRL
 lda mode
 cmp #1
 bne :+
 txa
 and #$20
 beq :+
 ldy #HRR
: jsr hset
 lda mode
 cmp #1
 beq :+
 lda #7
 bne :++
: txa
 and #$20
 beq :+
 lda #15
: sta $df22,x
 jsr hnx
 bcs hst4
 lda #1
 sta hplay
 jsr hvol
 lda #$13                    ; 16 Bit, im Kreis, los
 ldx #$60
: sta $df20,x
 jsr hnx
 bcs :-
 lda k_frm
 sta hfrm
 rts
hsh2: asl s2
 rol s2+1
 rol s2+2
 dex
 bne hsh2
 rts
hadd: clc
 lda hsrc
 adc s2
 sta hsrc
 lda hsrc+1
 adc s2+1
 sta hsrc+1
 lda hsrc+2
 adc s2+2
 sta hsrc+2
 rts
; je Bild, statt pos+160: C=0 pos ist weitergelaufen
hfeed: lda hplay
 bne hf1
 lda pos+2                   ; Vorlauf: noch nichts zu spielen
 bpl :+
 sec
 rts
: jsr hstart
 clc
 rts
hf1: lda k_frm               ; vergangene Bilder
 tax
 sec
 sbc hfrm
 stx hfrm
 tax
 beq hf4
 cpx #12
 bcc hf2
 ldx #12
hf2: clc
 lda hpf
 adc hinc
 sta hpf
 lda hpf+1
 adc hinc+1
 sta hpf+1
 lda pos
 adc hinc+2
 sta pos
 bcc :+
 inc pos+1
 bne :+
 inc pos+2
: lda hinc+2                 ; Vorrat - 4*pos
 sta ht
 lda #0
 asl ht
 rol
 asl ht
 rol
 sta ha
 lda hinc+1
 rol
 rol
 rol
 and #3
 ora ht
 sta ht
 sec
 lda hahead
 sbc ht
 sta hahead
 lda hahead+1
 sbc ha
 sta hahead+1
 dex
 bne hf2
hf4: lda #3
 sta hhalf+0
hf5: lda hahead+1            ; 8192 Werte (1/4 Sekunde) Vorrat halten
 bmi :+
 cmp #$20
 bcs hf6
: lda hhalf
 pha
 jsr hblk
 pla
 sec
 sbc #1
 sta hhalf
 bne hf5
hf6: clc
 rts
; ------------------------------------------------ einen Block entpacken: 512 Werte in die Ringe
hblk: ldy mode
 cpy #1
 beq hbo
 LDW k_c,HSI
 LDW k_n,132
 ldx #0
 lda #HBV
 bne :+
hbo: LDW k_c,HIN
 LDW k_n,392
 ldx #3
 lda #HBO
: sta ht
 clc                         ; schon geladen?
 lda hsrc
 sta k_r
 adc k_n
 sta ha
 lda hsrc+1
 sta k_r+1
 adc k_n+1
 sta ha+1
 lda hsrc+2
 pha
 adc #0
 sta hb
 pla
 clc
 adc ht
 sta k_r+2
 lda hlimv,x
 cmp ha
 lda hlimv+1,x
 sbc ha+1
 lda hlimv+2,x
 sbc hb
 php
 lda ha
 sta hsrc
 lda ha+1
 sta hsrc+1
 lda hb
 sta hsrc+2
 plp
 bcs hb1
 ldx #0                      ; noch nicht da oder Lied zu Ende: Stille
 txa
: sta HLB,x
 sta HLB+256,x
 sta HRB,x
 sta HRB+256,x
 inx
 bne :-
 jsr hout
 jmp hout
hb1: lda #$91
 jsr dma
 lda mode
 cmp #1
 bne :+
 lda HIN
 sta hml
 lda HIN+1
 sta hmh
 lda HIN+2
 sta hmi
 lda HIN+4
 sta hsl
 lda HIN+5
 sta hsh
 lda HIN+6
 jmp :++
: lda HSI
 sta hsl
 lda HSI+1
 sta hsh
 lda HSI+2
: sta hsi
 lda #0
 sta hpa
 lda #64
 sta hpb
 lda #128
 sta hpc
 lda #0
 jsr hhb
 lda #$80
hhb: sta hmsm+1              ; halber Block
 lsr
 clc
 sta hmss+1
 jsr hside
 lda mode
 cmp #1
 bne hvo
 jsr hmid
 ldx #0                      ; L = Mitte + Seite, R = Mitte - Seite
 ldy #0
hx1: clc
 lda MLO,x
 adc ULO,x
 sta HLB,y
 lda MHI,x
 adc UHI,x
 sta HLB+1,y
 sec
 lda MLO,x
 sbc ULO,x
 sta HRB,y
 lda MHI,x
 sbc UHI,x
 sta HRB+1,y
 iny
 iny
 inx
 bpl hx1
hx2: clc
 lda MLO,x
 adc ULO,x
 sta HLB+256,y
 lda MHI,x
 adc UHI,x
 sta HLB+257,y
 sec
 lda MLO,x
 sbc ULO,x
 sta HRB+256,y
 lda MHI,x
 sbc UHI,x
 sta HRB+257,y
 iny
 iny
 inx
 bne hx2
 jmp hout
hvo: ldx #0
 ldy #0
: lda ULO,x
 sta HLB,y
 lda UHI,x
 sta HLB+1,y
 lda ULO+128,x
 sta HLB+256,y
 lda UHI+128,x
 sta HLB+257,y
 iny
 iny
 inx
 bpl :-
; 256 Werte in die Ringe
hout: LDW k_c,HLB
 lda #HRL
 jsr ho1
 lda mode
 cmp #1
 bne :+
 LDW k_c,HRB
 lda #HRR
 jsr ho1
: clc
 lda hwr+1
 adc #2
 sta hwr+1
 inc hahead+1
 rts
ho1: sta k_r+2
 lda hwr
 sta k_r
 lda hwr+1
 sta k_r+1
 LDW k_n,512
 lda #$90
 jmp dma
.macro HNIB lo,hi,dl,dh
 sta hpa+1
 sta hpb+1
 sta hpc+1
 clc
 lda (hpa),y
 adc lo
 sta lo
 sta dl,x
 lda (hpb),y
 adc hi
 sta hi
 sta dh,x
 lda (hpc),y
 tay
 inx
.endmacro
; Mitte: 128 Byte -> 256 Werte
hmid: ldx #0
 ldy hmi
hmsm: lda $c100
 inc hmsm+1
 sta ht
 lsr
 lsr
 lsr
 lsr
 ora #HTP
 HNIB hml,hmh,MLO,MHI
 lda ht
 and #15
 ora #HTP
 HNIB hml,hmh,MLO,MHI
 bne hmsm
 sty hmi
 rts
; Seite oder Gesang: 64 Byte -> 128 Werte -> 256 Werte
hside: ldx #0
 ldy hsi
hmss: lda $c200
 inc hmss+1
 sta ht
 lsr
 lsr
 lsr
 lsr
 ora #HTP
 HNIB hsl,hsh,SLO+3,SHI+3
 lda ht
 and #15
 ora #HTP
 HNIB hsl,hsh,SLO+3,SHI+3
 bpl hmss
 sty hsi
 ldx #0                      ; gerade: der Wert selbst; ungerade: (9*(b+c)-a-d)/16
 ldy #0
hi1: lda SLO+1,x
 sta ULO,y
 lda SHI+1,x
 sta UHI,y
 clc
 lda SLO+1,x
 adc SLO+2,x
 sta ha
 lda SHI+1,x
 adc SHI+2,x
 cmp #$80
 ror
 sta ha+1
 ror ha
 clc
 lda SLO,x
 adc SLO+3,x
 sta hb
 lda SHI,x
 adc SHI+3,x
 cmp #$80
 ror
 sta hb+1
 ror hb
 sec
 lda ha
 sbc hb
 sta hb
 lda ha+1
 sbc hb+1
 .repeat 3
 cmp #$80
 ror
 ror hb
 .endrepeat
 sta hb+1
 clc
 lda hb
 adc ha
 sta ULO+1,y
 lda hb+1
 adc ha+1
 sta UHI+1,y
 iny
 iny
 inx
 bpl hi1
 ldx #2
: lda SLO+128,x
 sta SLO,x
 lda SHI+128,x
 sta SHI,x
 dex
 bpl :-
 rts
