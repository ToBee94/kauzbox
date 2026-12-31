; Der Gesang: Sprachbild holen, Tonhoehe nach Betriebsart, zweite Stimme, Schwingung
.segment "LOWBSS"
phr: .res 1                  ; 0 AEIOU 1 KAUZBAU 2 Lied 3 Aufnahme
pm: .res 1                   ; Ton: 0 Original 1 gestimmt 2 Roboter 3 Klavier
zw: .res 1                   ; zweite Stimme: 0 keine 1 Terz 2 Quinte 3 Oktave tiefer 4 Chor
vib: .res 1
trans: .res 1                ; 12 = unveraendert
tempo: .res 1
playing: .res 1
touched: .res 1              ; schon bedient? sonst wandert die Vorfuehrung weiter
loopt: .res 1                ; Pause bis zur Wiederholung
fpos: .res 3                 ; Bruch, Bildnummer (2)
fend: .res 2
mkx: .res 1                  ; naechste Marke
sylx: .res 1                 ; Silbe hat sich geaendert
syl: .res 7
note: .res 2                 ; klingende Halbtoene fuer die Anzeige
keyn: .res 1
crot: .res 1                 ; Akkord vom Handy: Grundton 0-11, $ff = frei
ctyp: .res 1
scal: .res 12                ; 1 = Ton erlaubt
vph: .res 1
p1s: .res 2
sr1: .res 1
vlev: .res 1
vn: .res 2                   ; Bilder der Aufnahme
.segment "CODE"
phbl: .byte <ph0,<ph1,<ph2,<VOX
phbh: .byte >ph0,>ph1,>ph2,>VOX
phml: .byte <ph0m,<ph1m,<ph2m,<VMK
phmh: .byte >ph0m,>ph1m,>ph2m,>VMK
phnl: .byte <ph0n,<ph1n,<ph2n
phnh: .byte >ph0n,>ph1n,>ph2n
tmpl: .byte 128,192,0,64,128
tmph: .byte 0,0,1,1,1
phlen: ldx phr               ; Laenge -> fend
 cpx #3
 beq :+
 lda phnl,x
 sta fend
 lda phnh,x
 sta fend+1
 rts
: lda vn
 sta fend
 lda vn+1
 sta fend+1
 rts
; Text von vorn
start: jsr phlen
 lda #0
 sta fpos
 sta fpos+1
 sta fpos+2
 sta mkx
 sta syl
 sta loopt
 lda #1
 sta playing
 sta sylx
 lda phr
 cmp mapd
 beq :+
 jmp drawmap
: rts
mapd: .byte $ff              ; gezeichnete Landkarte
; Klavier: naechste Silbe auf Ton A
playkey: sta keyn
 inc touched
 jsr phlen
 lda phr
 cmp mapd
 beq :+
 jsr drawmap
: ldy mkx
 jsr mkptr
 lda (ptr),y
 iny
 and (ptr),y
 cmp #$ff
 bne :+
 ldy #0                      ; am Ende wieder vorn
 sty mkx
 iny
: lda (ptr),y
 sta fpos+2
 dey
 lda (ptr),y
 sta fpos+1
 lda #0
 sta fpos
 lda #1
 sta playing
 jsr mark
 rts
mkptr: ldx phr
 lda phml,x
 sta ptr
 lda phmh,x
 sta ptr+1
 rts
; Marke mkx erreicht? Dann Silbe zeigen und weiter. C = 1: erreicht
mark: jsr reach
 bcc mk9
 ldx #0
: iny
 lda (ptr),y
 sta syl,x
 inx
 cpx #6
 bne :-
 iny
 sty mkx
 inc sylx
 sec
mk9: rts
reach: jsr mkptr
 ldy mkx
 lda (ptr),y
 sta t0
 iny
 lda (ptr),y
 sta t1
 lda fpos+1
 cmp t0
 lda fpos+2
 sbc t1
 rts
; einmal je Bild
sing: lda playing
 bne sg1
 lda loopt                   ; still, vielleicht gleich noch einmal
 beq sg0
 dec loopt
 bne sg0
 lda touched
 bne :+
 inc phr                     ; Vorfuehrung: Vokale, Name, Lied
 lda phr
 cmp #3
 bcc :+
 lda #0
 sta phr
: jsr start
sg0: jmp stumm
sg1: lda fpos+1              ; Bildadresse
 sta ptr
 lda fpos+2
 asl ptr
 rol
 asl ptr
 rol
 asl ptr
 rol
 sta ptr+1
 ldx phr
 clc
 lda ptr
 adc phbl,x
 sta ptr
 lda ptr+1
 adc phbh,x
 sta ptr+1
 ldy #7
: lda (ptr),y
 sta cf,y
 dey
 bpl :-
 lda cf+7
 and #15
 sta vlev
 jsr pitch
 ldx #0
 jsr stimme
 jsr second
 ldx #1
 jsr stimme
 ldx tempo                   ; weiter
 clc
 lda fpos
 adc tmpl,x
 sta fpos
 lda fpos+1
 adc tmph,x
 sta fpos+1
 bcc :+
 inc fpos+2
: lda fpos+1
 cmp fend
 lda fpos+2
 sbc fend+1
 bcs sg8
 lda pm                      ; Klavier: am Ende der Silbe anhalten, die Marke gehoert der naechsten Taste
 cmp #3
 jne mark
 jsr reach
 bcc sg9
 lda #0
 sta playing
sg9: rts
sg8: lda #0
 sta playing
 lda pm
 cmp #3
 beq sg9
 lda #60
 sta loopt
 rts
; ---- Tonhoehe der ersten Stimme -> pz, p1s
pitch: lda vph
 clc
 adc #7
 sta vph
 lda cf+1
 bne :+
 sta note
 sta note+1
 rts
: lda cf
 sta pz
 clc
 lda cf+1
 adc trans
 sec
 sbc #12
 sta pz+1
 ldx pm
 beq pi1
 dex
 beq pi2
 dex
 beq pi3
 lda keyn
 bne pi4
pi3: lda trans               ; Roboter: ein Ton
 clc
 adc #48-12
 ldx crot
 bmi pi4
 jsr snap
 jmp pi4
pi1: lda crot                ; Original, ausser ein Akkord ist gewaehlt
 bmi pi5
pi2: lda pz                  ; auf den naechsten erlaubten Ton
 asl
 lda pz+1
 adc #0
 jsr snap
pi4: sta pz+1
 lda #0
 sta pz
pi5: lda pz
 sta p1s
 asl
 lda pz+1
 sta p1s+1
 adc #0
 sta sr1
 sta note
 lda vph
 jmp vibr
; Schwingung: A = Phase (0-255), addiert auf pz
vibr: ldx vib
 beq vb9
 lsr
 lsr
 tay
 cpx #2
 bne :+
 jsr :+
 jsr :+
: lda sine,y
 bmi vb1
 clc
 adc pz
 sta pz
 bcc vb9
 inc pz+1
 rts
vb1: clc
 adc pz
 sta pz
 bcs vb9
 dec pz+1
vb9: rts
; A = Halbton -> naechster erlaubter
snap: sta t0
 ldy #0
sn1: lda t0
 clc
 adc snof,y
 sta t1
 jsr mod12
 lda scal,x
 bne sn2
 iny
 cpy #13
 bne sn1
sn2: lda t1
 rts
snof: .byte 0,$ff,1,$fe,2,$fd,3,$fc,4,$fb,5,$fa,6
mod12: sec
: sbc #12
 bcs :-
 adc #12
 tax
 rts
; Akkord oder C-Dur -> scal
setscale: ldx #11
 lda crot
 bmi ss2
 lda #0
: sta scal,x
 dex
 bpl :-
 lda crot
 jsr ssadd
 ldx ctyp
 lda crot
 clc
 adc ch3,x
 jsr ssadd
 ldx ctyp
 lda crot
 clc
 adc ch5,x
 jsr ssadd
 ldx ctyp
 lda crot
 clc
 adc ch7,x
ssadd: jsr mod12
 lda #1
 sta scal,x
 rts
ss2: lda cdur,x
 sta scal,x
 dex
 bpl ss2
 rts
ch3: .byte 4,3,4,5           ; Dur, Moll, Dominantseptime, Quartvorhalt
ch5: .byte 7,7,7,7
ch7: .byte 0,0,10,0
cdur: .byte 1,0,1,0,1,1,0,1,0,1,0,1
; ---- zweite Stimme -> pz
terz: .byte 4,3,3,4,3,4,3,4,3,3,4,3
second: lda cf+1
 bne :+
 lda zw
 bne sc9
 sta cf+7                    ; keine zweite Stimme: auch kein Rauschen
sc9: rts
: ldx zw
 bne :+
 stx cf+7
 stx note+1
 rts
: lda p1s
 sta pz
 lda p1s+1
 sta pz+1
 dex
 beq sc1
 dex
 beq sc2
 dex
 beq sc3
 clc                         ; Chor: 14 Cent hoeher, Schwingung gegenlaeufig
 lda pz
 adc #36
 sta pz
 bcc :+
 inc pz+1
: lda sr1
 sta note+1
 lda vph
 eor #$80
 jmp vibr
sc3: lda #<(256-12)
 bne scadd
sc1: ldy #1
 lda crot
 bpl scch
 lda sr1
 jsr mod12
 lda terz,x
 bne scadd
sc2: ldy #2
 lda crot
 bpl scch
 lda sr1
 jsr mod12
 lda #7
 cpx #11
 bne scadd
 lda #6
 bne scadd
scch: lda sr1                ; Y Akkordtoene hoeher
 sta t0
: inc t0
 lda t0
 jsr mod12
 lda scal,x
 beq :-
 dey
 bne :-
 lda t0
 sec
 sbc sr1
scadd: pha
 clc
 adc pz+1
 sta pz+1
 pla
 clc
 adc sr1
 sta note+1
 lda vph
 adc #64
 jmp vibr
