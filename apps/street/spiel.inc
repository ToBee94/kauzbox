; ============================================================ Spiel, Anzeige, Klang: laeuft bei $8400-$95FF, wird beim Start dorthin kopiert
HI=$8400
NZ=10
.segment "BSS"
tg_xl: .res NZ               ; Ziele
tg_xh: .res NZ
tg_yl: .res NZ
tg_yh: .res NZ
tg_s: .res NZ                ; 0 offen, 1 beliefert, 2 gibt es nicht
tg_n: .res 1                 ; naechstes Ziel, 255 keins
tg_dl: .res 1
tg_dh: .res 1
tg_rx: .res 2                ; Lage zum Fahrer
tg_rz: .res 2
done: .res 1
nziel: .res 1
okx: .res 6                  ; letzte freie Stelle
strn: .res 1                 ; Strasse unter uns
strl: .res 1
strb: .res 1
msgt: .res 1
dogs: .res 1                 ; Hund: 0 weg, 1 jagt, 2 flieht
dogt: .res 2
dogx: .res 2
dogy: .res 2
kidx: .res 16                ; Mitfahrer: seitlich (8 cm), Abstand (1,6 m)
kidz: .res 16
kidp: .res 16                ; Punkte je Handy
bump: .res 1
names: .res 18
nameb: .res 24
sprx: .res 1                 ; Schild fuer den gezeigten Puffer
spry: .res 1
sgsh: .res 1                 ; Name in den Schild-Sprites
mph: .res 1
mst: .res 1
sxn: .res 1
sxf: .res 1
sxd: .res 1
sxw: .res 1
kett: .res 1
gril: .res 1
tick: .res 1
secs: .res 1
arr: .res 1
endt: .res 1
rcnt: .res 1
karte: .res 1                ; 1 = Kassette vom Server liegt bereit
absen: .res 9
mstat: .res 1
mtext: .res 40
.segment "DATA"
hi_src:
.org HI
; ---------------- ein Spielschritt
schritt: inc rcnt
 lda k_frm
 sec
 sbc frl
 cmp #9
 bcc :+
 lda #8
: cmp #1
 bcs :+
 lda #1
: sta dt
 lda k_frm
 sta frl
 lda dt                      ; Uhr: 255 Stufen in gut vier Minuten
 asl
 asl
 adc dt
 adc clock
 sta clock
 bcc :+
 lda clock+1
 cmp #255
 beq :+
 inc clock+1
 lda clock+1
 and #3
 bne :+
 jsr hell
: jsr lenken
 jsr fahren
 jsr ziel
 jsr werfen
 jsr hund
 jsr kinder
 jmp hudneu
lenken: ldx #0               ; Lenker folgt dem Joystick weich
 lda k_joy
 and #4
 beq :+
 ldx #<-28
: lda k_joy
 and #8
 beq :+
 ldx #28
: stx t0
 ldx dt
ln1: lda t0
 sec
 sbc steer
 beq ln3
 bmi ln2
 inc steer
 cmp #2
 bcc ln3
 inc steer
 bne ln3
ln2: dec steer
 cmp #$ff
 beq ln3
 dec steer
ln3: ldy #0                  ; Winkel += Lenker*16 je Bild
 lda spd
 cmp #8
 bcc ln4
 lda steer
 bpl :+
 dey
: sty t2
 asl
 asl
 rol t2
 asl
 rol t2
 asl
 rol t2
 clc
 adc ang
 sta ang
 lda t2
 adc ang+1
 sta ang+1
ln4: dex
 bne ln1
 ldx dt                      ; Tempo
ln5: lda k_joy
 and #1
 beq ln6
 ldy #150                    ; Strasse 9,4 Einheiten je Bild = 42 km/h
 lda road
 bne :+
 ldy #72
: sty t0
 lda spd
 cmp t0
 bcs ln7
 inc spd
 bne ln8
ln6: lda k_frm
 and #1
 beq ln8
ln7: lda spd
 beq ln8
 dec spd
ln8: lda k_joy
 and #2
 beq :+
 lda spd
 sec
 sbc #3
 bcs *+4
 lda #0
 sta spd
: dex
 bne ln5
 rts
rueck: .byte 0               ; $80: rueckwaerts
fahren: lda hit              ; Wand: zurueck auf die letzte freie Stelle
 beq fa2
 ldx #5
: lda okx,x
 sta px,x
 dex
 bpl :-
 lda spd
 cmp #24
 bcc :+
 lda #0
 jsr klang
: lda spd
 lsr
 lsr
 sta spd
 lda #0
 sta hit
 lda ang+1                   ; ein Stueck abdrehen
 sta t0
 rts
fa2: ldx #5
: lda px,x
 sta okx,x
 dex
 bpl :-
 jsr setang
 lda #0
 sta rueck
 lda spd                     ; Weg = Tempo * Bilder (1/16)
 bne :+
 lda k_joy                   ; im Stand rueckwaerts schieben
 and #2
 beq :+
 lda #$80
 sta rueck
 lda #28
: SETM mA
 ldy dt
 MUL mA
 sta p1+1
 lda mlo
 sta p1
 ora p1+1
 bne :+
 rts
: M168 mS,p1,p2
 M168 mC,p1,p3
 ldx #0
 lda sgs
 eor rueck
 jsr fa5
 MOV16 p3,p2
 ldx #3
 lda sgc
 eor rueck
fa5: pha                     ; p2/16 zu Koordinate X
 lda #0
 sta t0
 lda p2
 asl
 asl
 asl
 asl
 sta t0
 lda p2+1
 sta t1
 lda p2
 lsr t1
 ror
 lsr t1
 ror
 lsr t1
 ror
 lsr t1
 ror
 sta t1
 pla
 bmi :+
 clc
 lda px,x
 adc t0
 sta px,x
 lda px+1,x
 adc t1
 sta px+1,x
 bcc fa6
 inc px+2,x
fa6: rts
: sec
 lda px,x
 sbc t0
 sta px,x
 lda px+1,x
 sbc t1
 sta px+1,x
 bcs fa6
 dec px+2,x
 rts
; naechstes offenes Ziel suchen: Entfernung max+min/2
ziel: lda #255
 sta tg_n
 sta tg_dh
 ldx #NZ-1
zi1: lda tg_s,x
 bne zi4
 sec
 lda tg_xl,x
 sbc px+1
 sta p1
 lda tg_xh,x
 sbc px+2
 sta p1+1
 ABS16 p1,t0
 sec
 lda tg_yl,x
 sbc py+1
 sta p2
 lda tg_yh,x
 sbc py+2
 sta p2+1
 ABS16 p2,t0
 lda p1
 cmp p2
 lda p1+1
 sbc p2+1
 bcs zi2
 lsr p1+1
 ror p1
 bcc zi3
zi2: lsr p2+1
 ror p2
zi3: clc
 lda p1
 adc p2
 tay
 lda p1+1
 adc p2+1
 sta t0
 cpy tg_dl
 sbc tg_dh
 bcs zi4
 sty tg_dl
 lda t0
 sta tg_dh
 stx tg_n
zi4: dex
 bpl zi1
 ldx tg_n                    ; Lage zum Fahrer
 bmi zi9
 sec
 lda tg_xl,x
 sbc px+1
 sta dxl
 lda tg_xh,x
 sbc px+2
 sta dxh
 sec
 lda tg_yl,x
 sbc py+1
 sta dyl
 lda tg_yh,x
 sbc py+2
 sta dyh
 jsr rot16
 MOV16 rxl,tg_rx
 MOV16 rzl,tg_rz
zi9: rts
werfen: lda thr
 beq we1
 sec
 sbc dt
 bcs :+
 lda #0
: sta thr
 bne we9
 lda arr                     ; angekommen
 bmi we3
 tax
 jmp liefern
we3: LDW k_s,t_dan
 lda #5
 jmp melde
we1: lda k_new
 and #16
 beq we4
 lda #24
 sta thr
 lda #1
 jsr klang
 lda #255
 sta arr
 lda tg_n
 bmi we9
 lda tg_dh                   ; naeher als 19 m
 cmp #3
 bcs we9
 lda tg_n
 sta arr
we9: rts
we4: lda k_new
 and #32
 beq we9
klingel: lda #2
 jsr klang
 lda dogs                    ; Hund erschrickt
 cmp #1
 bne we9
 inc dogs
 LDW dogt,300
 LDW k_s,t_ab
 lda #13
 jmp melde
; Ziel X ist beliefert
liefern: lda tg_s,x
 bne we9
 lda #1
 sta tg_s,x
 inc done
 lda #3
 jsr klang
 lda done
 and #3
 tax
 lda t_gl,x
 sta k_s
 lda t_gh,x
 sta k_s+1
 lda #13
; Meldung k_s, Farbe A, 3 Sekunden
melde: sta k_col
 lda #150
 sta msgt
 lda k_s
 pha
 lda k_s+1
 pha
 LDW k_s,t_leer
 lda k_col
 pha
 lda #3
 ldy #0
 jsr hud
 pla
 sta k_col
 pla
 sta k_s+1
 pla
 sta k_s
 lda #3
 ldy #1
 jmp hud
; ---------------- Netz: 20 = Karte fertig (Absender 8, Ort 24), 21 = Text vom Server (Farbe, Text)
netz: jsr k_evget
 bcs :+
 rts
: lda k_ev+1
 cmp #20
 bne nz2
 lda #1
 sta karte
 ldx #7
: lda k_ev+3,x
 sta absen,x
 dex
 bpl :-
 lda #$ff
 sta absen+8
 LDW k_s,t_kart
 lda #7
 jsr melde
 lda #3
 jsr klang
 jmp netz
nz2: cmp #21
 bne netz
 ldx k_ev+2
 beq netz
 cpx #40
 bcs netz
 lda k_ev+3
 and #15
 sta mstat
 lda #$ff
 sta mtext-1,x
 dex
 beq netz
: lda k_ev+3,x
 and #127
 sta mtext-1,x
 dex
 bne :-
 jmp netz
; Anfangsanzeige
hudan: HUD 1,1,12,t_zeit
 HUD 2,24,12,t_lat
 lda kopf+36                 ; Quelle der Karte
 lsr
 bcs :+
 HUD 4,1,11,t_erf
 rts
: HUD 4,1,12,t_osm
 rts
; ---------------- Hund
hund: lda dogt
 sec
 sbc dt
 sta dogt
 bcs :+
 dec dogt+1
 bpl :+
 lda #0
 sta dogt+1
 sta dogt
: ldx dogs
 bne hu3
 lda dogt
 ora dogt+1
 bne hu9
 lda spd                     ; nur wer faehrt, ist interessant
 cmp #60
 bcc hu9
 inc dogs
 LDW dogt,500
 ldx #0                      ; startet vor uns: Lage + 32 letzte Schritte
 ldy #0
: sec
 lda px+1,x
 sbc okx+1,x
 sta t1
 lda #0
 sta t0
 lda t1
 cmp #$80
 ror t1
 ror t0
 lda t1
 cmp #$80
 ror t1
 ror t0
 lda t1
 cmp #$80
 ror t1
 ror t0
 clc
 lda t0
 adc px+1,x
 sta dogx,y
 lda t1
 adc px+2,x
 sta dogx+1,y
 ldy #2
 inx
 inx
 inx
 cpx #6
 bne :-
 lda #4
 jsr klang
 LDW k_s,t_hund
 lda #10
 jmp melde
hu3: lda dogt
 ora dogt+1
 bne hu4
hu8: lda #0                  ; Pause bis zum naechsten
 sta dogs
 LDW dogt,1400
hu9: rts
hu4: sec                     ; laufen: 8 Einheiten je Bild auf jeder Achse
 lda px+1
 sbc dogx
 sta p1
 lda px+2
 sbc dogx+1
 sta p1+1
 sec
 lda py+1
 sbc dogy
 sta p2
 lda py+2
 sbc dogy+1
 sta p2+1
 lda dt
 asl
 asl
 asl
 sta t3
 ldx #0
 lda p1+1
 jsr hulauf
 ldx #2
 lda p2+1
 jsr hulauf
 lda dogs
 cmp #1
 bne hu9
 ABS16 p1,t0                 ; gebissen? < 1,6 m
 ABS16 p2,t0
 lda p1+1
 ora p2+1
 bne hu9
 lda p1
 ora p2
 cmp #64
 bcs hu9
 inc dogs
 LDW dogt,300
 lda spd
 lsr
 lsr
 sta spd
 lda #4
 jsr klang
 LDW k_s,t_biss
 lda #10
 jmp melde
hulauf: ldy dogs             ; auf uns zu, auf der Flucht umgekehrt
 cpy #2
 bne :+
 eor #$80
: asl
 bcs :+
 lda dogx,x
 adc t3
 sta dogx,x
 bcc :++
 inc dogx+1,x
 rts
: lda dogx,x
 sbc t3
 sta dogx,x
 bcs :+
 dec dogx+1,x
: rts
; ---------------- Handys fahren mit, klingeln und werfen
kinder: jsr k_players
 ldx #15
ki1: lda k_np,x
 bne :+
 lda #0
 sta kidz,x
 jmp ki9
: lda kidz,x
 bne :+
 txa                         ; neu: Platz verteilen
 and #3
 tay
 lda kistx,y
 sta kidx,x
 txa
 and #7
 asl
 adc #6
 sta kidz,x
 lda #0
 sta kidp,x
: lda k_pj,x
 sta t0
 and #4
 beq :+
 lda kidx,x
 cmp #<-60
 beq :+
 dec kidx,x
: lda t0
 and #8
 beq :+
 lda kidx,x
 cmp #60
 beq :+
 inc kidx,x
: lda k_frm
 and #6
 bne ki5
 lda t0
 and #1
 beq :+
 lda kidz,x
 cmp #28
 bcs :+
 inc kidz,x
: lda t0
 and #2
 beq ki5
 lda kidz,x
 cmp #4
 bcc ki5
 dec kidz,x
ki5: lda k_pnew,x
 and #16
 beq ki9
 stx bump
 txa                         ; Name vorn in die Meldung
 asl
 asl
 asl
 tay
 ldx #0
: lda k_pname,y
 sta nameb,x
 iny
 inx
 cpx #8
 bne :-
 lda #$ff
 sta nameb,x
 jsr klingel
 lda tg_n                    ; Zeitung vom Handy: Ziel naeher als 13 m
 bmi ki7
 lda tg_dh
 cmp #2
 bcs ki7
 ldx bump
 inc kidp,x
 ldx tg_n
 jsr liefern
 LDW k_s,t_kwurf
 jmp ki8
ki7: LDW k_s,t_kling
ki8: lda k_s
 pha
 lda k_s+1
 pha
 LDW k_s,nameb
 lda #7
 jsr melde
 pla
 sta k_s+1
 pla
 sta k_s
 iny
 lda #3
 jsr hud
 ldx bump
ki9: dex
 bmi :+
 jmp ki1
: rts
kistx: .byte <-22,22,<-42,42
; Figuren, die nicht auf der Karte stehen: Hund, Kinder, Pfeil ueber dem Ziel
figuren: lda dogs
 beq fi_2
 sec
 lda dogx
 sbc px+1
 sta dxl
 lda dogx+1
 sbc px+2
 sta dxh
 sec
 lda dogy
 sbc py+1
 sta dyl
 lda dogy+1
 sbc py+2
 sta dyh
 jsr rot16
 lda #2
 ldx #5
 jsr fsetz
fi_2: ldx #15
fi_3: lda kidz,x
 beq fi_5
 stx bump
 ldy #0
 sty rxh
 lda kidx,x
 bpl :+
 dec rxh
: asl
 rol rxh
 sta rxl
 ldy #0
 sty rzl
 lda kidz,x
 lsr
 ror rzl
 lsr
 ror rzl
 sta rzh
 lda k_frm
 lsr
 lsr
 lsr
 ldy spd
 cpy #20
 bcs :+
 lda #0
: and #1
 ldx #4
 jsr fsetz
 bcs :+
 ldx bump
 lda k_pcol,x
 and #15
 tay
 lda hemd,y
 ldx rq
 sta q_c,x
: ldx bump
fi_5: dex
 bpl fi_3
 lda tg_n
 bmi fi_9
 lda tg_dh
 cmp #12
 bcs fi_9
 MOV16 tg_rx,rxl            ; drei Viertel des Weges: schwebt vor dem Haus
 MOV16 tg_rz,rzl
 ldx #0
 jsr fi34
 ldx #2
 jsr fi34
 lda k_frm
 lsr
 lsr
 lsr
 and #3
 tay
 lda hops,y
 sta pkh+6
 lda #3
 ldx #6
 jsr fsetz
fi_9: rts
fi34: lda rxh,x              ; Wert -= Wert/4
 cmp #$80
 ror
 sta t1
 lda rxl,x
 ror
 sta t0
 lda t1
 cmp #$80
 ror t1
 ror t0
 sec
 lda rxl,x
 sbc t0
 sta rxl,x
 lda rxh,x
 sbc t1
 sta rxh,x
 rts
hops: .byte 25,26,27,26
; A Bild, X Tabellenplatz
fsetz: sta f_s
 lda pkr,x
 sta f_r
 lda pkk,x
 sta f_k
 lda pkh,x
 sta f_h
 jmp figneu
;       C64-Farbe -> Hemdfarbe
hemd: .byte 52,60,12,36,60,42,36,30, 28,26,13,51,53,45,37,60
; ---------------- Anzeige
hudneu: lda strn             ; Strassenname
 cmp strl
 beq :+
 sta strl
 jsr hname
: lda msgt
 beq :++
 sec
 sbc dt
 bcs :+
 lda #0
: sta msgt
 bne :+
 HUD 3,0,0,t_leer
: inc tick
 lda tick
 and #3
 beq :+
 jmp hn9
: ldy #0                     ; Zeitungen
 ldx #0
: cpx nziel
 bcs :++
 lda #29                     ; "="
 cpx done
 lda #92
 bcs :+
 lda #93
: sta nameb,x
 inx
 cpx #10
 bne :--
: lda #$ff
 sta nameb,x
 HUD 1,11,7,nameb
 ldx #20                     ; Uhr: Reststufen*0,94 s
 lda #255
 sec
 sbc clock+1
 sta t0
 lsr
 lsr
 lsr
 lsr
 sta t1
 lda t0
 sec
 sbc t1
 ldx #0
: cmp #60
 bcc :+
 sbc #60
 inx
 bne :-
: pha
 txa
 clc
 adc #16
 sta nameb
 lda #26
 sta nameb+1
 pla
 ldx #16
: cmp #10
 bcc :+
 sbc #10
 inx
 bne :-
: stx nameb+2
 clc
 adc #16
 sta nameb+3
 lda #$ff
 sta nameb+4
 ldx #15
 lda clock+1
 cmp #210
 bcc :+
 ldx #10
: stx k_col
 LDW k_s,nameb
 lda #0
 ldy #35
 jsr hud
 lda tg_n                    ; Wegweiser
 bpl :+
 HUD 2,1,13,t_fertig
 jmp hn9
: jsr richt
 sta nameb
 lda #0
 sta nameb+1
 lda tg_dh                   ; Meter = Einheiten/40 = (e/8)*51/256
 sta t1
 lda tg_dl
 lsr t1
 ror
 lsr t1
 ror
 lsr t1
 ror
 ldx t1
 beq :+
 lda #255
: SETM mA
 ldy #51
 MUL mA
 ldx tg_dh
 cpx #8
 bcc :+
 txa                         ; weit: Seite*6,4
 asl
 asl
 asl
 bcs *+4
 .byte $2c
 lda #255
 sta t0
 lda tg_dh
 sta t1
 asl
 adc t1
 asl
 adc #0
: ldx #0
 jsr k_dec
 ldx #2
: lda k_num+2,x
 sta nameb+2,x
 dex
 bpl :-
 ldx #0
: lda t_meter,x
 sta nameb+5,x
 inx
 cpx #16
 bne :-
 HUD 2,1,7,nameb
hn9: rts
; Pfeil zum Ziel: 86 hoch 87 runter 88 links 89 rechts
richt: MOV16 tg_rx,p1
 MOV16 tg_rz,p2
 ABS16 p1,t0
 lda p2+1
 bmi ri2
 lda p2                      ; |x| < z/2: geradeaus
 lsr p2+1
 ror
 cmp p1
 lda p2+1
 sbc p1+1
 bcc ri3
 lda #86
 rts
ri2: ABS16 p2,t1
 lda p1
 cmp p2
 lda p1+1
 sbc p2+1
 bcs ri3
 lda #87
 rts
ri3: lda #89
 bit t0
 bpl :+
 lda #88
: rts
; Strassenname strn holen und zeigen
hname: ldx #17
: lda #0
 sta names,x
 dex
 bpl :-
 lda strn
 bmi :+
 jsr holname
: ldx #17
: lda names,x
 sta nameb,x
 dex
 bpl :-
 lda #$ff
 sta nameb+18
 HUD 0,1,7,nameb
 rts
holname: sta k_r             ; 64+18*A
 lda #0
 sta k_r+1
 lda k_r
 asl
 rol k_r+1
 asl
 rol k_r+1
 asl
 rol k_r+1
 clc
 adc k_r                     ; *9
 sta k_r
 bcc :+
 inc k_r+1
: asl k_r
 rol k_r+1
 clc
 lda k_r
 adc #64
 sta k_r
 bcc :+
 inc k_r+1
: lda mbank
 sta k_r+2
 LDW k_c,names
 LDW k_n,18
 jmp k_fetch
; ---------------- Schild-Sprites: weisse Tafel, Schrift ausgestanzt (Sprites bei $7900)
schild: lda sg_x
 cmp #255
 bne :+
 rts
: lda sg_m
 cmp sgsh
 bne :+
 rts
: sta sgsh
 jsr holname
 ldx #0
 lda #0
: sta $7900,x
 inx
 cpx #192
 bne :-
 ldx #26                     ; 9 Zeilen voll
 lda #$ff
: sta $7900,x
 sta $7940,x
 sta $7980,x
 dex
 bpl :-
 ldx #17                     ; Text mittig: Laenge suchen
: lda names,x
 bne :+
 dex
 bpl :-
 rts
: stx t4
 lda #17
 sec
 sbc t4
 lsr
 sta t5                      ; erste Spalte (4 Punkte je Zeichen)
 lda #0
 sta t3
sb1: ldx t3
 lda names,x
 sta p1
 lda #0
 asl p1                      ; Zeichensatz $E000 + 8*Code
 asl p1
 rol
 asl p1
 rol
 ora #>k_font
 sta p1+1
 lda t5                      ; Byte = Spalte/2, Sprite = Byte/3
 lsr
 php
 ldx #0
: cmp #3
 bcc :+
 sbc #3
 inx
 bne :-
: clc
 adc sbs,x
 adc #3                      ; eine Zeile Rand
 sta p2
 lda #$79
 sta p2+1
 ldy #0
sb2: lda (p1),y
 sta t0
 lda #0
 ldx #4
: asl t0
 rol
 asl t0
 dex
 bne :-
 plp
 php
 bcs :+
 asl
 asl
 asl
 asl
: eor #$ff
 sta t0
 sty t1
 tya
 sta t2
 asl
 adc t2
 tay
 lda (p2),y
 and t0
 sta (p2),y
 ldy t1
 iny
 cpy #7
 bne sb2
 plp
 inc t5
 inc t3
 lda t4
 cmp t3
 bcs sb1
 rts
sbs: .byte 0,64,128
; ---------------- Sprites einrichten: 0-2 Lenker (doppelt gross), 3-5 Schild, 6 Zeitung
sprinit: ldx #0
: lda lenkd,x
 sta $79c0,x
 inx
 bne :-
 ldx #2
: lda #$e7
 clc
 adc sp012,x
 sta $5ff8,x
 sta $7ff8,x
 lda #$e4
 clc
 adc sp012,x
 sta $5ffb,x
 sta $7ffb,x
 dex
 bpl :-
 lda #$ea
 sta $5ffe
 sta $7ffe
 lda #255
 sta sgsh
 sta sprx
 ldx #sptn-1
: ldy sptr,x
 lda sptv,x
 sta $d000,y
 dex
 bpl :-
 rts
sp012: .byte 0,1,2
sptr: .byte $1c,$17,$1d,$1b,$10,$25,$26,$27,$28,$29,$2a,$2b,$2c,$2d,$2e,$01,$03,$05,$15
sptv: .byte $07,$07,$07,$00,$00,$0b,$0a,$0f,$0f,$0f,$01,$01,$01,$01,$00,168,168,168,$07
sptn=*-sptv
; beim Pufferwechsel im IRQ
dp_flip: lda steer
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 sta sprt
 clc
 adc #112
 sta $d000
 adc #48
 sta $d002
 adc #48
 sta $d004
 lda spd                     ; Rumpeln
 beq :+
 lda k_frm
 lsr
 lsr
 and #1
: sta sprb
 ldx road
 bne :+
 asl
 asl sprb
: clc
 adc #168
 sta $d003
 clc
 adc sprt
 sta $d005
 lda #168
 sec
 sbc sprt
 clc
 adc sprb
 sta $d001
 ldx #$07
 lda sprx
 cmp #255
 beq df2
 sec                         ; Tafel 36 Spalten breit = 72 Punkte
 sbc #18
 asl
 ldy #0
 bcc :+
 ldy #$38
: clc
 adc #24
 bcc :+
 ldy #$38
: sta $d006
 clc
 adc #24
 bcc :+
 pha
 tya
 ora #$30
 tay
 pla
: sta $d008
 clc
 adc #24
 bcc :+
 pha
 tya
 ora #$20
 tay
 pla
: sta $d00a
 lda spry
 clc
 adc #50
 sta $d007
 sta $d009
 sta $d00b
 ldx #$3f
 sty sprm
 .byte $2c
df2: ldy #0
 sty sprm
 lda thr                     ; Zeitung fliegt im Bogen nach vorn
 beq :+
 txa
 ora #$40
 tax
 ldy thr
 lda flugy,y
 sta $d00d
 lda flugx,y
 sta $d00c
: stx $d015
 lda sprm
 sta $d010
 rts
sprt: .byte 0
sprb: .byte 0
sprm: .byte 0
flugy: .repeat 25,i
 .byte 112+((i-9)*(i-9))/4
 .endrepeat
flugx: .repeat 25,i
 .byte 172+(24-i)/2
 .endrepeat
dp_split: rts
 t_zeit: .byte "ZEITUNGEN",$ff
t_lat: .byte "FEUER=WURF",$ff
t_erf: .byte "KAUZHAUSEN - FREI ERFUNDEN",$ff
t_osm: .byte "KARTE: OPENSTREETMAP-MITWIRKENDE",$ff
t_kart: .byte "NEUE KASSETTE DA! F1=EINLEGEN",$ff
t_leer: .byte "                                       ",$ff
t_dan: .byte "DANEBEN! N[HER RAN ANS HAUS.",$ff
t_ab: .byte "DER HUND KNEIFT DEN SCHWANZ EIN.",$ff
t_hund: .byte "HUND! LEERTASTE = KLINGEL",$ff
t_biss: .byte "WADENBISS! DIE HOSE IST HIN.",$ff
t_g0: .byte "ZUGESTELLT! VOLLTREFFER.",$ff
t_g1: .byte "GENAU AUF DIE FUSSMATTE.",$ff
t_g2: .byte "INS BLUMENBEET. Z[HLT TROTZDEM.",$ff
t_g3: .byte "KLATSCH! DIE KATZE IST WACH.",$ff
t_gl: .byte <t_g0,<t_g1,<t_g2,<t_g3
t_gh: .byte >t_g0,>t_g1,>t_g2,>t_g3
t_kling: .byte "KLINGELT STURM",$ff
t_kwurf: .byte "TRIFFT DEN BRIEFKASTEN!",$ff
t_fertig: .byte "ALLE ZUGESTELLT!        ",$ff
t_meter: .byte " M BIS ZUM ABO ",$ff
lenkd: .incbin "lenk.bin"
.include "musik.inc"
hi_end:
.assert * <= $9600, lderror, "Spielteil zu gross"
.reloc
hi_len=hi_end-HI
