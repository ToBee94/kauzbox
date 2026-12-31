; ============================================================ Akte, Notizbuch, Stadtplan, Prozess, Handys
; grosse Schrift aus Viertelfeldern: X Zeile, Y Spalte, k_s Text; 2x4 Zeichen je Buchstabe
.segment "BSS"
bgx: .res 1
bgy: .res 1
bgi: .res 1
bgr: .res 1
bgc: .res 1
glb: .res 8
mrk: .res 8
.segment "CODE"
.macro BIG r,c,col,adr
 lda #col
 sta k_col
 LDW k_s,adr
 ldx #r
 ldy #c
 jsr big
.endmacro
big: stx bgx
 sty bgy
 lda #0
 sta bgi
bg1: ldy bgi
 lda (k_s),y
 bpl :+
 rts
: sta p1
 lda #0
 sta p1+1
 .repeat 3
 asl p1
 rol p1+1
 .endrepeat
 lda p1+1
 clc
 adc #>k_font
 sta p1+1
 ldy #7
: lda (p1),y
 sta glb,y
 dey
 bpl :-
 lda #0
 sta bgr
bg2: lda #0
 sta bgc
bg3: lda bgr
 asl
 tay
 lda glb+1,y
 asl
 lda #0
 rol
 sta q0
 lda glb+1,y                 ; unten rechts
 asl
 asl
 asl
 lda q0
 rol
 sta q0
 lda glb,y                   ; oben links, rechts
 asl
 lda #0
 rol
 sta q1
 lda glb,y
 asl
 asl
 asl
 lda q1
 rol
 sta q1                      ; 2=links 1=rechts
 tax
 lda qmapo,x
 ldx q0
 ora qmapu,x
 pha
 lda glb,y                   ; naechste zwei Punkte
 asl
 asl
 asl
 asl
 sta glb,y
 lda glb+1,y
 asl
 asl
 asl
 asl
 sta glb+1,y
 lda bgy
 clc
 adc bgc
 tay
 lda bgx
 clc
 adc bgr
 tax
 pla
 ora #64
 jsr k_putc
 inc bgc
 lda bgc
 cmp #2
 bne bg3
 inc bgr
 lda bgr
 cmp #4
 bne bg2
 inc bgy
 inc bgy
 inc bgi
 jmp bg1
qmapo: .byte 0,2,1,3
qmapu: .byte 0,8,4,12
.macro LINE col,r             ; fertige Zeile lin ausgeben
 lda #col
 ldx #r
 jsr lout
.endmacro
; ------------------------------------------------------------ die Akte
casepage: lda #0
 jsr setmode
 BIG 1,2,10,tmord
 jsr lnew
 ADDS tfall
 lda casen
 ldx casen+1
 jsr k_dec
 ldy #0
: iny
 lda k_num-1,y
 beq :-
 tya
 clc
 adc #<(k_num-1)
 ldy #>(k_num-1)
 jsr ladd
 lda #20
 jsr lshift
 lda #15
 ldx #2
 jsr loutr
 jsr lnew
 lda #20
 sta lpos
 MOVW mt,foundt
 jsr clock
 lda #255
 sta tbuf+5
 ADDS tbuf
 ADDS tuhr
 lda #12
 ldx #4
 jsr loutr
 jsr lnew
 ADDS topf
 ldx VV
 ADDL nname
 ADDS tkomma
 ldy VV
 ldx job,y
 ADDL njob
 LINE 1,8
 jsr lnew
 ADDS tort
 ldx RR
 ADDL nplace
 LINE 1,10
 jsr lnew
 ADDS tbef
 ldx weap
 dex
 ADDL nwund
 LINE 1,12
 jsr lnew
 ADDS tgef
 ldx FI
 ADDL nname
 LINE 1,14
 jsr lnew
 ADDS tband
 MOVW mt,T0
 jsr clock
 lda #255
 sta tbuf+5
 ADDS tbuf
 ADDS tbis
 MOVW mt,T1
 jsr clock
 lda #255
 sta tbuf+5
 ADDS tbuf
 ADDS tkap
 LINE 10,16
 PRINT 18,2,15,tcs1
 PRINT 19,2,15,tcs2
 PRINT 22,2,7,tcsf
 lda #$61                    ; das Opfer, doppelt gross
 sta SCR+$3f8
 lda VV
 and #15
 tax
 lda dress,x
 sta $d027
 lda #30
 sta $d000
 lda #67
 sta $d001
 lda #0
 sta $d010
 lda #1
 sta $d010
 sta $d01d
 sta $d017
 sta $d015
: jsr k_frame
 jsr net
 lda k_key
 cmp #5
 beq :+
 lda k_new
 and #48
 beq :-
: lda VV
 sta fol
 lda T0                      ; Band auf fuenf Minuten vor der Tat
 sec
 sbc #30
 sta pos
 lda T0+1
 sbc #0
 sta pos+1
 asl pos
 rol pos+1
 asl pos
 rol pos+1
 rts
loutr: sta k_col              ; nur ab Spalte 20
 LDW k_s,lin+20
 ldy #20
 jmp k_print
lshift: sta tmp              ; Zeile um A nach rechts
 ldx #39
: txa
 sec
 sbc tmp
 bcc :+
 tay
 lda lin,y
 sta lin,x
 lda #0
 sta lin,y
 dex
 bpl :-
: rts
tmord: .byte "MORD.",$ff
tfall: .byte "FALL NR. ",$ff
tuhr: .byte " UHR",$ff
tkomma: .byte ", ",$ff
topf: .byte "  OPFER     ",$ff
tort: .byte "  FUNDORT   ",$ff
tbef: .byte "  ",$ff
tgef: .byte "  GEFUNDEN  VON ",$ff
tband: .byte "  BAND VON ",$ff
tbis: .byte " BIS ",$ff
tkap: .byte " BESCH[DIGT",$ff
tcs1: .byte "ACHT LEUTE WAREN VERD[CHTIG.",$ff
tcs2: .byte "DU HAST EINE FERNBEDIENUNG.",$ff
tcsf: .byte "FEUER = BAND EINLEGEN",$ff
; ------------------------------------------------------------ Notizbuch: acht Karten
notebook: lda #0
 jsr setmode
 lda #0
 sta popup
 lda k_joy
 sta k_new
nb0: jsr nbdraw
nb1: jsr k_frame
 jsr net
 bcs nb0                     ; neue Stimmen
 lda k_key
 cmp #9
 bne :+
 jmp nback
: cmp #10
 bne :+
 jsr planpage
 jmp nback
: cmp #5
 beq nfire
 lda k_new
 beq nb1
 and #48
 bne nfire
 lda popup
 bne npop
 lda k_new                   ; Karte waehlen
 ldx csel
 lsr
 bcc :+
 cpx #2
 bcc nb1
 cpx #8
 bcc nup
 ldx #6
 bne nset
nup: dex
 dex
 jmp nset
: lsr
 bcc :+
 cpx #8
 bcs nb1
 inx
 inx
 cpx #9
 bcc nset
 ldx #8
 bne nset
: lsr
 bcc :+
 dex
 bpl nset
 bmi nb1
: inx
 cpx #11
 bcs nb1
nset: stx csel
 jsr sfxtick
 jmp nb0
npop: ldx psel
 lda k_new
 lsr
 bcs npx
 lsr
 bcs npx
 lsr
 bcc :+
 dex
 bmi npx
 bpl nps
: inx
 cpx #4
 jcs nb1
nps: stx psel
 jsr sfxtick
 jmp nb0
npx: lda #0
 sta popup
 jmp nb0
nfire: lda popup
 bne npf
 ldx csel
 cpx #8
 beq nback
 cpx #9
 bne :+
 jsr casepage
 jmp tape
: cpx #10
 bne :+
 jsr planpage
 jmp nback
: lda #1
 sta popup
 lda #0
 sta psel
 jsr sfxtick
 jmp nb0
nback: jsr tapeback
 ldx #$ff
 txs
 jmp tloop
npf: ldx psel
 beq pf0
 dex
 beq pf1
 dex
 beq pf2
 lda csel                    ; anklagen
 sta accu
 jmp trial
pf0: lda TC                  ; zur Aussage spulen: zwei Minuten davor
 sec
 sbc #6
 sta pos
 lda TC+1
 sbc #0
 sta pos+1
 asl pos
 rol pos+1
 asl pos
 rol pos+1
pf1: ldx csel
 lda sus,x
 sta fol
 jsr tapeback
 jsr load
 jsr camjump
 ldx #$ff
 txs
 jmp tloop
pf2: ldx csel
 lda mrk,x
 eor #1
 sta mrk,x
 jmp npx
; Karten zeichnen
nbdraw: lda #0
 sta $d010
 sta $d01d
 sta $d017
 sta k_col
 jsr k_cls
 jsr lnew
 inc lpos
 ADDS tfrag
 MOVW mt,TC
 jsr clock
 lda #255
 sta tbuf+5
 ADDS tbuf
 ADDS tfrag2
 LINE 7,0
 ldx #0
nc1: stx j
 txa                         ; Portraet
 asl
 tay
 txa
 lsr
 tax
 lda cpy_y,x
 sta $d001,y
 lda j
 and #1
 beq :+
 lda #160
: clc
 adc #28
 sta $d000,y
 ldx j
 ldy sus,x
 lda kind,y
 ora #$46
 sta SCR+$3f8,x
 tya
 and #15
 tay
 lda dress,y
 sta $d027,x
 txa                         ; Rahmen fuer die Auswahl
 lsr
 tay
 lda crow,y
 sta row
 txa
 and #1
 beq :+
 lda #20
: sta scol
 cpx csel
 bne nc2
 lda #7
 sta k_col
 lda #95
 ldx row
 inx
 ldy scol
 jsr k_putc
 lda #95
 ldx row
 inx
 inx
 ldy scol
 jsr k_putc
nc2: ldy j                   ; Name
 ldx sus,y
 lda nname_l,x
 sta k_s
 lda nname_h,x
 sta k_s+1
 ldy j
 lda #1
 cpy csel
 bne :+
 lda #7
: jsr ctext
 ldy j
 lda mrk,y
 beq :+
 lda #2
 sta k_col
 lda #'?'
 ldx row
 pha
 lda scol
 clc
 adc #3
 tay
 pla
 jsr k_putc
: ldy j
 ldx sus,y
 lda job,x
 tax
 lda njob_l,x
 sta k_s
 lda njob_h,x
 sta k_s+1
 inc row
 lda #12
 jsr ctext
 ldy j                       ; Aussage
 ldx sst,y
 cpx #57
 bcc :+
 ldx #56
: lda nplace_l,x
 sta k_s
 lda nplace_h,x
 sta k_s+1
 inc row
 lda #14
 jsr ctext
 sty q0                      ; Anfuehrungszeichen (Y = Laenge)
 lda scol
 clc
 adc #3
 tay
 ldx row
 lda #2
 jsr k_putc
 lda scol
 clc
 adc #4
 adc q0
 tay
 ldx row
 lda #2
 jsr k_putc
 inc row                     ; Stempel
 ldy j
 lda evd,y
 sta q2
 ldx #0
 lda scol
 clc
 adc #4
 sta q1
nst1: lsr q2
 bcc nst3
 stx q0
 lda stl,x
 sta k_s
 lda sth,x
 sta k_s+1
 lda stc,x
 sta k_col
 lda q1
 cmp #36
 bcc :+
 lda #34
: tay
 ldx q0
 cpx #5                      ; Streit steht rechts neben dem Beruf
 bne :+
 lda scol
 clc
 adc #16
 tay
 ldx row
 dex
 dex
 jsr k_print
 jmp nst4
: ldx row
 jsr k_print
 tya                         ; Laenge
 clc
 adc q1
 adc #1
 sta q1
nst4: ldx q0
nst3: inx
 cpx #6
 bne nst1
 dec row                     ; Stimmen der Handys als Punkte neben dem Namen
 dec row
 dec row
 lda scol
 clc
 adc #19
 sta q1
 ldx #0
nv1: lda k_np,x
 beq nv2
 lda vote,x
 cmp j
 bne nv2
 stx q0
 lda k_pcol,x
 sta k_col
 lda q1
 dec q1
 tay
 ldx row
 lda #94
 jsr k_putc
 ldx q0
nv2: inx
 cpx #16
 bne nv1
 ldx j
 inx
 cpx #8
 jne nc1
 lda #255
 sta $d015
 lda popup
 bne nbp
 ldx #0                      ; unten: drei Wege hinaus
: stx q0
 lda bnl,x
 sta k_s
 lda bnh,x
 sta k_s+1
 ldy bnc,x
 lda #12
 sta k_col
 txa
 clc
 adc #8
 cmp csel
 bne :+
 lda #7
 sta k_col
: ldx #22
 jsr k_print
 ldx q0
 inx
 cpx #3
 bne :--
 PRINT 24,1,11,tnbh
 rts
nbp: ldx #0
: stx q0
 lda ppl,x
 sta k_s
 lda pph,x
 sta k_s+1
 ldy ppc,x
 lda #12
 sta k_col
 cpx psel
 bne :+
 lda #7
 cpx #3
 bne nbp2
 lda #2
nbp2: sta k_col
: ldx #22
 jsr k_print
 ldx q0
 inx
 cpx #4
 bne :--
 ldx psel
 lda phl,x
 sta k_s
 lda phh,x
 sta k_s+1
 lda #15
 sta k_col
 ldx #24
 ldy #1
 jmp k_print
ctext: sta k_col
 lda scol
 clc
 adc #4
 tay
 ldx row
 jmp k_print
crow: .byte 2,7,12,17
cpy_y: .byte 69,109,149,189
stl: .byte <s0,<s1,<s2,<s3,<s4,<s5
sth: .byte >s0,>s1,>s2,>s3,>s4,>s5
stc: .byte 2,5,10,8,5,4
s0: .byte "L]GE",$ff
s1: .byte "WAHR",$ff
s2: .byte "WAFFE",$ff
s3: .byte "ORT",$ff
s4: .byte "ALIBI",$ff
s5: .byte "ZOFF",$ff
bnl: .byte <b0,<b1,<b2
bnh: .byte >b0,>b1,>b2
bnc: .byte 2,17,28
b0: .byte "ZUM BAND",$ff
b1: .byte "AKTE",$ff
b2: .byte "STADTPLAN",$ff
ppl: .byte <pt0,<pt1,<pt2,<pt3
pph: .byte >pt0,>pt1,>pt2,>pt3
ppc: .byte 1,11,22,31
pt0: .byte "PR]FEN",$ff
pt1: .byte "VERFOLGEN",$ff
pt2: .byte "MERKEN",$ff
pt3: .byte "ANKLAGEN",$ff
phl: .byte <ph0,<ph1,<phz,<ph3
phh: .byte >ph0,>ph1,>phz,>ph3
ph0: .byte "BAND ZUR AUSSAGE SPULEN UND HINSEHEN",$ff
ph1: .byte "KAMERA H[NGT SICH AN DIESE PERSON",$ff
phz: .byte "FRAGEZEICHEN SETZEN ODER WEGNEHMEN",$ff
ph3: .byte "NUR EIN VERSUCH. DANN GIBT ES RECHT.",$ff
tfrag: .byte "WO WARST DU UM ",$ff
tfrag2: .byte " UHR?",$ff
tnbh: .byte "EINER: L]GE + WAFFE + ORT = T[TER",$ff
; ------------------------------------------------------------ Stadtplan waehrend der Ermittlung
planpage: jsr planinit
 lda #2
 jsr setmode
 lda #$a0
 sta k_bmp
 lda cam+1                   ; Haus unter der Kamera
 sta tmp+1
 lda cam
 clc
 adc #160
 bcc :+
 inc tmp+1
: ldx #0
: sec
 sbc #64
 tay
 lda tmp+1
 sbc #1
 bcc :+
 sta tmp+1
 tya
 inx
 bne :-
: cpx #8
 bcc :+
 ldx #7
: stx bsel
 jsr pltext
pp1: jsr load
 jsr k_frame
 jsr plandraw
 jsr plmark
 jsr net
 MOVW mt,t
 jsr clock
 lda #0
 sta tbuf+8
 LDW k_s,tbuf
 lda #255
 sta tbuf+8
 ldx #1
 ldy #30
 jsr k_bmprint
 lda k_key
 cmp #9
 bcs pp9
 lda k_joy
 and #3
 beq pp3
 lda #24
 sta q0
 lda k_joy
 lsr
 bcs :+
 jsr rew
 jmp pp3
: jsr fwd
pp3: lda k_new
 ldx bsel
 and #4
 beq :+
 dex
 bpl pp4
: lda k_new
 and #8
 beq :+
 inx
 cpx #8
 bcs :+
pp4: stx bsel
 jsr sfxtick
 jsr pltext
: lda k_new
 and #48
 beq pp1
 ldx bsel                    ; Kamera dorthin
 lda bxl,x
 sta cam
 lda bxh,x
 sta cam+1
 lda #255
 sta fol
 jsr camcl
pp9: rts
plmark: ldx bsel             ; Dachzeile des gewaehlten Hauses hell
 txa
 asl
 asl
 adc bsel
 tax
 ldy #4
: lda #$17
 sta planscr+19*40,x
 sta planscr+20*40,x
 inx
 dey
 bpl :-
 rts
pltext: lda bsel             ; sechs Raeume des Hauses
 asl
 sta tmp
 asl
 adc tmp
 sta n
 lda #0
 sta cnt
plt1: jsr lnew
 ldx n
 ADDL nplace
 lda #255
 sta lin+18
 lda cnt
 lsr
 clc
 adc #22
 tax
 lda cnt
 lsr
 ldy #1
 bcc :+
 ldy #21
: LDW k_s,lin
 jsr k_bmprint
 inc n
 inc cnt
 lda cnt
 cmp #6
 bne plt1
 LDW k_s,tplan
 ldx #1
 ldy #1
 jsr k_bmprint
 LDW k_s,tplan2
 ldx #3
 ldy #1
 jmp k_bmprint
tplan: .byte "STADTPLAN",$ff
tplan2: .byte "LINKS/RECHTS HAUS  HOCH/RUNTER SPULEN",$ff
; Anzeige waehrend der Aufnahme
rdtext: lda #$a0
 sta k_bmp
 lda #0
 sta simdone
 LDW k_s,trd1
 ldx #1
 ldy #1
 jsr k_bmprint
 LDW k_s,trd2
 ldx #22
 ldy #1
 jsr k_bmprint
 LDW k_s,trd3
 ldx #23
 ldy #1
 jsr k_bmprint
 LDW k_s,trd4
 ldx #4
 ldy #1
 jsr k_bmprint
 ldx #39
 lda #$70
: sta planscr+40,x
 sta planscr+22*40,x
 dex
 bpl :-
 lda #$20
 sta planscr+40+38
 ldx #37
 lda #$c0
: sta planscr+4*40,x
 dex
 bpl :-
 rts
rdnum: MOVW mt,t
 jsr clock
 lda #255
 sta tbuf+5
 LDW k_s,tbuf
 ldx #1
 ldy #30
 jsr k_bmprint
 LDW k_s,trec
 lda k_frm
 and #16
 beq :+
 LDW k_s,trec2
: ldx #1
 ldy #38
 jsr k_bmprint
 lda ntalk
 ldx ntalk+1
 jsr k_dec
 ldx #22
 ldy #13
 jsr k_bmprint
 lda nquar
 ldx nquar+1
 jsr k_dec
 ldx #22
 ldy #33
 jsr k_bmprint
 lda t
 ldx t+1
 jsr k_dec
 ldx #23
 ldy #13
 jsr k_bmprint
 MOVW mt,t                   ; Balken
 jsr tcol
 cpy rcol
 beq rn9
 sty rcol
rn1: tya
 pha
 tax
 lda #96+6
 sta tbuf
 lda #255
 sta tbuf+1
 LDW k_s,tbuf
 ldx #24
 jsr k_bmprint
 pla
 tay
 lda #$20
 sta planscr+24*40,y
rn9: rts
rcol: .byte 0
trd1: .byte "ALIBI-REKORDER      TAG 1",$ff
trd2: .byte "GESPR[CHE:          STREIT:",$ff
trd3: .byte "TICK:               VON 8640 X 64 LEUTE",$ff
trd4: .byte "ALLES WIRD AUFGEZEICHNET. FAST ALLES.",$ff
trec: .byte 0,$ff
trec2: .byte 92,$ff
; ------------------------------------------------------------ Prozess: die fehlenden Minuten, dann das Urteil
trial: lda #2
 jsr sendstage
 lda #1
 sta nohide
 jsr setmode
 lda MM
 sta fol
 jsr mklabel
 lda T0
 sec
 sbc #14
 sta pos
 lda T0+1
 sbc #0
 sta pos+1
 asl pos
 rol pos+1
 asl pos
 rol pos+1
 lda #0
 sta ph2
 sta msgt
 jsr load
 jsr camjump
tr1: jsr load
 jsr camera
 jsr focus
 jsr lblpos
 jsr prepare
 jsr sound
 lda #6
 sta mstate
 jsr hud
 jsr net
 jsr k_frame
 jsr commit
 ldx ph2                     ; Kommentar
 lda t
 sec
 sbc killt
 sta tmp
 lda t+1
 sbc killt+1
 bcs tr2
 ldx #0
 stx $d020
 LDW msgp,ttr1
 jmp tr3
tr2: lda ph2
 bne :+
 inc ph2
 jsr sfxkill
: LDW msgp,ttr2
 lda tmp
 cmp #14
 bcs tr9
 ldx #0
 cmp #2
 bcs :+
 ldx #2
: stx $d020
tr3: lda #4
 sta msgt
 lda #1
 sta q0
 jsr fwd
 lda k_new
 and #48
 beq tr1
tr9: lda #0
 sta $d020
 sta nohide
 jsr k_sidoff
; Urteil
 lda #0
 jsr setmode
 ldx accu
 lda sus,x
 cmp MM
 beq won
 BIG 1,2,2,tfalsch
 jsr lnew
 inc lpos
 inc lpos
 ldx accu
 ldy sus,x
 tya
 tax
 ADDL nname
 ADDS tunsch
 LINE 15,7
 PRINT 8,2,15,tunsch2
 jmp ur1
won: BIG 1,2,13,trichtig
 PRINT 7,2,15,trecht
ur1: jsr lnew
 ADDS tes
 ldx MM
 ADDL nname
 ADDS tkomma
 ldy MM
 ldx job,y
 ADDL njob
 LINE 1,11
 jsr lnew
 ADDS tmot
 ldy MM
 ldx rea,y
 ADDL nmot
 LINE 1,12
 jsr lnew
 ADDS twaf
 ldx weap
 ADDL nitem
 ADDS tum
 MOVW mt,killt
 jsr clock
 lda #255
 sta tbuf+5
 ADDS tbuf
 LINE 1,13
 ldx #7                      ; Beweise gegen den Taeter
: lda sus,x
 cmp MM
 beq :+
 dex
 bpl :-
: stx q2
 lda evd,x
 ldy #0
 lsr
 bcc :+
 iny
: lsr
 lsr
 bcc :+
 iny
: lsr
 bcc :+
 iny
: tya
 clc
 adc #'0'
 sta tbew+11
 PRINT 15,2,14,tbew
 jsr lnew                    ; wer am Handy lag richtig?
 ADDS thand
 lda #0
 sta n
 ldx #0
uv1: stx q0
 lda k_np,x
 beq uv2
 lda vote,x
 cmp q2
 bne uv2
 lda q0
 asl
 asl
 asl
 tay
 ldx lpos
 lda #8
 sta cnt
: lda k_pname,y
 beq :+
 cpx #39
 bcs :+
 sta lin,x
 inx
 iny
 dec cnt
 bne :-
: inx
 cpx #40
 bcc :+
 ldx #39
: stx lpos
 inc n
uv2: ldx q0
 inx
 cpx #16
 bne uv1
 lda n
 beq :+
 LINE 3,17
: jsr sendres
 lda MM                      ; Taeter doppelt gross
 tax
 lda kind,x
 ora #$46
 sta SCR+$3f8
 txa
 and #15
 tax
 lda dress,x
 sta $d027
 lda #30
 sta $d000
 lda #170
 sta $d001
 lda #1
 sta $d010
 sta $d01d
 sta $d017
 sta $d015
 PRINT 22,2,7,tnext
ur9: jsr k_frame
 jsr net
 lda k_new
 and #48
 beq ur9
 inc casen
 bne :+
 inc casen+1
: lda #0
 sta force
 sta force+1
 jmp newcase
ttr1: .byte "WAS DAS BAND VERSCHWIEGEN HAT ...",$ff
ttr2: .byte "SO WAR DAS ALSO.",$ff
trichtig: .byte "RICHTIG",$ff
tfalsch: .byte "FALSCH",$ff
trecht: .byte "DIE STADT SCHL[FT WIEDER. FAST.",$ff
tunsch: .byte " WAR UNSCHULDIG,",$ff
tunsch2: .byte "IST JETZT ABER STADTBEKANNT.",$ff
tes: .byte "  T[TER   ",$ff
tmot: .byte "  MOTIV   ",$ff
twaf: .byte "  WAFFE   ",$ff
tum: .byte " UM ",$ff
tbew: .byte "DU HATTEST 0 VON 3 BEWEISEN.",$ff
thand: .byte "  RICHTIG LAGEN: ",$ff
tnext: .byte "FEUER = N[CHSTER FALL",$ff
; ============================================================ Handys
clrvote: ldx #15
 lda #255
: sta vote,x
 dex
 bpl :-
 ldx #7
 lda #0
: sta mrk,x
 dex
 bpl :-
 rts
; Ereignisse abholen. C=1: Stimmen haben sich geaendert
net: lda #0
 sta vdirty
net1: jsr k_evget
 bcc net9
 lda k_ev+1
 cmp #1
 bne net1
 ldx k_ev
 cpx #16
 bcs net1
 lda k_ev+3
 cmp #8
 bcc :+
 lda #255
: sta vote,x
 lda #1
 sta vdirty
 bne net1
net9: lda vdirty
 beq nete
 ldx #15
: lda vote,x
 sta k_sbuf+2,x
 dex
 bpl :-
 lda #14
 ldy #16
 jsr sendall
 jsr sfxtick
 sec
 rts
nete: clc
 rts
sendall: sta tmp+2           ; A Art, Y Laenge, an alle; wartet kurz, wenn gerade etwas unterwegs ist
 sty tmp+3
 lda #60
 sta cnt
: lda k_net
 cmp #2
 bne :+
 lda tmp+2
 ldx #255
 ldy tmp+3
 jsr k_send
 bcc :+
 jsr k_pump
 dec cnt
 bne :-
: rts
sendstage: sta k_sbuf+2
 lda #16
 ldy #1
 jmp sendall
; Uhrzeit mt als zwei Bytes nach k_sbuf+2+Y
stime: tya
 pha
 jsr clock
 pla
 tay
 lda clkh
 sta k_sbuf+2,y
 lda clkm
 sta k_sbuf+3,y
 iny
 iny
 rts
sendcase: lda casen
 sta k_sbuf+2
 lda casen+1
 sta k_sbuf+3
 ldx VV
 stx k_sbuf+4
 lda job,x
 sta k_sbuf+5
 lda RR
 sta k_sbuf+6
 lda weap
 sta k_sbuf+7
 ldy #6
 MOVW mt,TC
 jsr stime
 MOVW mt,foundt
 jsr stime
 lda FI
 sta k_sbuf+2,y
 iny
 MOVW mt,T0
 jsr stime
 MOVW mt,T1
 jsr stime
 lda #10
 jsr sendall
 jsr snwait
 ldx #0
 ldy #0
: lda sus,x
 sta k_sbuf+2,y
 stx tmp
 tax
 lda job,x
 sta k_sbuf+3,y
 ldx tmp
 lda sst,x
 sta k_sbuf+4,y
 iny
 iny
 iny
 inx
 cpx #8
 bne :-
 lda #11
 jsr sendall
 jsr snwait
; Hinweise: Art, a, b, Stunde, Minute. 1 a hat Motiv b, 2 a trug um .. Ding b, 3 a luegt, 4 a war es nicht, 5 jemand ging ins Haus b
 ldy #0
 lda #2
 ldx K1
 jsr hnt
 lda weap
 jsr hb
 ADDI mt,wtk,300
 jsr stime
 lda #1
 ldx MM
 jsr hnt
 ldx MM
 lda rea,x
 jsr hb
 jsr h0
 lda #3
 ldx D1
 jsr hnt
 lda #0
 jsr hb
 jsr h0
 lda #4
 ldx N1
 jsr hnt
 lda #0
 jsr hb
 jsr h0
 lda #2
 ldx MM
 jsr hnt
 lda weap
 jsr hb
 ADDI mt,wtm,390
 jsr stime
 lda #4
 ldx K2
 jsr hnt
 lda #0
 jsr hb
 jsr h0
 lda #5
 ldx #255
 jsr hnt
 lda BB
 jsr hb
 MOVW mt,T0
 jsr stime
 lda #3
 ldx MM
 jsr hnt
 lda #0
 jsr hb
 jsr h0
 lda #12
 jsr sendall
snwait: ldx #3
: txa
 pha
 jsr k_frame
 pla
 tax
 dex
 bne :-
 rts
h0: lda #0
 jsr hb
hb: sta k_sbuf+2,y
 iny
 rts
hnt: jsr hb
 txa
 jmp hb
sendres: ldx accu            ; angeklagt, Taeter, Motiv, Waffe, richtig?
 lda sus,x
 sta k_sbuf+2
 cmp MM
 beq :+
 lda #0
 beq :++
: lda #1
: sta k_sbuf+6
 ldx MM
 stx k_sbuf+3
 lda rea,x
 sta k_sbuf+4
 lda weap
 sta k_sbuf+5
 lda q2
 sta k_sbuf+7
 lda #15
 ldy #6
 jmp sendall
