; SIX THROATS (app_id 5): zwei SIDs singen. Je SID drei Dreiecke als Formanten, kein einziges Sample.
; stim.s Stimmapparat (NMI/IRQ)   sing.s Text, Tonhoehe, zweite Stimme   anal.s Sprachanalyse auf dem C64
; disp.s Bild   netz.s Handys   gag.s Witz im Vorspann   laute.py deutsche Laute als Formanttabellen
.include "kauz.inc"
.export app_start,app_gag,app_name,app_help,app_id
SCR2 = $8000
SPRD = $8400
BMP  = $a000
VOX  = $8900                 ; Sprachbilder der Aufnahme: hoechstens 700 zu 8 Byte
VMAX = 700
RAW  = $c000                 ; 324 Rohwerte
SB   = $c200
ZB   = $c300
YL   = $c500
YH   = $c600
ACR  = $c700                 ; 8 x 64
GL   = $c900
GH   = $c980
QQ   = $ca00
PFL  = $ca40
PFH  = $ca60
PLL  = $ca80
PLH  = $caa0
VMK  = $cb00                 ; Silbenmarken der Aufnahme
OFFO = 1024                  ; Aufnahme liegt ab hier in ihrer REU-Bank, davor und dahinter Stille
.segment "ZEROPAGE":zeropage
ptr: .res 2
pt2: .res 2
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
dog: .res 1                  ; Wachhund: zaehlt je Bild herunter, 0 = Stimmapparat schaltet sich ab
.segment "LOWBSS"
keys: .res 1                 ; neu gedrueckte Knoepfe, werden bitweise abgearbeitet
warm: .res 1
.segment "INTRO"
app_name: .byte "SIX THROATS",$ff
app_help: .byte "FEUER SINGT HOCH/TIEF TON LI/RE TEMPO",$fe,"F1 TEXT F3 ART F5 ZWEITE STIMME F7 VIB",$ff
app_id: .byte 5
.import au_init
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
 sta VOX,x
 sta VMK,x
 inx
 bne :-
 ldx #$20
: sta 0,x
 inx
 bne :-
 lda #$ff
 sta VMK
 sta VMK+1
 lda #12
 sta trans
 lda #2
 sta tempo
 lda #1
 sta phr
 sta zw
 lda #$ff
 sta crot
 jsr dispinit
 jsr engstart
 jsr setscale
 jsr start
main: jsr k_frame
 lda #6
 sta dog
 jsr sing
 jsr faces
 jsr panel
 jsr control
 jsr netrun
 jmp main
; ------------------------------------------------------------ Bedienung
control: lda warm            ; der Startknopf des Vorraums zaehlt nicht
 cmp #10
 beq :+
 inc warm
 rts
: lda pm                      ; Klaviertasten
 cmp #3
 bne ct1
 lda k_key
 beq ct1
 ldx #KEYN-1
: cmp keyt,x
 beq :+
 dex
 bpl :-
 bmi ct1
: txa
 clc
 adc #48
 jsr playkey
ct1: jsr k_players
 ldx #15
 lda k_new
: ora k_pnew,x
 dex
 bpl :-
 sta keys
 lda keys
 beq :+
 sta touched
: lsr keys
 bcc :+
 jsr c_up
: lsr keys
 bcc :+
 jsr c_dn
: lsr keys
 bcc :+
 jsr c_slow
: lsr keys
 bcc :+
 jsr c_fast
: lsr keys
 bcc :+
 jsr c_play
: lsr keys
 bcc :+
 jsr c_play
: lda k_key
 cmp #7
 beq c_text
 cmp #8
 beq c_mode
 cmp #9
 beq c_zw
 cmp #10
 jeq c_vib
 rts
c_up: lda trans
 cmp #24
 bcs :+
 inc trans
: rts
c_dn: lda trans
 beq :-
 dec trans
 rts
c_slow: lda tempo
 beq :-
 dec tempo
 rts
c_fast: lda tempo
 cmp #4
 bcs :-
 inc tempo
 rts
c_text: inc touched
 inc phr
 lda phr
 cmp #3
 bcc :+
 bne c_t0
 lda vn
 ora vn+1
 bne :+
c_t0: lda #0
 sta phr
: jmp start
c_mode: inc touched
 inc pm
 lda pm
 and #3
 sta pm
 ldx #0
 cmp #3
 bne :+
 inx
: stx k_keymode
 cpx #1
 bne :+
 lda #0
 sta playing                 ; Klavier wartet auf Tasten
 sta sylx
 rts
: jmp start
c_zw: inc touched
 ldx zw
 inx
 cpx #5
 bcc :+
 ldx #0
: stx zw
 rts
c_vib: inc touched
 ldx vib
 inx
 cpx #3
 bcc :+
 ldx #0
: stx vib
 rts
c_play: lda pm
 cmp #3
 bne :+
 lda #55
 jmp playkey
: lda playing
 bne :+
 jmp start
: lda #0
 sta playing
 sta loopt
 rts
; zwei Oktaven wie auf einem Klavier: unten Z S X D ... oben Q 2 W 3 ...
keyt: .byte 'Z'|$80,'S'|$80,'X'|$80,'D'|$80,'C'|$80,'V'|$80,'G'|$80,'B'|$80,'H'|$80,'N'|$80,'J'|$80,'M'|$80
 .byte 'Q'|$80,'2'|$80,'W'|$80,'3'|$80,'E'|$80,'R'|$80,'5'|$80,'T'|$80,'6'|$80,'Y'|$80,'7'|$80,'U'|$80,'I'|$80
KEYN=*-keyt
.include "stim.s"
.include "sing.s"
.include "anal.s"
.include "disp.s"
.include "netz.s"
.segment "RODATA"
.include "tab.inc"
BILD: .incbin "bild.bin"
FARBE: .incbin "farbe.bin"
SPR: .incbin "spr.bin"
.segment "PAGED"
.include "pag.inc"
