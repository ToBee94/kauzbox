; ============================================================ Virtueller 6502: Gast mit 64 KB in der REU, Seiten zu 256 Byte im Cache, Zeropage und Stapel fest
.segment "ZEROPAGE"
pcl: .res 1                   ; Befehlszaehler: Zeile
pcp: .res 2                   ; Seite im C64 (unteres Byte immer 0)
pch: .res 1                   ; Seite des Gastes
ga: .res 1
gx: .res 1
gy: .res 1
gsp: .res 1
gn: .res 1                    ; Bit 7 = N
gz: .res 1                    ; 0 = Z
gc: .res 1                    ; Bit 0 = C
gv: .res 1
gd: .res 1
gi: .res 1
eap: .res 2                   ; Seite der Daten (unteres Byte 0)
eal: .res 1
eag: .res 1
tA: .res 1
tX: .res 1
wv: .res 1
slc: .res 1                   ; Spruenge bis zur naechsten Zeitpruefung
evl: .res 2
vlim: .res 1
vfr: .res 1
mpg: .res 1
clk: .res 1
.segment "LOWBSS"
gzp: .res 256
gst: .res 256
pgt: .res 256                 ; Gastseite -> C64-Seite, 0 = nicht da
wpgt: .res 256                ; dasselbe, wenn schon beschrieben
.segment "DATA"
nslot: .res 1
sltg: .res 64                 ; Gastseite je Fach, 0 leer
slth: .res 64                 ; C64-Seite je Fach
gimg: .res 1                  ; REU-Bank des Gastes
SLN = 128
.macro FETCH
 .local o
 ldy pcl
 lda (pcp),y
 inc pcl
 bne o
 jsr pgadv
o:
.endmacro
.macro LOADP
 .local o
 lda pgt,x
 bne o
 jsr miss
o: sta eap+1
 ldy eal
 lda (eap),y
.endmacro
.macro STORE v
 .local s
 lda wpgt,x
 beq s
 sta eap+1
 ldy eal
 lda v
 sta (eap),y
 jmp next
s: lda v
 jmp wslow
.endmacro
.segment "CODE"
pgadv: sta tA                 ; Befehlszaehler laeuft auf die naechste Seite; A, X, C bleiben
 stx tX
 php
 inc pch
 ldx pch
 lda pgt,x
 bne :+
 jsr missx
: sta pcp+1
 plp
 ldx tX
 lda tA
 rts
missx: cpx #$d0               ; ausfuehren aus dem I/O-Bereich: nein
 jcc miss
 cpx #$e0
 jcs miss
 lda #2
 sta vbad
 lda #>iobuf
 rts
npg: jsr pgadv                ; (A und C bleiben)
 jmp disp
; ---- Befehl holen und verzweigen
next: ldy pcl
 lda (pcp),y
 inc pcl
 beq npg
disp: asl
 bcs :+
 sta n0+1
n0: jmp (optab)
: sta n1+1
n1: jmp (optab+256)
.include "vmops.inc"
; ---- Seite X in den Cache -> A = C64-Seite. Bei I/O: Wert nach iobuf
miss: stx mpg
 cpx #$d0
 bcc ms0
 cpx #$e0
 bcs ms0
 lda gzp+1
 and #3
 beq ms9
 jsr ioread
 ldy eal
 sta iobuf,y
 lda #>iobuf
 rts
ms9: lda #$91                 ; RAM unter dem I/O: ein Byte direkt
 jsr dma1
 lda #>iobuf
 rts
ms0: ldx clk
ms1: inx
 cpx nslot
 bcc :+
 ldx #0
: ldy sltg,x
 beq ms3
 cpy pch
 beq ms1
 lda wpgt,y
 beq ms2
 tya
 sta gpg
 lda slth,x
 ldy #$90
 jsr pgdma
 ldy sltg,x
ms2: lda #0
 sta pgt,y
 sta wpgt,y
ms3: stx clk
 lda mpg
 sta sltg,x
 sta gpg
 lda slth,x
 ldy #$91
 jsr pgdma
 ldy mpg
 lda slth,x
 sta pgt,y
 rts
.segment "DATA"
gpg: .res 1
.segment "CODE"
pgdma: sta $df03              ; A = C64-Seite, gpg = Gastseite, Y = Befehl; X bleibt
 lda #0
 sta $df02
 sta $df04
 sta $df07
 sta $df09
 sta $df0a
 lda gpg
 sta $df05
 lda gimg
 sta $df06
 lda #1
 sta $df08
 sty $df01
 rts
dma1: pha                     ; ein Byte iobuf+eal <-> Gast mpg:eal
 lda eal
 sta $df02
 sta $df04
 lda #>iobuf
 sta $df03
 lda mpg
 sta $df05
 lda gimg
 sta $df06
 lda #1
 sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 pla
 sta $df01
 rts
ioread: lda mpg               ; was ein Lied so liest: Zufall, Rasterzeile, Zeitgeber
 cmp #$d4
 bcc ir2
 cmp #$d8
 bcs ir2
 lda eal
 and #31
 cmp #$1b
 beq ir1
 cmp #$1c
 beq ir1
 lda #0
 rts
ir1: jmp k_rnd
ir2: inc iorc
 lda iorc
 rts
.segment "DATA"
iorc: .res 1
.segment "CODE"
; ---- Schreiben auf saubere Seite oder I/O. A = Wert, X = Seite, eal
wslow: jsr wsub
 jmp next
wsub: sta wv
 lda wpgt,x
 bne ws2
 cpx #$d0
 bcc ws1
 cpx #$e0
 bcs ws1
 lda gzp+1
 and #3
 beq ws3
 cpx #$d4
 bcc ws5
 cpx #$d8
 bcs ws4
 lda eal                      ; SID
 and #31
 cmp #25
 bcs ws5
 jmp sidw
ws4: cpx #$dc
 bne ws5
 ldy eal
 cpy #4
 bcc ws5
 cpy #6
 bcs ws5
 lda wv
 sta cia-4,y
ws5: rts
ws3: stx mpg
 ldy eal
 lda wv
 sta iobuf,y
 lda #$90
 jmp dma1
ws1: stx eag
 lda pgt,x
 bne :+
 jsr miss
 ldx eag
: sta wpgt,x
ws2: sta eap+1
 ldy eal
 lda wv
 sta (eap),y
 rts
; ---- Adressen fuer die selteneren Befehle: -> eal, X
e_inx: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 sta eal
 inx
 lda gzp,x
 tax
 rts
e_zp: FETCH
 sta eal
 ldx #0
 rts
e_zpx: FETCH
 clc
 adc gx
 sta eal
 ldx #0
 rts
e_zpy: FETCH
 clc
 adc gy
 sta eal
 ldx #0
 rts
e_abs: FETCH
 sta eal
 FETCH
 tax
 rts
e_abx: FETCH
 clc
 adc gx
 jmp eab
e_aby: FETCH
 clc
 adc gy
eab: sta eal
 FETCH
 adc #0
 tax
 rts
e_iny: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 rts
; ---- Lesen fuer Aendern: Seite merken
r_zpx: jsr e_zpx
 jmp rmr
r_abs: jsr e_abs
 jmp rmr
r_abx: jsr e_abx
rmr: stx eag
 LOADP
 rts
wnz: sta gn
 sta gz
 ldx eag
 jmp wslow
; ---- Rechnen
doadc: sta tA
 lda gd
 bne adcd
 lda gc
 lsr
 lda ga
 adc tA
adc1: sta ga
 sta gn
 sta gz
 rol gc
 lda #0
 bvc :+
 lda #$40
: sta gv
 jmp next
adcd: sei
 lda gc
 lsr
 sed
 lda ga
 adc tA
 cld
 cli
 jmp adc1
dosbc: sta tA
 lda gd
 bne sbcd
 lda gc
 lsr
 lda ga
 sbc tA
 jmp adc1
sbcd: sei
 lda gc
 lsr
 sed
 lda ga
 sbc tA
 cld
 cli
 jmp adc1
docmp: sta tA                 ; Y = Register
 tya
 sec
 sbc tA
 sta gn
 sta gz
 rol gc
 jmp next
dobit: sta gn
 tax
 and #$40
 sta gv
 txa
 and ga
 sta gz
 jmp next
dophp: jsr getp
 ldx gsp
 sta gst,x
 dec gsp
 jmp next
getp: lda gc
 and #1
 ora gd
 ora gi
 ora #$30
 ldx gz
 bne :+
 ora #2
: bit gn
 bpl :+
 ora #$80
: ldx gv
 beq :+
 ora #$40
: rts
doplp: inc gsp
 ldx gsp
 lda gst,x
 jsr setp
 jmp next
setp: sta gn
 sta gc
 tax
 and #2
 eor #2
 sta gz
 txa
 and #4
 sta gi
 txa
 and #8
 sta gd
 txa
 and #$40
 sta gv
 rts
; ---- Spruenge
brt: lda tA                   ; Abstand
 clc
 adc pcl
 sta pcl
 bit tA
 bmi brm
 bcc br1
 inc pch
 bne br2
brm: bcs br1
 dec pch
br2: ldx pch
sepg: lda pgt,x
 bne :+
 jsr missx
: sta pcp+1
br1: dec slc
 beq slice
 jmp next
slice: lda #SLN
 sta slc
 inc evl
 bne :+
 inc evl+1
 lda evl+1
 cmp vlim
 bcs vhang
: lda vbad
 bne vhang
 lda evl
 and #7
 bne :+
 jsr k_pump
: lda k_frm
 cmp vfr
 bne :+
 jmp next
: lda #0                      ; Zeit ist um, spaeter weiter
 rts
vhang: lda #2
 sta vbad
 rts
dojam: lda #2                 ; Befehl, an dem auch ein echter 6502 stehen bliebe
 sta vbad
 rts
dojmp: FETCH
 sta eag
 FETCH
 tax
 lda eag
 sta pcl
 stx pch
 jmp sepg
dojmi: jsr e_abs
 stx eag
 LOADP
 pha
 inc eal
 ldx eag
 LOADP
 tax
 pla
 sta pcl
 stx pch
 jmp sepg
dojsr: FETCH
 sta eag
 ldx gsp
 lda pch
 sta gst,x
 dex
 lda pcl
 sta gst,x
 dex
 stx gsp
 ldy pcl
 lda (pcp),y
 tax
 lda eag
 sta pcl
 stx pch
 jmp sepg
dorts: ldx gsp
 cpx #$fe
 bcs vdone
 inx
 lda gst,x
 sta pcl
 inx
 lda gst,x
 stx gsp
 tax
 inc pcl
 bne :+
 inx
: stx pch
 jmp sepg
vdone: lda #1
 rts
dorti: ldx gsp
 cpx #$fd
 bcs vdone
 inx
 lda gst,x
 pha
 inx
 lda gst,x
 sta pcl
 inx
 lda gst,x
 sta pch
 stx gsp
 pla
 jsr setp
 ldx pch
 jmp sepg
; ---- inoffizielle Befehle: eal, X stehen schon
i_slo: jsr rmr
 asl
 rol gc
 jsr iw
 ora ga
inz: sta ga
 sta gn
 sta gz
 jmp next
i_rla: jsr rmr
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 jsr iw
 and ga
 jmp inz
i_sre: jsr rmr
 lsr
 rol gc
 jsr iw
 eor ga
 jmp inz
i_rra: jsr rmr
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 jsr iw
 jmp doadc
i_dcp: jsr rmr
 sec
 sbc #1
 jsr iw
 ldy ga
 jmp docmp
i_isc: jsr rmr
 clc
 adc #1
 jsr iw
 jmp dosbc
iw: pha
 ldx eag
 jsr wsub
 pla
 rts
i_lax: LOADP
 sta gx
 jmp inz
i_sax: lda ga
 and gx
 jmp wslow
i_sbx: sta tA
 lda ga
 and gx
 sec
 sbc tA
 rol gc
 sta gx
 sta gn
 sta gz
 jmp next
; ---- Aufruf vorbereiten: A = lo, X = hi. Danach vrun, bis A<>0 (1 fertig, 2 Absturz)
vcall: sta pcl
 stx pch
 lda #$ff
 sta gsp
 lda #0
 sta pcp
 sta eap
 sta evl
 sta evl+1
 sta gd
 sta vbad
 lda #SLN
 sta slc
 rts
vrun: ldx pch
 lda pgt,x
 bne :+
 jsr missx
: sta pcp+1
 jmp next
; ---- Cache leeren: alles Beschriebene zurueck, auch Zeropage und Stapel
vflush: ldx nslot
vf1: dex
 bmi vf3
 ldy sltg,x
 beq vf1
 lda wpgt,y
 beq vf2
 sty gpg
 lda slth,x
 ldy #$90
 jsr pgdma
 ldy sltg,x
vf2: lda #0
 sta pgt,y
 sta wpgt,y
 sta sltg,x
 beq vf1
vf3: lda #0
 sta gpg
 lda #>gzp
 ldy #$90
 jsr pgdma
 inc gpg
 lda #>gst
 ldy #$90
 jmp pgdma
vload: ldx #0                 ; anderer Gast: Bank steht in gimg
 txa
: sta pgt,x
 sta wpgt,x
 inx
 bne :-
 ldx #63
: sta sltg,x
 dex
 bpl :-
 sta gpg
 sta clk
 lda #>gzp
 sta pgt
 sta wpgt
 ldy #$91
 jsr pgdma
 inc gpg
 lda #>gst
 sta pgt+1
 sta wpgt+1
 ldy #$91
 jmp pgdma
.segment "DATA"
vbad: .res 1
cia: .res 2
