; ============================================================ Die Stadt lebt: 64 Leute, 8640 Ticks zu 10 Sekunden
rnd: lda sd+1                ; 16-Bit-Xorshift
 lsr
 lda sd
 ror
 eor sd+1
 sta sd+1
 ror
 eor sd
 sta sd
 eor sd+1
 sta sd+1
 rts
rndm: sta tmp                ; A = Zufall 0..A-1 (X,Y bleiben)
 jsr rnd
 sta tmp+1
 lda #0
 .repeat 8
 lsr tmp+1
 bcc :+
 clc
 adc tmp
: ror
 .endrepeat
 rts
siminit: lda casen
 eor #$5a
 sta sd
 lda casen+1
 eor #$c3
 sta sd+1
 ora sd
 bne :+
 inc sd
: ldx #20
: jsr rnd
 dex
 bne :-
 lda #0
 tax
: sta S0,x
 sta S0+256,x
 sta occ,x
 inx
 bne :-
 sta nev
 sta ntalk
 sta ntalk+1
 sta nquar
 sta nquar+1
 sta killt
 sta killt+1
 sta foundt
 sta foundt+1
 sta qlt
 sta qlt+1
 sta t
 sta t+1
 lda #255
 sta MM
 sta VV
 sta FI
 sta RR
 sta qlp
 ldx #63
: lda #255
 sta S_TA,x
 sta grd,x
 sta part,x
 sta ait,x
 txa
 sta perm,x
 sta perm2,x
 lda #0
 sta mov,x
 sta tn,x
 sta ord,x
 sta ang,x
 sta utl,x
 sta uth,x
 dex
 bpl :-
 LDW p1,perm
 jsr shuf
 LDW p1,perm2
 jsr shuf
 ldx #63                     ; Beruf, Beduerfnisse, Freund
: ldy perm,x
 lda jobseq,y
 sta job,x
 jsr rnd
 and #63
 sta hun,x
 jsr rnd
 and #63
 sta frnd,x
 jsr rnd
 sta S_MO,x
 dex
 bpl :-
; Paare: perm2 der Reihe nach, Wohnung = Nummer/4; die ersten 22 Paare sind verheiratet
 ldx #0
si3: stx i
 txa
 lsr
 lsr
 tay
 lda homes,y
 ldy perm2,x
 sta home,y
 cpx #44
 bcs :+
 txa
 eor #1
 tax
 lda perm2,x
 sta part,y
: ldx i
 inx
 cpx #64
 bne si3
; Groll: 28 Versuche
 lda #28
 sta cnt
si4: jsr rnd
 and #63
 tax
 lda grd,x
 cmp #255
 bne si5
 lda #5
 jsr rndm
 clc
 adc #1
 sta n
 cmp #2                      ; Eifersucht nur mit Partner
 bne :+
 lda part,x
 bpl :+
 lda #1
 sta n
: jsr rnd
 and #63
 sta j
 cpx j
 beq si5
 cmp part,x
 beq si5
 sta grd,x
 lda n
 sta rea,x
 jsr rnd
 and #15
 ora #1
 sta ang,x
si5: dec cnt
 bne si4
; alle liegen im Bett
 ldx #63
: stx pp
 lda home,x
 jsr setplace
 lda txl,x
 sta S_XL,x
 lda txh,x
 sta S_XH,x
 lda ty,x
 sta S_Y,x
 lda tpl,x
 sta S_PL,x
 lda #3
 sta S_AC,x
 sta bact,x
 jsr wake
 dex
 bpl :-
; Tatwaffe und zwei Unschuldige, die sie auch in der Hand hatten
 lda #6
 jsr rndm
 clc
 adc #1
 sta weap
 jsr rnd
 and #63
 sta K1
: jsr rnd
 and #63
 cmp K1
 beq :-
 sta K2
 LDW evt,3600
 ldy K1
 jsr kleih
 LDW evt,4600
 ldy K2
kleih: sty pp                ; holt sich die Waffe und bringt sie eine Stunde spaeter weg
 jsr rnd
 clc
 adc evt
 sta evt
 bcc :+
 inc evt+1
: ADDI evu,evt,700
 ldx weap
 lda wpl,x
 tay
 lda weap
 ldx pp
 jsr addev
 lda pp
 cmp K1
 bne :+
 MOVW wtk,evt
: ADDI evt,evt,700
 ADDI evu,evt,400
 ldx pp
 ldy home,x
 lda #0
; Ereignis: ab evt geht X nach Y, nimmt dort A, bleibt bis evu
addev: sty tmp
 ldy nev
 sta evi,y
 txa
 sta evp,y
 lda tmp
 sta evpl,y
 lda evt
 sta evtl,y
 lda evt+1
 sta evth,y
 lda evu
 sta evul,y
 lda evu+1
 sta evuh,y
 inc nev
 rts
wake: jsr rnd                ; aufstehen 5:40 .. 7:05
 clc
 adc #<2040
 sta utl,x
 lda #>2040
 adc #0
 sta uth,x
 jsr rnd
 bmi :+
 inc uth,x
: rts
shuf: ldy #63
: tya
 clc
 adc #1
 jsr rndm
 sty tmp+2
 sta tmp+3
 lda (p1),y
 pha
 ldy tmp+3
 lda (p1),y
 ldy tmp+2
 sta (p1),y
 pla
 ldy tmp+3
 sta (p1),y
 ldy tmp+2
 dey
 bne :-
 rts
; ------------------------------------------------------------ Person X geht nach Ort A (kein Platz: auf die Strasse davor)
setplace: jsr freeslot
sp0: sta tpl,x
 cmp #48
 bcs spst
 tay
 lda occ,y                   ; freier Platz?
 sta tmp
 stx tmp+1
 ldx #5
: lda tmp
 and bit8,x
 beq :+
 dex
 bpl :-
 ldx tmp+1                   ; voll
 lda #255
 sta slot,x
 lda ord,x
 bne spf
 lda plb,y
 ora #48
 sta tpl,x
 jmp spst
spf: txa                     ; bestellte Leute draengeln sich dazu
 and #3
 tax
 bpl sp2
: lda occ,y
 ora bit8,x
 sta occ,y
 txa
 ldx tmp+1
 sta slot,x
 tax
sp2: lda xslot,x
 ldx tmp+1
 clc
 adc plo,y
 sta tmp
 lda #0
 rol
 sta tmp+1
 lda ply,y
 sta ty,x
 lda plb,y
 sta tb,x
 tay
 lda tmp
 clc
 adc bxl,y
 sta txl,x
 lda tmp+1
 adc bxh,y
 sta txh,x
 rts
spst: and #7
 sta tb,x
 lda #255
 sta slot,x
 lda #211
 sta ty,x
 lda #35
 jsr rndm
 asl
 asl
 asl
 php
 ldy tb,x
 clc
 adc bxl,y
 sta txl,x
 lda #0
 adc bxh,y
 sta txh,x
 plp
 bcc :+
 inc txh,x
: lda ord,x                  ; bestellt: genau vor die Tuer
 beq :+
 lda bxl,y
 clc
 adc #148
 sta txl,x
 lda bxh,y
 adc #0
 sta txh,x
: rts
freeslot: pha
 lda slot,x
 cmp #6
 bcs :+
 tay
 lda bit8,y
 eor #255
 ldy tpl,x
 and occ,y
 sta occ,y
: lda #255
 sta slot,x
 pla
 rts
bit8: .byte 1,2,4,8,16,32,64,128
; ------------------------------------------------------------ Schrittweise zum Ziel (Person X)
step: jsr xidx
 lda xbld,y
 sta tmp                     ; Haus, in dem X gerade ist
 lda S_Y,x
 cmp #211
 bne inhouse
 lda ty,x                    ; auf der Strasse
 cmp #211
 beq fin
 lda tmp
 cmp tb,x
 bne :+
 tay
 jsr atst
 beq vert
: ldy tb,x
 jmp tost
inhouse: lda tmp
 cmp tb,x
 bne ih2
 lda S_Y,x
 cmp ty,x
 beq fin
ih2: ldy tmp
 jsr atst
 beq vert2
tost: lda bxl,y              ; zum Treppenhaus von Haus Y
 clc
 adc #148
 sta g
 lda bxh,y
 adc #0
 sta g+1
 jmp walkx
fin: lda txl,x
 sta g
 lda txh,x
 sta g+1
 cmp S_XH,x
 bne walkx
 lda g
 cmp S_XL,x
 bne walkx
 jmp arrive
vert2: lda tmp               ; Treppe: im eigenen Haus zum Stockwerk, sonst hinaus
 cmp tb,x
 beq vert
 lda #211
 bne vgo
vert: lda ty,x
vgo: sta tmp+1
 sec
 sbc S_Y,x
 bcc vup
 cmp #8
 bcc :+
 lda #8
: clc
 adc S_Y,x
 sta S_Y,x
 bne vend
vup: eor #255
 adc #1
 cmp #8
 bcc :+
 lda #8
: sta tmp+1
 lda S_Y,x
 sec
 sbc tmp+1
 sta S_Y,x
vend: lda #56
 sta S_PL,x
 rts
atst: lda bxl,y              ; Z: X steht genau im Treppenhaus von Y
 clc
 adc #148
 php
 cmp S_XL,x
 bne :+
 plp
 lda bxh,y
 adc #0
 cmp S_XH,x
 rts
: plp
 lda #1
 rts
walkx: lda g
 sec
 sbc S_XL,x
 sta tmp+1
 lda g+1
 sbc S_XH,x
 bcc wleft
 bne w8
 lda tmp+1
 cmp #8
 bcc :+
w8: lda #8
: clc
 adc S_XL,x
 sta S_XL,x
 bcc wdone
 inc S_XH,x
 bne wdone
wleft: cmp #255
 bne wm8
 lda tmp+1
 cmp #<(-8)
 bcs :+
wm8: lda #<(-8)
: clc
 adc S_XL,x
 sta S_XL,x
 bcs wdone
 dec S_XH,x
wdone: jsr xidx              ; Ort unterwegs
 lda S_Y,x
 cmp #211
 bne :+
 lda xbld,y
 ora #48
 sta S_PL,x
 rts
: lda xsid,y
 cmp #2
 bne :+
 lda #56
 sta S_PL,x
 rts
: sta tmp
 lda S_Y,x
 cmp #107
 lda #0
 bcc :+
 lda S_Y,x
 cmp #147
 lda #2
 bcc :+
 lda #4
: ora tmp
 sta tmp
 lda xbld,y
 asl
 sta tmp+1
 asl
 adc tmp+1
 adc tmp
 sta S_PL,x
 rts
xidx: lda S_XH,x             ; Y = x/32
 asl
 asl
 asl
 sta tmp+3
 lda S_XL,x
 lsr
 lsr
 lsr
 lsr
 lsr
 ora tmp+3
 tay
 rts
arrive: lda #0
 sta mov,x
 lda tpl,x
 sta S_PL,x
 lda gact,x
 sta S_AC,x
 sta bact,x
 lda ait,x
 cmp #255
 beq :+
 sta S_IT,x
: lda ord,x
 bne arord
 lda uth,x                   ; $ff = liegen bleiben
 cmp #255
 beq :+
 lda t
 clc
 adc dur,x
 sta utl,x
 lda t+1
 adc #0
 sta uth,x
: rts
arord: lda tpl,x             ; am Tatort angekommen? (Die Waffe kann aus demselben Raum stammen: erst ab T0 zaehlt es)
 cmp RR
 bne arr9
 CPW t,T0
 bcc arr9
 cpx MM
 beq kill
 cpx FI
 bne arr9
 lda killt+1
 beq arr9
 lda foundt
 ora foundt+1
 bne arr9
 MOVW foundt,t
arr9: rts
kill: lda killt              ; der Augenblick, den niemand sieht
 ora killt+1
 bne arr9
 MOVW killt,t
 lda #0
 sta S_IT,x
 stx tmp+2
 ldx VV
 jsr quiet
 lda #10
 sta S_AC,x
 sta bact,x
 lda #0
 sta mov,x
 lda #255
 sta utl,x
 sta uth,x
 ADDI evt,t,12
 LDW evu,$ffff
 ldx tmp+2
 ldy home,x
 lda #0
 jsr addev
 ldx tmp+2
 rts
quiet: lda tn,x              ; Gespraech beenden, auch beim anderen
 beq :+
 ldy S_TA,x
 lda #1
 sta tn,y
 lda #0
 sta tn,x
 lda #255
 sta S_TA,x
 lda bact,x
 sta S_AC,x
: rts
; ------------------------------------------------------------ Was tut X als Naechstes?
decide: lda S_AC,x
 cmp #10
 beq arr9
 lda #0
 sta ord,x
 lda #255
 sta ait,x
 lda hr
 cmp #22
 bcs dsleep
 cmp #5
 bcs dawake
dsleep: lda #0
 sta ait,x
 lda #3
 sta gact,x
 lda home,x
 jsr go
 lda hr
 cmp #22
 bcc :+
 lda #255
 sta uth,x
: rts
dawake: lda hun,x
 cmp #110
 bcc dwork
 lda #0
 sta hun,x
 jsr rnd
 and #7
 tay
 lda eatpl,y
 bne :+
 lda home,x
: sta tmp+2
 lda eatit,y
 sta ait,x
 lda #4
 sta gact,x
 jsr rnd
 and #127
 clc
 adc #90
 sta dur,x
 lda S_MO,x                  ; Essen kostet
 sec
 sbc #7
 bcs :+
 lda #0
: sta S_MO,x
 lda tmp+2
 jmp go
dwork: ldy job,x
 lda hr
 cmp jobs0,y
 bcc dleis
 cmp jobs1,y
 bcs dleis
 lda wkact,y
 sta gact,x
 jsr rnd
 ora #127
 sta dur,x
 lda jobpl,y
 sta tmp+2
 ldy #6                      ; Werkzeug vom Arbeitsplatz, nie die Tatwaffe
: cmp wpl,y
 beq :+
 dey
 bne :-
 beq dw2
: cpy weap
 beq dw2
 tya
 sta ait,x
dw2: lda S_MO,x
 clc
 adc #9
 bcs :+
 sta S_MO,x
: lda tmp+2
 jmp go
dleis: jsr rnd
 pha
 and #7
 sta tmp+2
 pla
 lsr
 lsr
 lsr
 and #15
 tay
 lda leis,y
 ldy tmp+2
 cpy #4
 bcc dl2
 bne :+
 lda home,x
 jmp dl2
: cpy #5
 bne :+
 ldy frnd,x
 lda home,y
 jmp dl2
: jsr rnd
 and #7
 ora #48
dl2: sta tmp+2
 tay
 lda plact,y
 sta gact,x
 jsr rnd
 and #127
 adc #60
 sta dur,x
 lda #0
 sta ait,x
 jsr rnd
 cmp #90
 bcs :+
 and #7
 adc #8
 sta ait,x
: lda tmp+2
go: jsr setplace
 lda #1
 sta mov,x
 sta S_AC,x
 sta bact,x
 rts
eatpl: .byte 0,0,0,PL_BAECK,PL_BAECK,PL_KNEIPE,PL_METZ,PL_KNEIPE
eatit: .byte 0,0,0,7,7,13,12,0
; ------------------------------------------------------------ ein Tick
simtick: ldx nev
 beq st1
st0: dex
 lda evtl,x
 cmp t
 bne :+
 lda evth,x
 cmp t+1
 bne :+
 jsr doev
: cpx #0
 bne st0
st1: lda t
 cmp #<5940
 bne :+
 lda t+1
 cmp #>5940
 bne :+
 jsr director
: lda #12
 sta cnt
: jsr trytalk
 dec cnt
 bne :-
 ldx #63
st2: lda mov,x
 beq :+
 jsr step
 jmp st4
: lda tn,x
 beq st3
 dec tn,x
 bne st4
 lda #255
 sta S_TA,x
 lda bact,x
 sta S_AC,x
 jmp st4
st3: lda t
 cmp utl,x
 lda t+1
 sbc uth,x
 bcc st4
 jsr decide
st4: txa
 eor t
 and #15
 bne :+
 inc hun,x
: dex
 bpl st2
 lda #<S0                    ; Satz aufs Band
 sta $df02
 lda #>S0
 sta $df03
 lda #0
 sta $df04
 sta $df07
 sta $df09
 sta $df0a
 lda t                       ; Tick*512
 asl
 sta $df05
 lda t+1
 rol
 sta $df06
 lda #2
 sta $df08
 lda #$90
 sta $df01
 inc t
 bne :+
 inc t+1
: rts
doev: stx tmp+2
 lda evp,x
 sta pp
 ldy evpl,x
 lda evi,x
 pha
 lda evul,x
 pha
 lda evuh,x
 ldx pp
 sta uth,x
 pla
 sta utl,x
 pla
 sta ait,x
 lda S_AC,x                  ; Tote gehen nirgends hin
 cmp #10
 beq dv9
 tya
 pha
 jsr quiet
 lda #1
 sta ord,x
 lda #12
 sta gact,x
 cpx FI
 bne :+
 lda #11
 sta gact,x
: pla
 cmp tpl,x
 bne :+
 ldy mov,x                   ; schon da
 bne :+
 lda ait,x
 cmp #255
 beq dv9
 sta S_IT,x
 jmp dv9
: jsr go
dv9: ldx tmp+2
 rts
; ein Gespraech versuchen
trytalk: jsr rnd
 and #63
 tax
 jsr canting
 jne tt9
 jsr rnd
 and #3
 beq :+
 cmp #1
 beq :++
 cmp #2
 beq :+++
 bne ttr
: lda grd,x
 jmp tt1
: lda part,x
 jmp tt1
: lda frnd,x
tt1: bpl tt2
ttr: jsr rnd
 and #63
tt2: sta j
 cpx j
 beq tt9
 lda S_PL,x
 stx i
 ldx j
 cmp S_PL,x
 bne tt9
 jsr canting
 bne tt9
 ldy i                       ; X und Y reden
 lda j
 sta S_TA,y
 tya
 sta S_TA,x
 jsr rnd
 and #31
 adc #14
 sta tn,x
 sta tn,y
 inc ntalk
 bne :+
 inc ntalk+1
: lda #5
 sta tmp+2
 tya
 cmp grd,x
 bne :+
 jsr zoff
: ldx i
 lda j
 cmp grd,x
 bne :+
 jsr zoff
: ldx i
 ldy j
 lda tmp+2
 sta S_AC,x
 sta S_AC,y
tt9: rts
zoff: lda ang,x
 clc
 adc #9
 bcs :+
 sta ang,x
: inc nquar
 bne :+
 inc nquar+1
: lda #6
 sta tmp+2
 rts
canting: lda mov,x           ; Z: X hat Zeit zum Reden
 ora tn,x
 bne :+
 lda S_PL,x
 cmp #56
 beq cn1
 lda S_AC,x
 cmp #3
 beq cn1
 cmp #10
 beq cn1
 cmp #11
 beq cn1
 lda #0
: rts
cn1: lda #1
 rts
; ------------------------------------------------------------ 16:30: wer hasst wen genug?
pickp: jsr rnd               ; jemand, der noch keine Rolle hat
 and #63
 tax
 cmp MM
 beq pickp
 cmp VV
 beq pickp
 cmp K1
 beq pickp
 cmp K2
 beq pickp
 cmp D1
 beq pickp
 cmp D2
 beq pickp
 cmp D3
 beq pickp
 cmp FI
 beq pickp
 cmp N1
 beq pickp
 rts
director: lda #255
 sta D1
 sta D2
 sta D3
 sta FI
 sta N1
 sta MM
 sta VV
 lda #0
 sta n
 ldx #63                     ; groesster Zorn, aber keiner der beiden Ausleiher
dr1: ldy grd,x
 bmi dr2
 cpx K1
 beq dr2
 cpx K2
 beq dr2
 cpy K1
 beq dr2
 cpy K2
 beq dr2
 lda ang,x
 cmp n
 bcc dr2
 sta n
 stx MM
 sty VV
dr2: dex
 bpl dr1
 lda MM
 bpl :+
 jsr pickp                   ; niemand zornig: alter Streit
 stx MM
 jsr pickp
 stx VV
 ldx MM
 lda VV
 sta grd,x
 lda #5
 sta rea,x
: ldx #63                    ; noch jemand mit Motiv?
: lda grd,x
 cmp VV
 bne :+
 cpx MM
 beq :+
 cpx K1
 beq :+
 cpx K2
 beq :+
 stx N1
: dex
 bpl :--
 lda N1
 bpl :+
 jsr pickp
 stx N1
: jsr pickp
 stx D1
 jsr pickp
 stx D2
 jsr pickp
 stx D3
 jsr pickp
 stx FI
 lda #16
 jsr rndm
 tay
 lda lonely,y
 sta RR
 tay
 lda plb,y
 sta BB
 lda #120                    ; dunkel ab 19:30 .. 21:28
 jsr rndm
 sta tmp
 ldx #0
 stx tmp+1
 asl
 rol tmp+1
 clc
 adc tmp
 bcc :+
 inc tmp+1
: asl
 rol tmp+1
 clc
 adc #<7020
 sta T0
 lda tmp+1
 adc #>7020
 sta T0+1
 ADDI T1,T0,120
 ADDI TC,T0,(-12)&$ffff
 ADDI evt,T0,(-900)&$ffff     ; der Taeter holt die Waffe
 ADDI evu,T0,(-420)&$ffff
 MOVW wtm,evt
 ldy weap
 lda wpl,y
 tay
 lda weap
 ldx MM
 jsr addev
 MOVW evt,evu                ; wartet vor dem Haus
 MOVW evu,T0
 lda BB
 ora #48
 tay
 lda #255
 ldx MM
 jsr addev
 MOVW evt,T0                 ; und geht hinein
 LDW evu,$ffff
 ldy RR
 ldx MM
 lda #255
 jsr addev
 ADDI evt,T0,(-410)&$ffff
 ldy RR
 ldx VV
 lda #255
 jsr addev
 ADDI evu,T0,130             ; drei andere sind auch im Haus
 LDW evt,0
 ADDI evt,T0,(-404)&$ffff
 lda RR
 sta q0
 ldx D1
 jsr dhaus
 ldx D2
 jsr dhaus
 ldx D3
 jsr dhaus
 lda #2                      ; und vier sind nachweislich woanders
 sta q1
 cmp BB
 bne :+
 lda #4
 sta q1
: ldx K1
 lda #PL_KNEIPE
 jsr weg
 ldx K2
 lda #PL_KUECHE
 jsr weg
 ldx N1
 lda #PL_KNEIPE
 jsr weg
 ADDI evu,T0,150
 ldx FI
 lda #PL_KNEIPE
 jsr weg
 MOVW evt,evu
 ADDI evu,evt,390
 ldy RR
 ldx FI
 lda #255
 jmp addev
weg: ldy q1                  ; Kneipe, oder wenn der Mord dort im Haus ist: Kirche
 cpy #2
 beq :+
 lda #PL_KIRCHE
: tay
 lda #0
 jmp addev
dhaus: stx pp                ; anderer Raum im selben Haus
dh1: lda #6
 jsr rndm
 sta tmp+2
 lda BB
 asl
 sta tmp+3
 asl
 adc tmp+3
 adc tmp+2
 cmp RR
 beq dh1
 cmp q0
 beq dh1
 sta q0
 tay
 ldx pp
 lda #0
 jmp addev
; ------------------------------------------------------------ Akte: acht Verdaechtige und was sie sagen
mkcase: MOVW mt,TC
 jsr ldtick
 lda casen                   ; Akte haengt nur an der Fallnummer, nicht am Tempo
 eor #$5a
 sta sd
 lda casen+1
 ora #$40                    ; nie 0
 sta sd+1
 ldx #7
: lda ACT8,x
 tay
 lda MM,y
 sta sus,x
 dex
 bpl :-
 ldx #7                      ; mischen
: txa
 clc
 adc #1
 jsr rndm
 tay
 lda sus,x
 pha
 lda sus,y
 sta sus,x
 pla
 sta sus,y
 dex
 bne :-
 ldx #7
mc1: ldy sus,x
 lda C0+192,y
 sta sst,x
 cpy MM                      ; vier luegen, nicht alle aus demselben Grund
 beq mclie
 cpy D1
 beq mclie
 cpy D2
 beq mclie
 cpy N1
 bne mc2
mclie: lda C0+192,y
 sta tmp+2
: lda #16
 jsr rndm
 tay
 lda leis,y
 cmp tmp+2
 beq :-
 sta tmp+3
 tay
 lda plb,y
 cmp BB
 beq :-
 lda tmp+3
 sta sst,x
mc2: dex
 bpl mc1
 rts
ACT8: .byte 0,2,3,4,5,6,<(K1-MM),<(K2-MM)
; ------------------------------------------------------------ Tick mt vom Band nach C0/C1
ldtick: lda #<C0
 sta $df02
 lda #>C0
 sta $df03
 lda #0
 sta $df04
 sta $df07
 sta $df09
 sta $df0a
 lda mt
 asl
 sta $df05
 lda mt+1
 rol
 sta $df06
 lda #4
 sta $df08
 lda #$91
 sta $df01
 rts
; ------------------------------------------------------------ der Tag rast vorbei
runday: lda #2
 jsr setmode
 jsr rdtext
rd1: ldx #0
: stx n
 jsr sethr
 jsr simtick
 ldx n
 inx
 lda k_frm                   ; so viele Ticks, wie in ein Bild passen
 cmp rdf
 beq :-
 jsr k_frame
 lda k_frm
 sta rdf
 jsr plandraw
 jsr rdnum
 jsr recsnd
 CPI16 t,NT
 bcc rd1
 jmp k_sidoff
rdf: .byte 0
sethr: lda t                 ; Stunde aus Tick, nur bei Wechsel rechnen
 sta tmp
 lda t+1
 sta tmp+1
 ldx #0
: lda tmp
 sec
 sbc #<360
 tay
 lda tmp+1
 sbc #>360
 bcc :+
 sta tmp+1
 sty tmp
 inx
 bne :-
: stx hr
 rts
