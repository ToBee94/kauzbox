; Bewegung, Zusammenstoesse, Rechner-Idioten, die drei Spiele
.segment "CODE"
; ------------------------------------------------------------ Teilnehmer: Handys, Joystick, Rechner bis mindestens 8
roster: ldx #15
 lda #0
 sta nact
: ldy #0
 lda k_np,x
 beq :+
 ldy #1
 inc nact
: tya
 sta kind,x
 dex
 bpl :--
 lda nact
 beq ro1
 lda usedj
 beq ro3
ro1: ldx #15                 ; Joystick nimmt den letzten freien Platz (15 = Kauz)
: lda kind,x
 beq ro2
 dex
 bpl :-
 bmi ro3
ro2: lda #2
 sta kind,x
 inc nact
ro3: ldx #0
ro4: lda nact
 cmp bots                    ; allein geht nicht: einer vom C64 bleibt dann
 bcs ro9
: lda kind,x
 beq :+
 inx
 cpx #16
 bne :-
 rts
: lda #3
 sta kind,x
 inc nact
 bne ro4
ro9: rts
; alle auf den Startkreis: Platz k von nact
place: lda #0
 sta t0                      ; laufende Nummer *16/nact
 sta t1
 ldx #0
pl1: lda kind,x
 bne :+
 sta st,x
 jmp pl3
: lda t1                     ; Winkel = t1*16/nact
 sta m1
 lda #0
 sta t2
 lda t1
 asl
 asl
 asl
 asl
 sta t3
 lda #0
 bcc :+
 lda #1
: sta t4
: lda t3                     ; Teilen durch Abziehen
 sec
 sbc nact
 tay
 lda t4
 sbc #0
 bcc :+
 sta t4
 sty t3
 inc t2
 bne :-
: ldy t2
 lda RINGX,y
 sta xm,x
 lsr
 sta pxh,x
 lda #0
 ror
 sta pxl,x
 lda RINGY,y
 sta ym,x
 lsr
 sta pyh,x
 lda #0
 ror
 lsr pyh,x
 ror
 sta pyl,x
 lda #0
 sta vxl,x
 sta vxh,x
 sta vyl,x
 sta vyh,x
 sta jb,x
 sta jf,x
 sta dsh,x
 sta plc,x
 lda #1
 sta st,x
 lda #40
 sta rows_,x
 inc t1
pl3: inx
 cpx #16
 jne pl1
 ldx #15
: txa
 sta ord,x
 dex
 bpl :-
 lda nact
 sta aliv
 sta outn
 rts
; ------------------------------------------------------------ Eingaben -> jb/jf
input_: ldx #15
in_1: lda st,x
 cmp #1
 bne in_9
 lda kind,x
 cmp #1
 bne :+
 lda k_pj,x
 and #15
 sta jb,x
 lda k_pnew,x
 and #16
 sta jf,x
 jmp in_9
: cmp #2
 bne :+
 lda usedj                   ; unbenutzter Joystick: der Kauz spielt selbst
 beq :+
 lda k_joy
 and #15
 sta jb,x
 lda k_new
 and #16
 sta jf,x
 jmp in_9
: txa                        ; Rechner denkt alle 8 Bilder
 clc
 adc frm
 and #7
 bne :+
 stx zi
 lda #0
 sta jf,x
 jsr brain
 ldx zi
 jmp in_9
: lda #0
 sta jf,x
in_9: dex
 jpl in_1
 rts
; ------------------------------------------------------------ Bewegung
physics: lda dith
 clc
 adc #37
 and #63
 ldx fric
 cpx #5
 bcs :+
 and #15
: cpx #6
 bcs :+
 and #31
: sta dith
 ldx #15
ph1: lda st,x
 cmp #1
 jne ph9
 lda jb,x
 lsr
 bcc :+
 pha
 lda vyl,x
 sec
 sbc acc
 sta vyl,x
 lda vyh,x
 sbc #0
 sta vyh,x
 pla
: lsr
 bcc :+
 pha
 lda vyl,x
 clc
 adc acc
 sta vyl,x
 bcc *+5
 inc vyh,x
 pla
: lsr
 bcc :+
 pha
 lda vxl,x
 sec
 sbc acc
 sta vxl,x
 lda vxh,x
 sbc #0
 sta vxh,x
 pla
: lsr
 bcc :+
 lda vxl,x
 clc
 adc acc
 sta vxl,x
 bcc *+5
 inc vxh,x
: lda dsh,x
 beq :+
 dec dsh,x
 jmp ph3
: lda jf,x
 beq ph3
 lda jb,x                    ; Rempler
 beq ph3
 lda #50
 sta dsh,x
 lda #1
 sta ev1
 lda jb,x
 and #1
 beq :+
 lda vyl,x
 sec
 sbc #110
 sta vyl,x
 lda vyh,x
 sbc #0
 sta vyh,x
: lda jb,x
 and #2
 beq :+
 lda vyl,x
 clc
 adc #110
 sta vyl,x
 bcc :+
 inc vyh,x
: lda jb,x
 and #4
 beq :+
 lda vxl,x
 sec
 sbc #125
 sta vxl,x
 lda vxh,x
 sbc #0
 sta vxh,x
: lda jb,x
 and #8
 beq ph3
 lda vxl,x
 clc
 adc #125
 sta vxl,x
 bcc ph3
 inc vxh,x
ph3: lda vxl,x               ; Reibung v -= v/2^fric, mit Streuwert gerundet, sonst rutscht man ewig
 clc
 adc dith
 sta t0
 lda vxh,x
 adc #0
 ldy fric
: cmp #$80
 ror
 ror t0
 dey
 bne :-
 sta t1
 lda vxl,x
 sec
 sbc t0
 sta vxl,x
 lda vxh,x
 sbc t1
 sta vxh,x
 lda vyl,x
 clc
 adc dith
 sta t0
 lda vyh,x
 adc #0
 ldy fric
: cmp #$80
 ror
 ror t0
 dey
 bne :-
 sta t1
 lda vyl,x
 sec
 sbc t0
 sta vyl,x
 lda vyh,x
 sbc t1
 sta vyh,x
 lda pxl,x                   ; Ort
 clc
 adc vxl,x
 sta pxl,x
 lda pxh,x
 adc vxh,x
 sta pxh,x
 lda pyl,x
 clc
 adc vyl,x
 sta pyl,x
 lda pyh,x
 adc vyh,x
 sta pyh,x
ph9: dex
 jpl ph1
 rts
; Waende (je Spiel) und Umrechnung in Punkte
bounds: ldx #15
bo1: lda st,x
 cmp #1
 jne bo9
 lda pxh,x                   ; x in Doppelpunkten: p>>7, erlaubt wlx..wrx
 bmi bo2
 asl
 sta t0
 lda pxl,x
 rol
 rol
 and #1
 ora t0
 cmp wlx
 bcs :+
bo2: lda wlx
 jsr setx
 lda vxh,x
 bpl :++
 jsr negx
 jmp :++
: cmp wrx
 bcc :+
 lda wrx
 jsr setx
 lda vxh,x
 bmi :+
 jsr negx
: lda pxl,x
 asl
 lda pxh,x
 rol
 sta xm,x
 lda pyh,x
 bmi bo3
 cmp #64
 bcs bo4
 lda pyl,x
 asl
 sta t0
 lda pyh,x
 rol
 asl t0
 rol
 cmp wty
 bcs :+
bo3: lda wty
 jsr sety
 lda vyh,x
 bpl bo5
 jsr negy
 jmp bo5
: cmp wby
 bcc bo5
bo4: lda wby
 jsr sety
 lda vyh,x
 bmi bo5
 jsr negy
bo5: lda pyl,x
 asl
 sta t0
 lda pyh,x
 rol
 asl t0
 rol
 sta ym,x
bo9: dex
 jpl bo1
 rts
setx: lsr
 sta pxh,x
 lda #0
 ror
 sta pxl,x
 rts
sety: sta t0
 lda #0
 lsr t0
 ror
 lsr t0
 ror
 sta pyl,x
 lda t0
 sta pyh,x
 rts
negx: lda vxh,x              ; v = -v/2
 cmp #$80
 ror
 sta vxh,x
 ror vxl,x
 lda #0
 sec
 sbc vxl,x
 sta vxl,x
 lda #0
 sbc vxh,x
 sta vxh,x
 rts
negy: lda vyh,x
 cmp #$80
 ror
 sta vyh,x
 ror vyl,x
 lda #0
 sec
 sbc vyl,x
 sta vyl,x
 lda #0
 sbc vyh,x
 sta vyh,x
 rts
wlx: .byte 0
wrx: .byte 140
wty: .byte 8
wby: .byte 160
; ------------------------------------------------------------ Zusammenstoesse aller Paare
collide: ldx #15
co1: stx zi
 lda st,x
 cmp #1
 jne co9
 ldy zi
 dey
 jmi co9
co2: sty zj
 lda st,y
 cmp #1
 jne co8
 lda #0
 sta sgx
 sta sgy
 lda xm,x
 sec
 sbc xm,y
 bcs :+
 eor #$ff
 adc #1
 inc sgx
: sta adx
 cmp #17
 jcs co8
 lda ym,x
 sec
 sbc ym,y
 bcs :+
 eor #$ff
 adc #1
 inc sgy
: sta ady
 cmp #34
 jcs co8
 lda adx
 asl
 tax
 ldy ady
 lda SQL,x
 clc
 adc SQL,y
 sta t0
 lda SQH,x
 adc SQH,y
 cmp #>1156
 bcc hit
 jne co8
 lda t0
 cmp #<1156
 jcs co8
hit: lda ady                 ; Richtung j -> i
 lsr
 tay
 lda m20l,y
 clc
 adc adx
 sta p
 lda m20h,y
 adc #>TNX
 sta p+1
 lda p
 clc
 adc #<TNX
 sta p
 bcc :+
 inc p+1
: ldy #0
 lda (p),y
 sta nx
 lda p
 clc
 adc #<400
 sta p
 lda p+1
 adc #>400
 sta p+1
 lda (p),y
 sta ny
 ldx zi
 ldy zj
 lda nx                      ; auseinanderschieben
 sta imp
 lda #0
 sta imp+1
 lda sgx
 jsr shovex
 lda ny
 sta imp
 lda #0
 sta imp+1
 lda sgy
 jsr shovey
 lda vxl,x                   ; Geschwindigkeit laengs der Achse
 sec
 sbc vxl,y
 sta t0
 lda vxh,x
 sbc vxh,y
 jsr quart
 sta dvx
 lda vyl,x
 sec
 sbc vyl,y
 sta t0
 lda vyh,x
 sbc vyh,y
 jsr quart
 sta dvy
 lda dvx                     ; t2/t3 = |dvx|*nx mit Vorzeichen
 ldy nx
 ldx sgx
 jsr smul
 sta t3
 lda m1
 sta t2
 lda dvy
 ldy ny
 ldx sgy
 jsr smul
 tax
 lda m1
 clc
 adc t2
 sta t2
 txa
 adc t3
 sta t3
 ldx zi
 ldy zj
 lda t3
 bpl co7                     ; entfernen sich schon
 lda #0
 sec
 sbc t2
 sta t2
 lda #0
 sbc t3
 asl t2
 rol
 asl t2
 rol                         ; /64
 sta t4
 lsr
 lsr
 clc
 adc t4                      ; etwas Schwung dazu
 bcs :+
 adc #4
 bcc :++
: lda #250
: sta t4
 cmp #30
 bcc :+
 lda #2
 sta ev1
: sta m1                     ; Stoss = t4*n/16
 lda t4
 sta m1
 lda nx
 sta m2
 jsr mulh
 jsr sixt
 ldx zi
 ldy zj
 lda sgx
 jsr kickx
 lda t4
 sta m1
 lda ny
 sta m2
 jsr mulh
 jsr sixt
 ldx zi
 ldy zj
 lda sgy
 jsr kicky
co7: jsr touch
co8: ldx zi
 ldy zj
 dey
 jpl co2
co9: ldx zi
 dex
 jpl co1
 rts
dith: .byte 0
m20l: .repeat 20,i
 .byte <(i*20)
.endrepeat
m20h: .repeat 20,i
 .byte >(i*20)
.endrepeat
sixt: sta imp+1              ; A:m1 /16 -> imp
 lda m1
 lsr imp+1
 ror
 lsr imp+1
 ror
 lsr imp+1
 ror
 lsr imp+1
 ror
 sta imp
 rts
quart: cmp #$80              ; A:t0 /4, auf +-127 begrenzt
 ror
 ror t0
 cmp #$80
 ror
 ror t0
 cmp #0
 beq :+
 cmp #$ff
 beq :++
 cmp #$80
 lda #127
 bcc :+++
 lda #129
 rts
: lda t0
 bpl :++
 lda #127
 rts
: lda t0
 bmi :+
 lda #129
: rts
; A vorzeichenbehaftet mal Y (0-64), X=1 kehrt um -> A:m1
smul: stx t5
 cmp #0
 bpl :+
 eor #$ff
 clc
 adc #1
 inc t5
: sta m1
 sty m2
 jsr mulh
 sta m2
 lda t5
 lsr
 lda m2
 bcc :+
 lda #0
 sec
 sbc m1
 sta m1
 lda #0
 sbc m2
: rts
.macro PUSHER name,al,ah     ; A&1 = 0: i += imp, j -= imp; sonst umgekehrt
name: lsr
 bcs :+
 lda al,x
 clc
 adc imp
 sta al,x
 lda ah,x
 adc imp+1
 sta ah,x
 lda al,y
 sec
 sbc imp
 sta al,y
 lda ah,y
 sbc imp+1
 sta ah,y
 rts
: lda al,y
 clc
 adc imp
 sta al,y
 lda ah,y
 adc imp+1
 sta ah,y
 lda al,x
 sec
 sbc imp
 sta al,x
 lda ah,x
 sbc imp+1
 sta ah,x
 rts
.endmacro
PUSHER shovex,pxl,pxh
PUSHER shovey,pyl,pyh
PUSHER kickx,vxl,vxh
PUSHER kicky,vyl,vyh
; Beruehrung von zi und zj: Bombe weitergeben
touch: lda game
 cmp #1
 beq :+
 rts
: ldx #2
to1: lda bim,x
 bne to9
 lda bh,x
 bmi to9
 cmp zi
 bne :+
 lda zj
 jmp to2
: cmp zj
 bne to9
 lda zi
to2: ldy #2                  ; der andere hat schon eine?
: cmp bh,y
 beq to9
 dey
 bpl :-
 sta bh,x
 lda #25
 sta bim,x
 lda #3
 sta ev1
to9: dex
 bpl to1
 rts
; ------------------------------------------------------------ Ausscheiden: X, A = neuer Zustand
knock: sta st,x
 lda outn
 sta plc,x
 dec outn
 dec aliv
 lda #1
 sta hudd
 sta hudd+1
 rts
; Versinkende und Fliegende weiterbewegen
fallers: ldx #15
fa1: lda st,x
 cmp #2
 bne fa2
 lda frm
 lsr
 bcc fa9
 lda rows_,x
 sec
 sbc #2
 sta rows_,x
 beq fa5
 lda ym,x                    ; bis hoechstens Zeile 199
 clc
 adc #2
 sta ym,x
 jmp fa9
fa2: cmp #3
 bne fa9
 lda ym,x
 sec
 sbc #5
 cmp #9
 bcc fa5
 sta ym,x
 jmp fa9
fa5: lda #0
 sta rows_,x
 lda #5
 sta st,x
fa9: dex
 bpl fa1
 rts
; Ziel ansteuern: t0/t1 = Ziel (Doppelpunkte/Punkte, linke obere Ecke), X Spieler -> jb
steer: lda #0
 sta t2
 lda t0
 sec
 sbc xm,x
 bcs :+
 cmp #256-3
 bcs :++
 lda #4
 sta t2
 bne :++
: cmp #3
 bcc :+
 lda #8
 sta t2
: lda t1
 sec
 sbc ym,x
 bcs :+
 cmp #256-5
 bcs :++
 lda t2
 ora #1
 bne :+++
: cmp #5
 bcc :+
 lda t2
 ora #2
 bne :++
: lda t2
: sta jb,x
 rts
; naechster Mitspieler zu X (Maske: near_ok) -> Y, t6 = Abstand; Y=255 keiner
nearest: lda #255
 sta t6
 sta t5
 ldy #15
ne1: cpy zi
 beq ne9
 lda st,y
 cmp #1
 bne ne9
 lda xm,x
 sec
 sbc xm,y
 bcs :+
 eor #$ff
 adc #1
: asl
 bcs ne9
 sta t4
 lda ym,x
 sec
 sbc ym,y
 bcs :+
 eor #$ff
 adc #1
: clc
 adc t4
 bcs ne9
 cmp t6
 bcs ne9
 sta t6
 sty t5
ne9: dey
 bpl ne1
 ldy t5
 rts
brain: lda game              ; X = Spieler
 beq brsumo
 cmp #1
 jeq brbomb
 jmp brchair
brsumo: jsr rand
 and #15
 bne :+
 jsr rand                    ; manchmal einfach nur Idiot
 and #15
 ldx zi
 sta jb,x
 rts
: ldx zi
 ldy stage
 lda SRX,y                   ; zu nah am Rand? dann zur Mitte
 lsr
 sta t3
 lda xm,x
 sec
 sbc #70
 bcs :+
 eor #$ff
 adc #1
: cmp t3
 bcs brmid
 lda SRY,y
 lsr
 sta t3
 lda ym,x
 sec
 sbc #80
 bcs :+
 eor #$ff
 adc #1
: cmp t3
 bcs brmid
 jsr nearest
 cpy #255
 beq brmid
 lda xm,y
 sta t0
 lda ym,y
 sta t1
 jsr steer
 lda t6
 cmp #60
 bcs :+
 jsr rand
 ldx zi
 and #3
 bne :+
 lda #1
 sta jf,x
: rts
brmid: lda #70
 sta t0
 lda #80
 sta t1
 jmp steer
brbomb: ldy #2                ; Traeger?
 txa
: cmp bh,y
 jeq brhunt
 dey
 bpl :-
 lda #255                    ; naechsten Traeger suchen und weglaufen
 sta t6
 sta t5
 ldy #2
brb1: sty t3
 lda bh,y
 bmi brb2
 tay
 lda xm,x
 sec
 sbc xm,y
 bcs :+
 eor #$ff
 adc #1
: asl
 bcs brb2
 sta t4
 lda ym,x
 sec
 sbc ym,y
 bcs :+
 eor #$ff
 adc #1
: clc
 adc t4
 bcs brb2
 cmp t6
 bcs brb2
 sta t6
 sty t5
brb2: ldy t3
 dey
 bpl brb1
 lda t6
 cmp #90
 bcs brw
 jsr rand
 ldx zi
 and #7
 beq brw
 ldy t5
 lda xm,y
 sta t0
 lda ym,y
 sta t1
 jsr steer
 lda jb,x                    ; umdrehen
 and #5
 asl
 sta t0
 lda jb,x
 and #10
 lsr
 ora t0
 sta jb,x
 rts
brw: jsr rand                ; bummeln
 and #3
 bne :+
 jsr rand
 and #15
 ldx zi
 sta jb,x
: rts
brhunt: jsr nearest
 cpy #255
 beq brw
 lda xm,y
 sta t0
 lda ym,y
 sta t1
 jsr steer
 lda t6
 cmp #70
 bcs :+
 jsr rand
 ldx zi
 and #1
 sta jf,x
: rts
brchair: lda cph
 cmp #1
 bne brw
 lda rdy,x
 beq :+
 dec rdy,x
 rts
: lda #255                   ; naechster freier Stuhl
 sta t6
 sta t5
 ldy ncha
 jmp brc9
brc1: lda cho,y
 bpl brc9
 lda chx,y
 sec
 sbc xm,x
 bcs :+
 eor #$ff
 adc #1
: asl
 bcs brc9
 sta t4
 lda chy,y
 sec
 sbc ym,x
 bcs :+
 eor #$ff
 adc #1
: clc
 adc t4
 bcs brc9
 cmp t6
 bcs brc9
 sta t6
 sty t5
brc9: dey
 bpl brc1
 ldy t5
 jmi brw
 lda chx,y
 sta t0
 lda chy,y
 sta t1
 jmp steer
; ============================================================ SUMO
sumo_i: lda #0
 sta stage
 jsr setpic
 lda #1
 jsr floor
 LDW tim,300
 lda #5
 sta acc
 sta fric
 lda #0
 sta wlx
 lda #140
 sta wrx
 lda #9
 sta wty
 lda #160
 sta wby
 rts
sumo: lda tim
 bne :+
 dec tim+1
: dec tim
 lda tim
 ora tim+1
 bne sm3
 lda stage
 cmp #7
 bcc :+
 lda #1                      ; letzte Scholle: Rest teilt sich den Sieg
 sta phase
 rts
: inc stage
 lda stage
 jsr setpic
 lda #4
 sta ev1
 LDW tim,300
sm3: lda stage               ; Rand der Stufe: *100
 sta m1
 lda #100
 sta m2
 jsr mulh
 clc
 adc #>TROW
 sta p+1
 lda m1
 sta p
 ldx #15
sm4: lda st,x
 cmp #1
 bne sm9
 lda ym,x
 clc
 adc #29
 lsr
 lsr
 cmp #50
 bcs sm8
 tay
 lda xm,x
 clc
 adc #10
 sta t0
 cmp (p),y
 bcc sm8
 tya
 clc
 adc #50
 tay
 lda (p),y
 cmp t0
 bcs sm9
sm8: lda #2                  ; platsch
 jsr knock
 lda #5
 sta ev2
 ldy #3
 lda xm,x
 sta t0
 lda ym,x
 clc
 adc #24
 sta t1
 txa
 pha
 ldx #5
 jsr effect
 pla
 tax
sm9: dex
 bpl sm4
 rts
; Effekt-Sprite: t0/t1 Ort (Gesicht), X Bild
effect: ldy #3
: lda fxt,y
 beq :+
 dey
 bpl :-
 rts
: lda t0
 sta fxx,y
 lda t1
 sta fxy,y
 txa
 sta fxk,y
 lda #24
 sta fxt,y
 rts
; ============================================================ BOMBE
bomb_i: lda #8
 jsr setpic
 lda #15
 jsr floor
 lda #10
 sta acc
 lda #4
 sta fric
 jsr walls
 ldx #1
 lda nact
 cmp #6
 bcc :+
 inx
: cmp #11
 bcc :+
 inx
: stx bnn
 ldx #2
: lda #255
 sta bh,x
 lda #1
 sta bim,x
 lda #60                     ; erste Bombe nach gut einer Sekunde
 sta btl,x
 lda #0
 sta bth,x
 dex
 bpl :-
 rts
walls: lda #4
 sta wlx
 lda #136
 sta wrx
 lda #26
 sta wty
 lda #152
 sta wby
 rts
bomb: ldx #2
bm1: cpx bnn
 bcc :+
 jmp bm9
: lda bim,x
 beq :+
 dec bim,x
: lda btl,x
 bne :+
 dec bth,x
: dec btl,x
 lda btl,x
 ora bth,x
 beq bm2
 lda bh,x                    ; Ticken: je weniger Zeit, desto schneller
 jmi bm9
 lda bth,x
 bne :+
 lda btl,x
 cmp #100
 bcs :+
 and #7
 bne bm9_
 beq :++
: lda btl,x
 and #31
 bne bm9_
: lda #6
 sta ev2
bm9_: jmp bm9
bm2: lda bh,x
 bmi bm5
 stx t6                      ; Rumms
 tax
 lda xm,x
 sta t0
 lda ym,x
 sta t1
 lda #3
 jsr knock
 ldx #2
 jsr effect
 lda #7
 sta ev2
 lda #12
 sta flash
 ldx t6
 lda #255
 sta bh,x
 lda #50
 sta btl,x
 lda #0
 sta bth,x
 beq bm9
bm5: lda aliv                 ; neue Bombe, wenn genug Leute uebrig sind
 cmp #2
 bcc bm9
 stx t6
 txa
 clc
 adc #2
 cmp aliv                    ; Bombe Nr. x braucht mindestens x+2 Leute
 beq :+
 bcs bm8
: lda #30
 sta t5
bm6: jsr rand
 and #15
 tay
 lda st,y
 cmp #1
 bne bm7
 tya
 ldx #2
: cmp bh,x
 beq bm7
 dex
 bpl :-
 ldx t6
 sta bh,x
 lda #40
 sta bim,x
 jsr rand
 ldx t6
 sta btl,x
 and #1
 clc
 adc #1
 sta bth,x
 lda #3
 sta ev1
 bne bm9
bm7: dec t5
 bne bm6
bm8: ldx t6
 lda #30
 sta btl,x
 lda #0
 sta bth,x
bm9: dex
 jpl bm1
 rts
; ============================================================ REISE NACH JERUSALEM
chair_i: jsr hallpic
 lda #7
 jsr floor
 lda #10
 sta acc
 lda #4
 sta fric
 jsr walls
 jmp dance
dance: lda #0
 sta cph
 sta ncha
 jsr rand
 sta tim
 lda #1
 sta tim+1
 sta mus
 rts
; Saal frisch ins Arbeitsbild
hallpic: ldx #0
hp1: stx t6
 lda #9
 jsr hpc
 jsr k_fetch
 lda #WORK
 ldx t6
 jsr hpc
 jsr k_stash
 ldx t6
 inx
 cpx #3
 bne hp1
 lda #WORK
 jmp setpic
hpc: pha
 txa
 asl
 asl
 asl
 asl
 sta t0
 pla
 jsr picadr
 lda k_r+1
 clc
 adc t0
 sta k_r+1
 LDW k_c,TMP
 LDW k_n,$1000
 rts
chairs: lda cph
 bne ch3
 lda tim
 bne :+
 dec tim+1
: dec tim
 lda tim
 ora tim+1
 beq :+
 rts
: sta mus                    ; Musik aus, Stuehle her
 lda #1
 sta cph
 lda #8
 sta ev2
 lda aliv                    ; je mehr, desto mehr fallen durch
 ldx #1
 cmp #6
 bcc :+
 inx
: cmp #11
 bcc :+
 inx
: stx t0
 sec
 sbc t0
 sta ncha
 ldx #0
ch1: stx t6
 jsr newchair
 ldx t6
 inx
 cpx ncha
 bne ch1
 lda #WORK
 jsr setpic
 ldx #15
: jsr rand
 and #3
 sta rdy,x
 dex
 bpl :-
 LDW tim,400
 lda #1
 sta hudd
 sta hudd+1
 rts
ch3: cmp #1
 jne ch7
 ldx #15                     ; wer sitzt?
ch4: lda st,x
 cmp #1
 bne ch6
 ldy ncha
 dey
ch5: lda cho,y
 bpl :+
 lda xm,x
 sec
 sbc chx,y
 clc
 adc #8
 cmp #17
 bcs :+
 lda ym,x
 sec
 sbc chy,y
 clc
 adc #14
 cmp #29
 bcs :+
 txa
 sta cho,y
 lda #4
 sta st,x
 lda chx,y
 sta xm,x
 jsr setx
 lda chy,y
 sta ym,x
 jsr sety
 lda #0
 sta vxl,x
 sta vxh,x
 sta vyl,x
 sta vyh,x
 lda #9
 sta ev1
 jmp ch6
: dey
 bpl ch5
ch6: dex
 bpl ch4
 lda tim
 bne :+
 dec tim+1
: dec tim
 lda tim
 ora tim+1
 beq ch6b
 ldy ncha                    ; alle Stuehle besetzt?
 dey
: lda cho,y
 bmi ch6a
 dey
 bpl :-
ch6b: ldx #15                ; wer steht, faellt durch
 lda #0
 sta t6
: lda st,x
 cmp #4
 bne :+
 inc t6
: dex
 bpl :--
 lda t6
 beq ch6d
 ldx #15
ch6c: lda st,x
 cmp #1
 bne :+
 lda #2
 jsr knock
 lda #5
 sta ev2
: dex
 bpl ch6c
ch6d: lda #2
 sta cph
 LDW tim,70
ch6a: rts
ch7: dec tim
 bne ch6a
 lda aliv
 cmp #2
 bcc ch6a
 ldx #15                     ; aufstehen, weiter geht es
: lda st,x
 cmp #4
 bne :+
 lda #1
 sta st,x
: dex
 bpl :--
 jsr hallpic
 jmp dance
; Stuhl X: freier Platz im Raster 7 x 3, ins Arbeitsbild stempeln
newchair: lda #255
 sta cho,x
nc1: lda #7
 jsr rmod
 sta t0
 lda #4
 jsr rmod
 sta t1
 ldx t0
 lda ncx,x
 sta t2
 ldx t1
 lda ncy,x
 sta t3
 ldx t6
 beq nc3
 ldy t6
 dey
: lda chx,y                  ; schon vergeben?
 cmp t2
 bne :+
 lda chy,y
 cmp t3
 beq nc1
: dey
 bpl :--
nc3: lda t2                  ; Gesicht sitzt so, dass die Lehne herausschaut
 sta chx,x
 lda t3
 sta chy,x
 lda t2                      ; Zelle: Spalte (x+2)/4, Zeile (y+16)/8
 clc
 adc #2
 lsr
 lsr
 sta t0
 lda t3
 clc
 adc #16                     ; Beine und Lehne schauen unter dem Gesicht heraus
 lsr
 lsr
 lsr
 sta t1
 lda #0
 sta t4
nc4: lda #WORK
 jsr picadr
 lda t1
 clc
 adc t4
 tax
 lda t0
 asl
 asl
 sta t5
 lda #0
 asl t5
 rol
 pha
 lda RBL,x
 clc
 adc t5
 sta k_r
 pla
 adc RBH,x
 clc
 adc k_r+1
 sta k_r+1
 lda t4
 asl
 asl
 asl
 asl
 asl
 sta k_c
 lda #>TCHA
 sta k_c+1
 lda #32
 sta k_n
 lda #0
 sta k_n+1
 txa
 pha
 jsr k_stash
 pla
 tax
 lda RSL,x                   ; Farben rot: BGC und Arbeitsbild
 clc
 adc t0
 pha
 lda RSH,x
 adc #0
 pha
 lda #WORK
 jsr picadr
 pla
 tay
 pla
 clc
 adc #<8000
 sta k_r
 tya
 adc #>8000
 clc
 adc k_r+1
 sta k_r+1
 LDW k_c,chcol
 lda #4
 sta k_n
 jsr k_stash
 inc t4
 lda t4
 cmp #4
 bne nc4
 rts
chcol: .byte $2a,$2a,$2a,$2a
ncx: .byte 6,26,46,66,86,106,126
ncy: .byte 32,72,112,152-8
