; SIDIFY (app_id 4): Song rein, SID-Tune raus. Die Analyse laeuft auf dem C64: 60 Halbtoene, 50-mal je Sekunde.
; synth.s  Demo-Aufnahme erzeugen      prep.s  Aufnahme in vier halbierte Abtastraten zerlegen
; anal.s   Korrelation je Halbton      trans.s Bass, Melodie, Akkord, Schlagzeug erkennen
; noten.s  Partitur vom Handy statt eigener Analyse, zweiten SID suchen
; play.s   Spieler fuer zwei SIDs und Original-Ausgabe      disp.s  Bild
.include "kauz.inc"
.export app_start,app_gag,app_name,app_help,app_id
SCR2 = $8000                 ; VIC-Bank 2: Schirm, Sprites, Bitmap
SPRD = $8400
BMP  = $a000
TAPT = $8800                 ; 5 Tabellen je 512: Filter
SEG  = $9200
INB  = $9300
OUTB = $9500
MIXL = $9600                 ; 1200 Byte
TUNL = MIXL                  ; nach dem Vorbereiten: Frequenzen je Halbton
TUNH = MIXL+96
CSH  = $9b00                 ; Farbschatten 20 x 40
RINGA= $c000
RINGB= $cc00                ; je 1 KB
LQ   = $c400                 ; 16 Spektren zu 64
L    = $c820                 ; 60 Logarithmen, davor und dahinter 32 Nullen
INCH = $c880                 ; 1 = Ton gehoert zum Akkord
MQ   = $c900                 ; Verzoegerung: Note, Anschlag, Pegel je 16
.segment "ZEROPAGE":zeropage
p1: .res 2
p2: .res 2
acc: .res 48
ptr: .res 2
pt2: .res 2
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
s0: .res 2
s1: .res 3
s2: .res 3
pos: .res 3                  ; Sample-Position im Song (darf beim Start negativ sein)
len: .res 3
cnt: .res 2
lp: .res 1
.segment "LOWBSS"
keys: .res 1                 ; neu gedrueckte Knoepfe, werden bitweise abgearbeitet
gfxon: .res 1
base: .res 1                 ; REU-Bank des Songs: $01 Demo, $20/$30 Handy
mode: .res 1                 ; 0 SID, 1 Original, 2 SID mit Gesang vom Original
inst: .res 1
trans: .res 1                ; 0..24, 12 = unveraendert
loopf: .res 1
playing: .res 1
title: .res 24
have2: .res 1                ; Handy-Song da: Bank
upst: .res 1                 ; 0 nichts 1 laedt
upbank: .res 1
upq: .res 1                  ; Upload wartet
ttmp: .res 24
.segment "INTRO"
app_name: .byte "SIDIFY",$ff
app_help: .byte "FEUER ORIGINAL/SID  F1 VORN  F3 ENDLOS",$fe,"LI/RE KLANG  HOCH/RUNTER TON  F5 LIED",$ff
app_id: .byte 4
.include "gag.s"
.segment "CODE"
app_start: ldx #0
 txa
: sta $0200,x
 sta $0300,x
 sta $0400,x
 sta $0500,x
 sta $0600,x
 sta $0700,x
 sta L-32,x
 sta MQ,x
 inx
 bne :-
 ldx #$20
: sta 0,x
 inx
 bne :-
 lda #12
 sta trans
 lda #1
 sta loopf
 sta playing
 sta base
 lda #$ff
 sta title+20
 jsr sidtest
 jsr hinit
 jsr prepscreen
 jsr synth                   ; Demo aufnehmen (laenge -> len)
 jsr prep
 jsr stimm
 jsr settitle_demo
 jsr dispinit
 jsr playinit
 jsr rewind
; ------------------------------------------------------------ Hauptschleife
main: jsr k_frame
 jsr scroll                  ; im unteren Rand: Bild schieben, neue Spalte
 jsr heads
 jsr advance
 lda sco
 bne :+
 jsr drums
 jsr analyse
 jsr transcribe
 jmp :++
: jsr score
: jsr voices
 jsr panel
 jsr control
 jsr netrun
 jmp main
; ------------------------------------------------------------ Position
OFFO=2304
LOOK=1600
rewind: jsr hstop
 lda #<(65536-LOOK)
 sta pos
 lda #>(65536-LOOK)
 sta pos+1
 lda #$ff
 sta pos+2
 lda #1
 sta playing
 jmp trreset
advance: lda playing
 bne :+
 jmp hstop
: jsr hfsel
 bcs :+
 jsr hfeed
 bcs adv1
 bcc adv2
: lda nmon
 beq adv1
 jsr feed                    ; Original: Ring fuellen, pos wandert mit der Tonausgabe
 jmp adv2
adv1: clc
 lda pos
 adc #160
 sta pos
 bcc adv2
 inc pos+1
 bne adv2
 inc pos+2
adv2: lda pos+2
 bmi adv9
 sec
 lda pos
 sbc len
 tax
 lda pos+1
 sbc len+1
 tay
 lda pos+2
 sbc len+2
 bcc adv9
 sta pos+2
 stx pos
 sty pos+1
 jsr hstop
 lda loopf                   ; Ende: von vorn, nahtlos
 bne adv9
 lda #0
 sta playing
 jsr hush
adv9: rts
; ------------------------------------------------------------ Bedienung
control: jsr k_players
 ldx #15
 lda k_new
: ora k_pnew,x
 dex
 bpl :-
 sta keys
 lsr keys
 bcc :+
 jsr c_up
: lsr keys
 bcc :+
 jsr c_dn
: lsr keys
 bcc :+
 jsr c_insm
: lsr keys
 bcc :+
 jsr c_insp
: lsr keys
 bcc :+
 jsr c_mode
: lsr keys
 bcc :+
 jsr c_pause
: lda k_key
 cmp #7
 jeq c_rew
 cmp #8
 jeq c_loop
 cmp #9
 jeq c_song
 cmp #'R'|$80
 jeq c_rew
 cmp #'L'|$80
 jeq c_loop
 cmp #'S'|$80
 jeq c_sids
 cmp #'+'|$80
 beq c_vu
 cmp #'-'|$80
 beq c_vd
: rts
c_vu: ldx mode               ; Gesang oder Original lauter, leiser
 beq :-
 lda ovol-1,x
 cmp #7
 bcs :-
 inc ovol-1,x
 jmp hvol
c_vd: ldx mode
 beq :-
 lda ovol-1,x
 beq :-
 dec ovol-1,x
 jmp hvol
c_up: lda trans
 cmp #24
 bcs :+
 inc trans
: jmp revoice
c_dn: lda trans
 beq :-
 dec trans
 jmp revoice
c_insp: lda inst
 clc
 adc #1
 bne insto
c_insm: lda inst
 sec
 sbc #1
insto: and #3
 sta inst
 jmp setinst
c_mode: lda mode              ; reihum: SID, SID + Gesang, Original, soweit vorhanden
: tay
 ldx nextm,y
 stx t1
 txa
 jsr modeok
 lda t1
 bcs :-
c_setm: sta t1
 ldx #1
 stx mtouch
 jsr modeok
 bcs :+
 lda t1
 cmp mode
 beq :+
 sta mode
 jmp setmode
: rts
nextm: .byte 2,0,1
c_sids: lda sids             ; zweiten SID von Hand zu- oder abschalten
 eor #3
 sta sids
 lda mode                    ; Gesang mit 4 Bit braucht beide
 jsr modeok
 bcc :+
 lda #0
 sta mode
: jsr k_sidoff
 jmp setmode
c_pause: lda playing
 eor #1
 sta playing
 bne :+
 jsr hush
: rts
c_loop: lda loopf
 eor #1
 sta loopf
 rts
c_rew: jsr hush
 jmp rewind
c_song: lda base             ; Demo <-> Handy-Song
 cmp #1
 beq :+
 lda #1
 jmp usesong
: lda have2
 beq :+
 jmp usesong
: rts
; Song in Bank A abspielen
usesong: sta base
 jsr hush
 lda #0
 sta sco
 jsr slot
 bcs :+
 lda nda,x
 sta sco
: jsr stimm
 lda mode                   ; was es zu diesem Lied nicht gibt, geht nicht weiter
 jsr modeok
 bcc :+
 lda #0
 sta mode
: jsr setmode
 jsr loadlen
 lda base
 cmp #1
 beq settitle_demo
 ldx #19
: lda ttmp,x
 sta title,x
 dex
 bpl :-
 bmi stt2
settitle_demo: ldx #19
: lda tdemo,x
 sta title,x
 dex
 bpl :-
stt2: lda #1
 sta hdrdirty
 jmp rewind
tdemo: .byte "DEMO: NACHTSCHICHT  "
; Laenge steht im REU am Bankanfang
savelen: lda #$90
 .byte $2c
loadlen: lda #$91
 pha
 LDW k_c,len
 lda #0
 sta k_r
 sta k_r+1
 sta k_n+1
 lda base
 sta k_r+2
 lda #3
 sta k_n
 pla
 jmp dma
dma: sta t5                  ; wie k_fetch, aber in Stuecken, solange die Tonausgabe ueber NMI laeuft
 lda nmon
 bne :+
 lda k_n+1
 ldx k_n
 ldy t5
 jmp dmago
: lda k_n                    ; je 16 Byte
 sta cnt
 lda k_n+1
 sta cnt+1
dm1: lda cnt+1
 bne :+
 lda cnt
 beq dm9
 cmp #16
 bcs :+
 tax
 lda #0
 beq :++
: lda #0
 ldx #16
: stx t4
 ldy t5
 jsr dmago
 clc
 lda k_c
 adc t4
 sta k_c
 bcc :+
 inc k_c+1
 clc
: lda k_r
 adc t4
 sta k_r
 bcc :+
 inc k_r+1
 bne :+
 inc k_r+2
: sec
 lda cnt
 sbc t4
 sta cnt
 bcs dm1
 dec cnt+1
 jmp dm1
dm9: rts
dmago: stx $df07
 sta $df08
 lda k_c
 sta $df02
 lda k_c+1
 sta $df03
 lda k_r
 sta $df04
 lda k_r+1
 sta $df05
 lda k_r+2
 sta $df06
 lda #0
 sta $df09
 sta $df0a
 sty $df01
 rts
.include "synth.s"
.include "prep.s"
.include "anal.s"
.include "trans.s"
.include "noten.s"
.include "play.s"
.include "hifi.s"
.include "disp.s"
.include "netz.s"
.segment "RODATA"
.include "tab.inc"
.segment "PAGED"
.include "wav.inc"
KERN: .incbin "kern.bin"
