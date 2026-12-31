; ============================================================ Physik: Massenpunkte, Federn, Muskeln (Verlet, Festkomma 8.8)
; Ein Wesen = 80 Byte in der Zeropage + 128 Byte in sab. Mehrere Wesen liegen in sims (je 208 Byte) und werden ein- und ausgelagert.
GRAV = 40
STEPS = 500                   ; Bilder je Lauf (10 s)
ZPN = 80
SH2 = $8600                   ; |hi|*4, begrenzt
LO6 = $8700                   ; lo/64
.segment "ZEROPAGE"
xl: .res 8
xh: .res 8
yl: .res 8
yh: .res 8
oxl: .res 8
oxh: .res 8
oyl: .res 8
oyh: .res 8
sbase: .res 2                 ; Welt in Schritten zu 32 Punkten
stl: .res 1                   ; Uhr der Muskeln
sth: .res 1
snm: .res 1
sns: .res 1
snmu: .res 1
sinc: .res 2
hitf: .res 1                  ; Aufprall seit dem letzten Lesen
sfr: .res 2                   ; Bilder seit dem Start
sst: .res 2                   ; Startsumme
.res 2
.assert * - xl = ZPN, error, "Zeropage-Block"
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
dxl: .res 1
dxh: .res 1
dyl: .res 1
dyh: .res 1
sgx: .res 1
sgy: .res 1
qx: .res 1
qy: .res 1
ks: .res 1
kk: .res 1
rh: .res 1
ip: .res 2
ip2: .res 2
m1: .res 2                    ; Zeiger auf die Produkttafeln
m2: .res 2
m3: .res 2
m4: .res 2
bp: .res 2                    ; Koerper (64 Byte)
gp: .res 2                    ; Genom (32 Byte)
.segment "LOWBSS"
sqa: .res 256                 ; Quadrate
sqb: .res 256
KLL: .res 256                 ; Sollaenge -> Logarithmus
KLH: .res 256
KP: .res 256                  ; K fuer zu lange Federn
KN: .res 256                  ; K fuer zu kurze
.segment "DATA"
sab:
sa: .res 16
sb: .res 16
sL: .res 16
mlo: .res 8
mra: .res 8
mph: .res 8
msh: .res 8
mss: .res 8
sLl: .res 16
sLh: .res 16
sab2: .res 8
.assert * - sab = 128, error, "sab"
sims = wave+$400               ; ueberlagert die Tafeln, die beim Start umgezogen sind
.segment "CODE"
; Produkttafeln: f(x)=x*x/32 fuer 0-511 und g(x)=(x-255)^2/32, Ergebnis = Produkt/8
MT1 = $8800
MT2 = $8A00
MT3 = $8C00
MT4 = $8E00
mktabs: lda #0
 sta t0                       ; x*x fortlaufend (24 Bit)
 sta t1
 sta t2
 sta ip                       ; x
 sta ip+1
mk1: lda ip+1                 ; Quadrate 0-255
 bne :+
 ldx ip
 lda t0
 sta sqa,x
 lda t1
 sta sqb,x
: lda t2                      ; x*x >> 5
 sta t3
 lda t1
 sta qx
 lda t0
 ldx #5
: lsr t3
 ror qx
 ror
 dex
 bne :-
 tay
 lda ip+1
 clc
 adc #>MT1
 sta mk2+2
 adc #2
 sta mk3+2
 ldx ip
 tya
mk2: sta MT1,x
 lda qx
mk3: sta MT2,x
 lda ip                       ; x*x += 2x+1
 asl
 sta qy
 lda ip+1
 rol
 sta t3
 sec
 lda qy
 adc t0
 sta t0
 lda t3
 adc t1
 sta t1
 bcc :+
 inc t2
: inc ip
 bne mk1
 inc ip+1
 lda ip+1
 cmp #2
 bne mk1
 ldx #0
mk6: txa                      ; |dx| in Viertelpunkten ohne Schieben
 bpl :+
 eor #255
: cmp #64
 bcc :+
 lda #255
 bne :++
: asl
 asl
: sta SH2,x
 txa
 asl
 rol
 rol
 and #3
 sta LO6,x
 inx
 bne mk6
 ldx #0                       ; g(x) = f(|x-255|)
mk4: txa
 eor #255
 tay
 lda MT1,y
 sta MT3,x
 lda MT2,y
 sta MT4,x
 lda MT1+1,x
 sta MT3+256,x
 lda MT2+1,x
 sta MT4+256,x
 inx
 bne mk4
 lda #>MT1
 sta m1+1
 lda #>MT2
 sta m2+1
 lda #>MT3
 sta m3+1
 lda #>MT4
 sta m4+1
 rts
.macro MULSET                 ; A = erster Faktor
 sta m1
 sta m2
 eor #255
 sta m3
 sta m4
.endmacro
.macro MUL lo                 ; Y = zweiter Faktor -> A:lo = Produkt/8
 sec
 lda (m1),y
 sbc (m3),y
 sta lo
 lda (m2),y
 sbc (m4),y
.endmacro
.macro MUL256 lo              ; -> A = Produkt/256
 MUL lo
 asl lo
 rol
 asl lo
 rol
 asl lo
 rol
.endmacro
; ------------------------------------------------------------ ein Bild
step: inc sfr
 bne :+
 inc sfr+1
: ldx snm
 dex
sm1: sec
 lda xl,x
 sbc oxl,x
 sta t0
 lda xh,x
 sbc oxh,x
 bmi :+
 cmp #3                       ; Tempo begrenzen: damit kann nichts explodieren
 bcc sm2
 lda #255
 sta t0
 lda #2
 bne sm2
: cmp #$fd
 bcs sm2
 lda #0
 sta t0
 lda #$fd
sm2: sta t1                   ; Luftwiderstand v -= v/64
 sta t2
 lda t0
 asl
 rol t2
 asl
 rol t2
 ldy #0
 lda t2
 bpl :+
 dey
: sty t3
 sec
 lda t0
 sbc t2
 sta t0
 lda t1
 sbc t3
 tay
 lda xh,x
 sta oxh,x
 lda xl,x
 sta oxl,x
 clc
 adc t0
 sta xl,x
 tya
 adc xh,x
 sta xh,x
 sec
 lda yl,x
 sbc oyl,x
 sta t0
 lda yh,x
 sbc oyh,x
 bmi :+
 cmp #3
 bcc sm3
 lda #255
 sta t0
 lda #2
 bne sm3
: cmp #$fd
 bcs sm3
 lda #0
 sta t0
 lda #$fd
sm3: tay
 sec                          ; Schwerkraft
 lda t0
 sbc #GRAV
 sta t0
 bcs :+
 dey
: lda yh,x
 sta oyh,x
 lda yl,x
 sta oyl,x
 clc
 adc t0
 sta yl,x
 tya
 adc yh,x
 sta yh,x
 dex
 jpl sm1
; ---- Muskeln
 clc
 lda stl
 adc sinc
 sta stl
 lda sth
 adc sinc+1
 sta sth
 lda sfr                      ; Sollaengen nur jedes zweite Bild
 lsr
 bcc smx
 ldx snmu
 beq smx
 dex
sm4: lda #>wave
 clc
 adc msh,x
 sta ip+1
 lda #<wave
 sta ip
 lda sth
 clc
 adc mph,x
 tay
 lda (ip),y
 MULSET
 ldy mra,x
 MUL256 t0
 clc
 adc mlo,x
 ldy mss,x
 sta sL,y
 stx t0
 tax
 lda KLL,x                    ; Sollaenge im Logarithmus
 sta sLl,y
 lda KLH,x
 sta sLh,y
 ldx t0
 dex
 bpl sm4
smx: jsr springs
; ---- Boden
 ldx snm
 dex
sg1: lda yh,x
 bpl sg9
 sec
 lda #0
 sbc yl,x
 sta t0
 lda #0
 sbc yh,x
 sta t1
 bne sgh
 lda t0
 cmp #96
 bcc :+
sgh: inc hitf
: lda #0
 sta yl,x
 sta yh,x
 sec
 lda xl,x
 sbc oxl,x
 sta t2
 lda xh,x
 sbc oxh,x
 sta t3
 bmi sg3
 lda t0                       ; |dx| <= Druck: haftet
 cmp t2
 lda t1
 sbc t3
 bcs sg2
 sec
 lda xl,x
 sbc t0
 sta xl,x
 lda xh,x
 sbc t1
 sta xh,x
 jmp sg9
sg3: clc
 lda t0
 adc t2
 lda t1
 adc t3
 bpl sg2
 clc
 lda xl,x
 adc t0
 sta xl,x
 lda xh,x
 adc t1
 sta xh,x
 jmp sg9
sg2: lda oxl,x
 sta xl,x
 lda oxh,x
 sta xh,x
sg9: dex
 bpl sg1
; ---- Nullpunkt nachziehen
 lda xh
 bmi sb2
 cmp #$20
 bcc sb9
 ldx snm
 dex
: lda xh,x
 sec
 sbc #$20
 sta xh,x
 lda oxh,x
 sec
 sbc #$20
 sta oxh,x
 dex
 bpl :-
 inc sbase
 bne sb9
 inc sbase+1
sb9: rts
sb2: cmp #$e0
 bcs sb9
 ldx snm
 dex
: lda xh,x
 clc
 adc #$20
 sta xh,x
 lda oxh,x
 clc
 adc #$20
 sta oxh,x
 dex
 bpl :-
 lda sbase
 bne :+
 dec sbase+1
: dec sbase
 rts
; ------------------------------------------------------------ Federn: jede zieht ihre zwei Punkte auf Sollabstand
springs: lda #0
 sta ks
 sta ip
 sta ip2
sp1: ldy ks
 ldx sa,y
 lda sb,y
 tay
 sec
 lda yl,y
 sbc yl,x
 sta dyl
 lda yh,y
 sbc yh,x
 sta sgy
 sec
 lda xl,y
 sbc xl,x
 sta dxl
 lda xh,y
 sbc xh,x
 sta sgx
 tax
 ldy dxl
 lda SH2,x
 ora LO6,y
 cpx #$80
 bcc :+
 eor #3
: sta qx
 ldx sgy
 ldy dyl
 lda SH2,x
 ora LO6,y
 cpx #$80
 bcc :+
 eor #3
: sta qy
 tay
 ldx qx
 clc
 lda sqa,x
 adc sqa,y
 sta t0
 lda sqb,x
 adc sqb,y
 bcc :+
 lda #$f0
 sta t0
 lda #255
: tay                         ; 1/Laenge
 lda t0                       ; K = 256*(1-Soll/Ist) aus dem Unterschied der Logarithmen
 lsr
 lsr
 lsr
 lsr
 ora #>LGL
 sta ip+1
 eor #(>LGL)^(>LGH)
 sta ip2+1
 ldx ks
 sec
 lda (ip),y
 sbc sLl,x
 sta t0
 lda (ip2),y
 sbc sLh,x
 bmi sp3
 bne :+
 ldx t0
 lda KP,x
 bne sp5
 jmp spn                      ; passt genau
: lda #100
sp5: MULSET                   ; zu lang: zusammen
 jmp sp4
sp3: cmp #$ff
 bne :+
 ldx t0
 lda KN,x
 bne sp2
 jmp spn
: lda #130
sp2: MULSET                   ; zu kurz: auseinander
 lda sgx
 eor #$80
 sta sgx
 lda sgy
 eor #$80
 sta sgy
sp4: ldy qx                   ; Korrektur = Abstand*K/512
 MUL t0
 sta t1
 ldy qy
 MUL t2
 sta t3
 ldy ks
 ldx sa,y
 lda sb,y
 tay
 lda sgx
 bmi sp6
 clc
 lda xl,x
 adc t0
 sta xl,x
 lda xh,x
 adc t1
 sta xh,x
 sec
 lda xl,y
 sbc t0
 sta xl,y
 lda xh,y
 sbc t1
 sta xh,y
 jmp sp7
sp6: sec
 lda xl,x
 sbc t0
 sta xl,x
 lda xh,x
 sbc t1
 sta xh,x
 clc
 lda xl,y
 adc t0
 sta xl,y
 lda xh,y
 adc t1
 sta xh,y
sp7: lda sgy
 bmi sp8
 clc
 lda yl,x
 adc t2
 sta yl,x
 lda yh,x
 adc t3
 sta yh,x
 sec
 lda yl,y
 sbc t2
 sta yl,y
 lda yh,y
 sbc t3
 sta yh,y
 jmp spn
sp8: sec
 lda yl,x
 sbc t2
 sta yl,x
 lda yh,x
 sbc t3
 sta yh,x
 clc
 lda yl,y
 adc t2
 sta yl,y
 lda yh,y
 adc t3
 sta yh,y
spn: inc ks
 lda ks
 cmp sns
 beq :+
 jmp sp1
: rts
; ------------------------------------------------------------ Wesen aus Koerper (bp) und Genom (gp) aufbauen
setup: ldx #ZPN-1
 lda #0
: sta xl,x
 dex
 bpl :-
 ldy #0
 lda (bp),y
 sta snm
 iny
 lda (bp),y
 sta sns
 ldx #0
se1: txa
 clc
 adc #2
 tay
 lda (bp),y
 sec
 sbc #32
 sta xh,x
 sta oxh,x
 clc                          ; Startsumme
 adc sst
 sta sst
 lda xh,x
 bpl :+
 lda #255
 bne :++
: lda #0
: adc sst+1
 sta sst+1
 txa
 clc
 adc #10
 tay
 lda (bp),y
 sta yh,x
 sta oyh,x
 inx
 cpx snm
 bne se1
 ldx #0
se2: txa
 clc
 adc #18
 tay
 lda (bp),y
 sta t0
 and #7
 sta sa,x
 lda t0
 lsr
 lsr
 lsr
 and #7
 sta sb,x
 tya
 clc
 adc #30
 tay
 lda (bp),y                   ; Laenge (von bodylen)
 sta sL,x
 sta t1
 tay
 lda KLL,y
 sta sLl,x
 lda KLH,y
 sta sLh,x
 bit t0
 bvc se4
 ldy snmu
 cpy #8
 bcs se4
 inc snmu
 txa
 sta mss,y
 iny                          ; Hub
 lda (gp),y
 lsr
 MULSET
 ldy t1
 MUL256 t3
 sta t2                       ; A
 ldy snmu
 dey
 lda t1
 sec
 sbc t2
 sta mlo,y
 eor #255                     ; 255-lo
 sta t3
 lda t2
 asl
 bcs :+
 cmp t3
 bcc :++
: lda t3
: sta mra,y
 tya
 clc
 adc #9
 tay
 lda (gp),y
 pha
 tya
 clc
 adc #8
 tay
 lda (gp),y
 and #3
 ldy snmu
 dey
 sta msh,y
 pla
 sta mph,y
se4: inx
 cpx sns
 jne se2
 ldy #0                       ; Tempo 512+6*g
 lda (gp),y
 sta t0
 sty t1
 asl
 rol t1
 clc
 adc t0
 bcc :+
 inc t1
: asl
 rol t1
 sta sinc
 lda t1
 clc
 adc #2
 sta sinc+1
 rts
; Laengen der Verbindungen in den Koerper bp eintragen (Byte 48-63): Wurzel aus 16*(dx*dx+dy*dy)
bodylen: ldy #1
 lda (bp),y
 sta t3
 lda #0
 sta ks
bl1: lda ks
 clc
 adc #18
 tay
 lda (bp),y
 sta t2
 and #7
 clc
 adc #2
 sta t0
 lda t2
 lsr
 lsr
 lsr
 and #7
 clc
 adc #2
 sta t1
 jsr bldif
 sta qx
 clc
 lda t0
 adc #8
 sta t0
 lda t1
 adc #8
 sta t1
 jsr bldif
 tay
 ldx qx
 clc
 lda sqa,x
 adc sqa,y
 sta t0
 lda sqb,x
 adc sqb,y
 sta t1
 lda #0
 rol
 sta t2
 ldx #0                       ; ungerade Zahlen abziehen
 lda #1
 sta dxl
 lda #0
 sta dxh
bl2: sec
 lda t0
 sbc dxl
 sta t0
 lda t1
 sbc dxh
 sta t1
 lda t2
 sbc #0
 sta t2
 bcc bl3
 inx
 beq bl4
 clc
 lda dxl
 adc #2
 sta dxl
 bcc bl2
 inc dxh
 bne bl2
bl4: dex
bl3: lda ks
 clc
 adc #48
 tay
 txa
 sta (bp),y
 inc ks
 lda ks
 cmp t3
 jne bl1
 rts
bldif: ldy t0
 lda (bp),y
 ldy t1
 sec
 sbc (bp),y
 bcs :+
 eor #255
 adc #1
: asl
 asl
 rts
; ------------------------------------------------------------ Weite des Laufs in Punkten -> t0/t1 (nie negativ)
score: jsr sdist
 lda t1
 bpl :+
 lda #0
 sta t0
 sta t1
: rts
sdist: lda sbase              ; Welt*32*Punktzahl
 sta t0
 lda sbase+1
 sta t1
 ldx #5
: asl t0
 rol t1
 dex
 bne :-
 lda #0
 sta t2
 sta t3
 ldx snm
: clc
 lda t2
 adc t0
 sta t2
 lda t3
 adc t1
 sta t3
 dex
 bne :-
 sec
 lda t2
 sbc sst
 sta t2
 lda t3
 sbc sst+1
 sta t3
 ldx snm
 dex
sc1: clc
 lda xh,x
 bmi :+
 adc t2
 sta t2
 bcc :++
 inc t3
 jmp :++
: adc t2
 sta t2
 bcs :+
 dec t3
: dex
 bpl sc1
 lda t3                       ; Betrag / Punktzahl
 sta sgx
 bpl :+
 sec
 lda #0
 sbc t2
 sta t2
 lda #0
 sbc t3
 sta t3
: lda t2
 sta t0
 lda t3
 sta t1
 lda #0
 ldx #16
: asl t0
 rol t1
 rol
 cmp snm
 bcc :+
 sbc snm
 inc t0
: dex
 bne :--
 lda sgx
 bpl :+
 sec
 lda #0
 sbc t0
 sta t0
 lda #0
 sbc t1
 sta t1
: rts
; ------------------------------------------------------------ Wesen A aus-/einlagern
simp: tax
 lda simlo,x
 sta ip
 lda simhi,x
 sta ip+1
 rts
simsave: jsr simp
 ldy #ZPN-1
: lda xl,y
 sta (ip),y
 dey
 bpl :-
 ldy #ZPN+119                 ; veraenderliche Muskellaengen (sL, sLl, sLh)
: lda sab-ZPN,y
 sta (ip),y
 dey
 cpy #ZPN+31
 bne :-
 rts
simnew: jsr simp              ; alles
 ldy #ZPN-1
: lda xl,y
 sta (ip),y
 dey
 bpl :-
 ldy #207
: lda sab-ZPN,y
 sta (ip),y
 dey
 cpy #ZPN-1
 bne :-
 rts
simload: jsr simp
 ldy #ZPN-1
: lda (ip),y
 sta xl,y
 dey
 bpl :-
 ldy #207
: lda (ip),y
 sta sab-ZPN,y
 dey
 cpy #ZPN-1
 bne :-
 rts
.segment "RODATA"
simlo: .repeat NSIM,i
 .byte <(sims+i*208)
 .endrepeat
simhi: .repeat NSIM,i
 .byte >(sims+i*208)
 .endrepeat
.segment "CODE"
