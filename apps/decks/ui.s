; ============================================================ Bedienung: Joystick, Tasten, Handys, Auto-DJ
.segment "DATA"
frow: .res 1                  ; Zeile 0-11
fside: .res 1
adjd: .res 1
rept: .res 1
auton: .res 1
amast: .res 1                 ; Auto-DJ: laufendes Deck, Schritt, Zaehler
astp: .res 1
acnt: .res 2
atr: .res 1                   ; zuletzt aufgelegtes Lied
gotk: .res 1
.segment "CODE"
; ---- Aktionen, X = Deck
aplay: lda ast,x
 beq :+
 lda play,x
 eor #1
 sta play,x
: rts
; Lied A auf Deck X; nicht vorhandene ablehnen
aload: cmp #NLIB
 bcs :+
 tay
 lda libh,y
 ora libl,y
 beq :+
 tya
 pha
 jsr dload
 pla
 sta atr
: rts
anext: jsr topvote            ; naechstes Lied: Wunsch, sonst der Reihe nach
 bcc :+
 pha
 jsr clrvote
 pla
 rts
: lda atr
 sta t0
: inc t0
 lda t0
 and #NLIB-1
 sta t0
 tay
 lda libh,y
 ora libl,y
 beq :-
 tya
 cmp dtrk                     ; nicht zweimal dasselbe
 beq :-
 cmp dtrk+1
 beq :-
 rts
clamp: cmp #0                 ; A auf -t0..t0 begrenzen
 bmi cl1
 cmp t0
 bcc cl9
 lda t0
 rts
cl1: sta t1
 clc
 adc t0
 bmi :+
 lda t1
 rts
: lda #0
 sec
 sbc t0
cl9: rts
settem: ldy #64
 sty t0
 jsr clamp
 sta tem,x
 txa
 pha
 jsr newtempo
 pla
 tax
 rts
setpit: ldy #12
 sty t0
 jsr clamp
 sta pit,x
 rts
setflt: ldy #32
 sty t0
 jsr clamp
 sta flt,x
 lda #1
 sta rsy,x
 rts
setmut: and #7
 sta mute,x
 lda #1
 sta rsy,x
 rts
setxf: cmp #33
 bcc :+
 lda #32
: sta xfad
 rts
; ---- Joystick und Tasten
ui: lda k_joy
 ora k_new
 and #31
 beq :+
 lda auton                    ; wer anfasst, uebernimmt
 beq :+
 lda #0
 sta auton
 lda #M_DU
 jsr msg
: ldx fside
 lda k_joy
 and #16
 bne ui5
 lda adjd                     ; Feuer losgelassen
 cmp #1
 bne :+
 jsr urel
: lda #0
 sta adjd
 ldx fside
 lda k_new
 lsr
 bcc :+
 dec frow
 bpl :+
 ldy #11
 sty frow
: lsr
 bcc :++
 ldy frow
 iny
 cpy #12
 bcc :+
 ldy #0
: sty frow
: lda frow                    ; Ueberblender: links/rechts direkt
 cmp #10
 beq ui3
 lda k_new
 and #12
 beq ui9
 ldy #0
 cmp #4
 beq :+
 iny
: sty fside
ui9: jmp keys
ui3: lda k_joy
 and #12
 beq ui9
 lda k_frm
 and #1
 beq ui9
 lda k_joy
 and #4
 bne :+
 lda xfad
 clc
 adc #1
 jsr setxf
 jmp ui9
: lda xfad
 beq ui9
 dec xfad
 jmp ui9
ui5: lda k_new                ; Feuer gehalten
 and #16
 beq :+
 lda #1
 sta adjd
 jsr upress
: lda k_joy
 and #12
 beq ui8
 ldy frow
 cpy #10
 beq ui3
 cpy #1
 bcc ui9
 cpy #5
 bcs ui9
 lda #2
 sta adjd
 ldx fside
 cpy #1
 bne ui6
 lda #1                       ; Hand auf der Platte
 sta scron,x
 lda #10
 sta sctm,x
 lda k_joy
 and #8
 bne :+
 lda scrv,x                   ; nach links: rueckwaerts
 cmp #<-88
 beq ui9
 sec
 sbc #11
 sta scrv,x
 jmp ui9
: lda scrv,x
 cmp #88
 jeq ui9
 clc
 adc #11
 sta scrv,x
 jmp ui9
ui8: ldx fside                ; Hand ruht
 lda scron,x
 jeq ui9
 lda #0
 sta scrv,x
 jmp ui9
ui6: dec rept                 ; Werte: alle 4 Bilder ein Schritt
 jpl ui9
 lda #3
 sta rept
 lda k_joy
 and #8
 beq :+
 lda #2
: sec
 sbc #1
 jsr uadj
 jmp ui9
uadj: cpy #2                  ; A = +-1, Y = Zeile, X = Deck
 bne :+
 clc
 adc tem,x
 jmp settem
: cpy #3
 bne :+
 clc
 adc pit,x
 jmp setpit
: clc
 adc flt,x
 jmp setflt
upress: ldx fside
 ldy frow
 bne :+
 jmp aplay
: cpy #1
 bne :+
 lda #0
 sta scrv,x
 lda #1
 sta scron,x
 rts
: cpy #5
 bne :+
 lda mute,x                   ; 0 1 2 4 6 5 3 7 -> reihum
 tay
 lda mnext,y
 jmp setmut
: cpy #6
 bne :+
 ldy lpon,x
 lda lnext,y
 jmp doloop
: cpy #7
 bne :+
 jmp docue
: cpy #8
 bne :+
 jmp usync
: cpy #9
 bne :+
 jmp doswap
: cpy #11
 bne :+
 jsr anext
 ldx fside
 jmp aload
: rts
mnext: .byte 1,2,4,7,6,3,5,0
lnext: .byte 4,8,1,4,2,4,4,4,0
usync: jsr dosync
 bcc :+
 lda #M_SYNC
 jsr msg
: rts
urel: ldy frow                ; nur getippt: Regler auf Null
 ldx fside
 cpy #1
 beq ur1
 lda #0
 cpy #2
 bne :+
 jmp settem
: cpy #3
 bne :+
 jmp setpit
: cpy #4
 bne :+
 jmp setflt
: rts
ur1: lda #0
 sta scron,x
 rts
msg: sta msgn
 lda #250
 sta msgt
 rts
keys: ldx fside               ; losgelassene Hand
 lda adjd
 bne :+
 lda phon
 ora phon+1
 bne :+
 sta scron
 sta scron+1
: lda k_key
 beq ke9
 ldy #KN-1
: cmp ktab,y
 beq :+
 dey
 bpl :-
ke9: rts
: tya
 pha
 cmp #KN-1
 beq :+
 lda auton
 beq :+
 lda #0
 sta auton
: pla
 asl
 tay
 lda kjmp+1,y
 pha
 lda kjmp,y
 pha
 rts
ktab: .byte '1'|$80,'2'|$80,'3'|$80,'4'|$80,'Q'|$80,'W'|$80,'E'|$80,'7'|$80,'8'|$80,'9'|$80,'0'|$80,'I'|$80,'O'|$80,'P'|$80
 .byte ' '|$80,7,10,'A'|$80,'S'|$80,'K'|$80,'L'|$80,'Z'|$80,'X'|$80,','|$80,'.'|$80,3,4,'M'|$80
KN = *-ktab
kjmp: .word k0-1,k1-1,k2-1,k3-1,k4-1,k5-1,k6-1,k7-1,k8-1,k9-1,k10-1,k11-1,k12-1,k13-1
 .word doswap-1,k15-1,k16-1,k17-1,k18-1,k19-1,k20-1,k21-1,k22-1,k23-1,k24-1,k25-1,k26-1,k27-1
k0: ldx #0
 jmp aplay
k7: ldx #1
 jmp aplay
k1: ldx #0
 jmp docue
k8: ldx #1
 jmp docue
k2: ldx #0
 jmp usync
k9: ldx #1
 jmp usync
k3: ldx #0
 beq :+
k10: ldx #1
: ldy lpon,x
 lda lnext,y
 jmp doloop
k4: lda #1
 bne :+
k5: lda #2
 bne :+
k6: lda #4
: ldx #0
kmu: eor mute,x
 jmp setmut
k11: lda #1
 bne :+
k12: lda #2
 bne :+
k13: lda #4
: ldx #1
 bne kmu
k15: jsr anext
 ldx #0
 jmp aload
k16: jsr anext
 ldx #1
 jmp aload
k17: lda #<-2
 bne :+
k18: lda #2
: ldx #0
kfl: clc
 adc flt,x
 jmp setflt
k19: lda #<-2
 bne :+
k20: lda #2
: ldx #1
 bne kfl
k21: lda #<-1
 bne :+
k22: lda #1
: ldx #0
kte: clc
 adc tem,x
 jmp settem
k23: lda #<-1
 bne :+
k24: lda #1
: ldx #1
 bne kte
k25: lda xfad
 sec
 sbc #2
 bcs :+
 lda #0
: sta xfad
 rts
k26: lda xfad
 clc
 adc #2
 jmp setxf
k27: lda auton
 eor #1
 sta auton
 beq :+
autoini: lda #0               ; laufendes Deck suchen
 sta astp
 sta acnt
 sta acnt+1
 ldx #0
 lda play+1
 beq :+
 lda play
 bne :+
 inx
: stx amast
 rts
; ============================================================ Auto-DJ
auto: lda auton
 bne :+
 rts
: ldx amast
 lda astp
 bne au1
 lda ast,x                    ; 0: laeuft ueberhaupt etwas?
 beq :+
 cmp #4
 beq :+
 lda play,x
 bne :++
 lda ahi,x                    ; ein wenig Vorlauf, dann los
 beq au9
 lda #1
 sta play,x
 lda axf,x
 sta xfad
 rts
: jsr anext
 ldx amast
 jmp aload
: lda synon,x                 ; uebernommenes Tempo loslassen
 beq :+
 lda #0
 sta synon,x
: inc acnt
 bne au9
 inc acnt+1
 lda acnt+1
 cmp #9                       ; nach 46 s das naechste Lied
 bcc au9
 jsr anext
 pha
 lda amast
 eor #1
 tax
 pla
 jsr aload
 inc astp
au9: rts
axf: .byte 0,32
au1: txa
 eor #1
 tax
 lda astp
 cmp #1
 bne au2
 lda ast,x                    ; 1: Takt bekannt? dann im Gleichlauf dazu
 cmp #4
 bne :+
 lda #0                       ; abgelehnt: anderes Lied
 sta astp
 lda #8
 sta acnt+1
 rts
: lda ahi,x
 cmp #5
 bcc au9
 lda #0
 sta tem,x
 sta pit,x
 sta flt,x
 sta mute,x
 sta ps0,x
 sta ps1,x
 sta ps2,x
 sta ps3,x
 lda #32
 sta mot,x
 lda #1
 sta play,x
 jsr dosync
 lda #0
 sta acnt
 inc astp
 rts
au2: inc acnt                 ; 2: ueberblenden, 12 Bilder je Schritt
 lda acnt
 cmp #12
 bcc au9
 lda #0
 sta acnt
 lda xfad
 cpx #0
 beq :+
 cmp #32
 bcs au3
 inc xfad
 rts
: cmp #0
 beq au3
 dec xfad
 rts
au3: lda #0                   ; fertig: altes Deck aus
 stx amast
 sta astp
 sta acnt+1
 txa
 eor #1
 tax
 lda #0
 sta play,x
 rts
; ============================================================ Handys
.segment "DATA"
dph: .res 2                   ; Handy je Deck (255 keins)
phon: .res 2                  ; Handy scratcht
vote: .res 16                 ; Wunsch je Handy (255 keiner)
vcnt: .res NLIB
lwant: .res NLIB              ; Datei noch zu holen
lcur: .res 1                  ; laeuft gerade (255 nichts)
statc: .res 1
fnam: .byte "T00",$ff
.segment "CODE"
netini: ldx #15
 lda #255
: sta vote,x
 dex
 bpl :-
 sta dph
 sta dph+1
 sta lcur
 lda #0
 ldx #NLIB-1
: sta lwant,x
 dex
 bpl :-
 sta phon
 sta phon+1
 rts
clrvote: ldx #15
 lda #255
: sta vote,x
 dex
 bpl :-
 rts
; meistgewuenschtes Lied -> A, C=1
topvote: ldx #NLIB-1
 lda #0
: sta vcnt,x
 dex
 bpl :-
 ldx #15
: ldy vote,x
 cpy #NLIB
 bcs :+
 lda k_np,x
 beq :+
 lda vcnt,y
 clc
 adc #1
 sta vcnt,y
: dex
 bpl :--
 lda #0
 ldy #255
 ldx #NLIB-1
: cmp vcnt,x
 beq :+
 bcs :+
 lda vcnt,x
 pha
 txa
 tay
 pla
: dex
 bpl :--
 tya
 cmp #255
 beq :+
 sec
 rts
: clc
 rts
net: ldy #0                   ; die ersten beiden Handys bedienen die Decks
 ldx #0
: lda k_np,x
 beq :+
 txa
 sta dph,y
 iny
 cpy #2
 beq nt2
: inx
 cpx #16
 bne :--
 lda #255
: sta dph,y
 iny
 cpy #2
 bne :-
nt2: jsr k_evget
 bcc nt5
 lda k_ev+1
 cmp #20
 beq evote
 cmp #21
 beq ectl
 cmp #30
 bne nt2
 jmp elib
evote: ldx k_ev
 cpx #16
 bcs nt2
 lda k_ev+2
 beq nt2
 lda k_ev+3
 cmp #NLIB
 bcs nt2
 tay
 lda libh,y
 ora libl,y
 beq nt2
 tya
 sta vote,x
 jmp nt2
ectl: jsr econtrol
 jmp nt2
nt5: jsr lfetch
 inc statc                    ; Stand an die Deck-Handys: alle 8 Bilder eins
 lda statc
 and #7
 bne :+
 lda statc
 lsr
 lsr
 lsr
 and #1
 tax
 jmp pstat
: rts
econtrol: lda k_ev+2
 cmp #2
 bcc ec9
 ldx #0
 lda k_ev
 cmp dph
 beq :+
 inx
 cmp dph+1
 beq :+
ec9: rts
: lda auton
 beq :+
 lda #0
 sta auton
: lda k_ev+3
 cmp #14
 bcs ec9
 asl
 tay
 lda ecj+1,y
 pha
 lda ecj,y
 pha
 lda k_ev+4
 rts                          ; springt mit A = Wert, X = Deck
ecj: .word e0-1,e1-1,usync-1,e3-1,e4-1,e5-1,e6-1,e7-1,e8-1,e9-1,e10-1,doswap-1,e12-1,e13-1
e0: jmp aplay
e1: jmp docue
e3: cmp #9
 bcs :+
 tay
 lda lok,y
 beq :+
 tya
 jmp doloop
: rts
lok: .byte 1,1,1,0,1,0,0,0,1
e4: cmp #3
 bcs :+
 tay
 lda ptab2,y
 jmp kmu
: rts
e5: tay
 jmp settem
e6: tay
 jmp setpit
e7: tay
 jmp setflt
e8: jmp setxf
e9: sta scrv,x                ; Hand auf der Platte
 lda #1
 sta scron,x
 sta phon,x
 lda #15
 sta sctm,x
 rts
e10: lda #0
 sta scron,x
 sta phon,x
 rts
e12: jmp aload
e13: txa
 pha
 jsr anext
 tay
 pla
 tax
 tya
 jmp aload
; neue Datei: Nummer 8-15, Name 12
elib: lda k_ev+2
 cmp #13
 bcc el9
 lda k_ev+3
 cmp #8
 bcc el9
 cmp #NLIB
 bcs el9
 tax
 lda #0
 sta libl,x
 sta libh,x
 lda #1
 sta lwant,x
 txa
 jsr lnamp
 ldy #0
: lda k_ev+4,y
 and #127
 sta (ip),y
 iny
 cpy #12
 bne :-
el9: jmp nt2
; eine Datei nach der anderen holen
lfetch: lda lcur
 bmi lf2
 lda k_ast
 cmp #1
 beq lf9
 ldx lcur
 ldy #255
 sty lcur
 cmp #2
 bne lf8
 lda k_alen+2                 ; hoechstens 64 KB
 bne lf8
 lda k_alen
 sta libl,x
 lda k_alen+1
 sta libh,x
 ora libl,x
 beq lf8
 lda #M_NEU
 jmp msg
lf8: lda #0
 sta libl,x
 sta libh,x
 lda #M_FEHLT
 jmp msg
lf9: rts
lf2: ldx #NLIB-1
: lda lwant,x
 bne :+
 dex
 bpl :-
 rts
: stx t3
 cpx dtrk                     ; liegt gerade auf: warten, bis es kopiert ist
 bne :+
 lda ast
 cmp #1
 beq lf9
: cpx dtrk+1
 bne :+
 lda ast+1
 cmp #1
 beq lf9
: txa
 ldy #'0'
 cmp #10
 bcc :+
 sbc #10
 iny
: sty fnam+1
 clc
 adc #'0'
 sta fnam+2
 lda #0
 sta k_r
 sta k_r+1
 lda t3
 clc
 adc #$a0
 sta k_r+2
 LDW k_s,fnam
 jsr k_asset
 bcs lf9
 ldx t3
 lda #0
 sta lwant,x
 stx lcur
 rts
; Stand fuer das Handy von Deck X
pstat: lda dph,x
 jmi ps9
 stx k_sbuf+2
 lda play,x
 sta k_sbuf+3
 lda ast,x
 sta k_sbuf+4
 lda dtrk,x
 sta k_sbuf+5
 lda bten,x
 sta k_sbuf+6
 lda bten+2,x
 sta k_sbuf+7
 lda cphl,x
 sta k_sbuf+8
 lda cphh,x
 sta k_sbuf+9
 lda btl,x
 sta k_sbuf+10
 lda bth,x
 sta k_sbuf+11
 lda mute,x
 sta k_sbuf+12
 lda lpon,x
 sta k_sbuf+13
 lda synon,x
 sta k_sbuf+14
 lda xfad
 sta k_sbuf+15
 lda flt,x
 sta k_sbuf+16
 lda tem,x
 sta k_sbuf+17
 lda pit,x
 sta k_sbuf+18
 lda ps2,x
 sta k_sbuf+19
 lda ps3,x
 sta k_sbuf+20
 lda swap
 sta k_sbuf+21
 lda vulev,x
 sta k_sbuf+22
 lda dph,x
 tax
 lda #1
 ldy #21
 jmp k_send
ps9: rts
