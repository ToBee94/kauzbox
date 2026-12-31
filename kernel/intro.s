; KAUZBAU-INTRO (nach Nachtfalter Ultimate) und Vorraum mit Raumcode, QR und Mitspielern. $8000-$AFFF, nach dem Start frei.
.include "kauz.inc"
.import k_init,reuok
.global intro,lobby,au_sfx,au_song,au_init
SCR=$cc00
.include "audio_nf.s"
.segment "INTRO"
eyes: .incbin "../gfx/eyes.bin"
ig_phase: .byte 0            ; 0 Augen 1 Logo tippt 2 praesentiert 3 Gag 4 vorbei
ig_t: .byte 0                ; Bilder seit Beginn der Phase
iirq: jsr au_tick
 jmp k_irqdef
vicset: lda #$3f             ; VIC-Bank 3, Schirm $CC00, Zeichen $E000, Sprites $C000
 sta $dd02
 lda #$c4
 sta $dd00
 lda #$38
 sta $d018
 lda #$08
 sta $d016
 lda #0
 sta $d020
 sta $d021
 sta $d010
 sta $d017
 sta $d01b
 sta $d01d
 sta $d025
 lda #1
 sta $d026
 lda #$cc
 sta k_scrp
 lda #0
 sta k_col
 jsr k_cls
 sei
 lda #<iirq
 sta k_irqv
 lda #>iirq
 sta k_irqv+1
 lda #$fb
 sta $d012
 lda #$1b
 sta $d011
 cli
 rts
intro: jsr au_init
 ldx #0
: lda eyes,x
 sta $c000,x
 inx
 bne :-
 jsr vicset
 lda reuok
 beq :+
 jsr reu16                   ; Z=0: 16 MB da
: bne :+
 lda #1
 sta $d020
 PRINT 10,2,7,tnoreu
 jmp hang
: lda k_hz
 cmp #1
 bne :+
 PRINT 10,2,7,tnoturbo
 PRINT 12,2,15,tnoturb2
 jsr anykey
: lda #0
 sta k_col
 jsr k_cls
 jsr k_recall
 jsr k_netstart
 lda #0
 jsr au_song
 lda #156                    ; zwei Kauzaugen
 sta $d000
 lda #192
 sta $d002
 lda #110
 sta $d001
 sta $d003
 lda #7
 sta $d027
 sta $d028
 lda #3
 sta $d01c
 sta $cff8
 sta $cff9
 sta $d015
 lda #0
 sta ig_phase
 sta ig_t
 ldx #0
in1: ldy eyS,x               ; Augen: Bild, Dauer
 bmi in2
 stx ix
 sty $cff8
 sty $cff9
 lda eyS+1,x
 jsr wt
 jcs in9
 ldx ix
 inx
 inx
 bne in1
in2: inc ig_phase
 lda #0
 sta ig_t
in3: ldx #7
 stx k_col
 ldx ig_l
 lda studio,x
 pha
 txa
 clc
 adc #12
 tay
 ldx #15
 pla
 jsr k_putc
 lda #7
 ldx #128
 jsr au_sfx
 lda #6
 jsr wt
 bcs in9
 inc ig_l
 lda ig_l
 cmp #15
 bne in3
 inc ig_phase
 lda #0
 sta ig_t
 PRINT 17,14,3,tprae
 lda #70
 jsr wt
 bcs in9
 lda #3                      ; Zwinkern
 sta $cff8
 sta $cff9
 lda #5
 jsr wt
 lda #0
 sta $cff8
 sta $cff9
 lda #20
 jsr wt
 bcs in9
 inc ig_phase                ; Gag des Programms, hoechstens 5 s
 lda #0
 sta ig_t
in4: lda #1
 jsr wt
 bcs in9
 lda gagend
 bne in9
 lda ig_t
 cmp #250
 bcc in4
in9: lda #4
 sta ig_phase
 lda #0
 sta $d015
 jmp lob0
ix: .byte 0
.global ig_l
ig_l: .byte 0                ; schon getippte Buchstaben
gagend: .byte 0
eyS: .byte 3,40,2,5,1,5,0,45,2,4,3,5,0,20,255
studio: .byte "KAUZBAU STUDIOS"
tprae: .byte "PR[SENTIERT",$ff
; Kleinere REUs spiegeln $7Fxxxx nach $FFxxxx
reu16: lda #$a5
 sta reub
 jsr sreu
 REUA $FF0800
 jsr k_stash
 lda #$5a
 sta reub
 jsr sreu
 REUA $7F0800
 jsr k_stash
 jsr sreu
 REUA $FF0800
 jsr k_fetch
 ldx #0
 lda reub
 cmp #$a5
 bne :+
 inx
: txa
 rts
sreu: LDW k_c,reub
 LDW k_n,1
 rts
reub: .byte 0
tnoreu: .byte "BITTE REU MIT 16 MB EINSCHALTEN (F2)",$ff
tnoturbo: .byte "TURBO FEHLT: F2, U64 SETTINGS,",$ff
tnoturb2: .byte "TURBO CONTROL = TURBO REGISTERS",$ff
hang: jsr k_frame
 jmp hang
anykey: jsr k_frame
 lda k_new
 and #$30
 beq anykey
 rts
; A Bilder warten und den Gag laufen lassen; C=1: Feuer
wt: sta wn
wt1: jsr k_frame
 inc ig_t
 bne :+
 dec ig_t
: jsr app_gag                ; C=1: Gag fertig (zaehlt nur in Phase 3)
 bcc :+
 lda ig_phase
 cmp #3
 bne :+
 sta gagend
: lda k_new
 and #$30
 cmp #1
 bcs wt9
 dec wn
 bne wt1
 clc
wt9: rts
wn: .byte 0
; ============================================================ Vorraum
lobby: jsr k_init
 jsr au_init
 lda k_net
 bne lob0
 jsr k_netstart
lob0: ldx #$ff
 txs
 lda #0
 sta $d015
 sta gagend
 sta k_keymode
 sta lshown
 jsr vicset
 lda #1
 jsr au_song
 lda app_name                ; Titel mittig, Ende $ff
 ldx #0
: lda app_name,x
 bmi :+
 inx
 bne :-
: stx ix
 lda #40
 sec
 sbc ix
 lsr
 tay
 lda #7
 sta k_col
 LDW k_s,app_name
 ldx #1
 jsr k_print
 LDW hp+1,app_help           ; Hilfe: Zeilen mit $fe getrennt, Ende $ff
 ldx #3
hl1: stx ix
 ldy #1
 jsr k_at
 lda #12
 sta k_col
 ldy #0
hp: lda $ffff
 inc hp+1
 bne :+
 inc hp+2
: cmp #$fe
 bcs hl2
 sty iy
 pha
 ldx ix
 tya
 clc
 adc #1
 tay
 pla
 jsr k_putc
 ldy iy
 iny
 bne hp
hl2: ldx ix
 inx
 cmp #$fe
 beq hl1
 PRINT 23,1,1,tstart
lb1: jsr k_frame
 jsr lnet
 lda k_key
 cmp #9
 bne :+
 jsr hostin
 jmp lob0
: lda k_new
 and #$30
 beq lb2
 jmp lgo
lb2: lda #0                  ; auch ein Handy darf starten
 ldx #15
: ora k_pj,x
 dex
 bpl :-
 and #16
 beq lb3
 lda lpf
 bne lb4
 jmp lgo
lb3: sta lpf
lb4: jmp lb1
lpf: .byte 1
iy: .byte 0
lgo: ldx #30
: stx ix
 lda ix                      ; Musik ausblenden
 lsr
 cmp #15
 bcc :+
 lda #15
: sei
 sta $d418
 sta $d438
 cli
 jsr k_frame
 ldx ix
 dex
 bpl :--
 sei
 lda #<k_irqdef
 sta k_irqv
 lda #>k_irqdef
 sta k_irqv+1
 cli
 jsr k_sidoff
 lda #$0b
 sta $d011
 lda #0
 sta $d015
 sta k_new
 jmp app_start
; Netzanzeige: Zustand 0 aus 1 verbindet 2 Raum
lshown: .byte 0              ; gezeigter Zustand+1
lnet: ldx k_net
 inx
 lda k_net
 bne :+
 lda k_nwhy                  ; ohne Netz zaehlt auch der Grund
 ora #$40
 tax
: cpx lshown
 jeq lnsame
 stx lshown
 jsr lclr
 ldx k_net
 cpx #1
 jeq ln1
 cpx #2
 jeq ln2
 PRINT 8,2,15,toff
 lda k_nwhy
 and #3
 cmp #1
 bne :+
 PRINT 10,2,10,te1
 PRINT 12,2,12,te1a
 PRINT 13,2,12,te1b
 PRINT 14,2,12,te1c
 PRINT 15,2,12,te1d
 jmp ln9
: cmp #2
 bne ln8
 PRINT 10,2,10,te2
 PRINT 12,2,12,te2a
 PRINT 13,2,12,te2b
 jmp ln9
ln8: ldx #0                  ; Adresse steht als ASCII im Kern
lnl: lda k_host,x
 beq lne
 sec
 sbc #32
 cmp #64
 bcc lnh
 sbc #32                     ; klein -> gross
lnh: sta lbuf,x
 inx
 cpx #30
 bcc lnl
lne: lda #$ff
 sta lbuf,x
 PRINT 10,2,7,lbuf
 PRINT 11,2,10,k_nerr
 PRINT 13,2,12,te3
 PRINT 14,2,12,te3a
ln9: PRINT 17,2,12,toff2
 rts
lbuf: .res 32,$ff
ln1: PRINT 10,2,15,tcon
 rts
lnsame: cpx #3
 beq lplay
 rts
ln2: PRINT 6,22,15,troom
 jsr bigcode
 jsr drawqr
 PRINT 21,20,12,tscan
lplay: ldx #0                ; Mitspieler
 stx ix
lp1: ldx ix
 lda k_np,x
 beq lp2
 lda k_pcol,x
 bne :+
 lda #1
: sta k_col
 lda #94
 jsr lpcell
 ldy #0
lp3: sty iy
 ldy lpi
 lda k_pname,y
 inc lpi
 ldx lpr
 pha
 lda lpc
 clc
 adc iy
 adc #1
 tay
 pla
 jsr k_putc
 ldy iy
 iny
 cpy #8
 bne lp3
 beq lp4
lp2: ldy #0
: sty iy
 tya
 pha
 lda #0
 jsr lpcell
 pla
 clc
 adc lpc
 tay
 ldx lpr
 lda #0
 jsr k_putc
 ldy iy
 iny
 cpy #9
 bne :-
lp4: inc ix
 lda ix
 cmp #16
 bne lp1
 rts
lpcell: pha                  ; Zeile/Spalte aus ix: 2 Spalten zu 8
 lda ix
 and #7
 clc
 adc #12
 sta lpr
 lda ix
 and #8
 beq :+
 lda #10
: clc
 adc #20
 sta lpc
 lda ix
 asl
 asl
 asl
 sta lpi
 ldx lpr
 ldy lpc
 pla
 jmp k_putc
lpr: .byte 0
lpc: .byte 0
lpi: .byte 0
lclr: ldx #6                 ; Zeilen 6-22 leeren
: stx ix
 ldy #0
 jsr k_at
 ldy #39
 lda #0
: sta (k_d),y
 dey
 bpl :-
 ldx ix
 inx
 cpx #23
 bne :--
 rts
; Raumcode gross: jedes Zeichen 4x8 Punkte -> 2x4 Felder, breit gezogen auf 4x4
bigcode: lda #0
 sta ix
bc1: ldx ix
 lda k_room,x
 sta bs+1
 lda #0
 sta bs+2
 ldy #3
: asl bs+1
 rol bs+2
 dey
 bne :-
 lda bs+2
 clc
 adc #>k_font
 sta bs+2
 ldy #0                      ; y = Zeichenzeile
bc2: sty iy
bs: lda $ffff,y
 sta bb
 lda ix
 asl
 asl
 adc #21
 sta bcx
 lda #4
 sta bcn
bc3: lda #0
 asl bb
 rol
 asl bb
 cmp #1
 lda #0
 bcc :+
 lda #15
: tax
 lda iy                      ; zwei Punktzeilen je Feld
 lsr
 php
 clc
 adc #7
 sta bcr
 plp
 txa
 bcs :+
 and #3
 jmp :++
: and #12
: sta bt
 ldx bcr
 ldy bcx
 jsr k_at
 ldy #0
 lda (k_d),y
 beq :+
 sec
 sbc #64
: ora bt
 clc
 adc #64
 ldx bcr
 ldy bcx
 pha
 lda #1
 sta k_col
 pla
 jsr k_putc
 inc bcx
 dec bcn
 bne bc3
 ldy iy
 iny
 cpy #8
 bne bc2
 inc ix
 lda ix
 cmp #4
 jne bc1
 rts
bb: .byte 0
bcx: .byte 0
bcn: .byte 0
bcr: .byte 0
bt: .byte 0
; QR: weisse Felder, 2x2 Punkte je Zeichen, 1 Feld Rand; Module sind schwarz
drawqr: lda #1
 sta k_col
 lda #0
 sta iy                      ; Zeichenzeile
dq1: lda #0
 sta ix
dq2: lda #0
 sta bt
 lda iy
 asl
 tay
 dey
 dey
 lda ix
 asl
 tax
 dex
 dex
 jsr qmod
 ror bt
 inx
 jsr qmod
 ror bt
 dex
 iny
 jsr qmod
 ror bt
 inx
 jsr qmod
 ror bt
 lda bt
 lsr
 lsr
 lsr
 lsr
 eor #15
 clc
 adc #64
 pha
 lda iy
 clc
 adc #6
 tax
 lda ix
 clc
 adc #1
 tay
 pla
 jsr k_putc
 inc ix
 lda k_qrs
 lsr
 adc #2
 cmp ix
 bne dq2
 inc iy
 lda k_qrs
 lsr
 adc #2
 cmp iy
 bne dq1
 rts
; Modul (X,Y) -> C (ausserhalb 0)
qmod: cpx k_qrs
 bcs qm0
 cpy k_qrs
 bcs qm0
 stx qx
 sty qy
 lda qx
 lsr
 lsr
 lsr
 sta qt
 tya
 asl
 asl
 adc qy
 adc qt
 tay
 txa
 and #7
 tax
 lda k_qr,y
 and qbit,x
 cmp #1
 ldx qx
 ldy qy
 rts
qm0: clc
 rts
qx: .byte 0
qy: .byte 0
qt: .byte 0
qbit: .byte 128,64,32,16,8,4,2,1
; Serveradresse eingeben
hostin: jsr k_netstop        ; nicht mit halber Adresse verbinden
 lda #1
 sta k_keymode
 jsr lclr
 PRINT 10,2,15,thost
 PRINT 14,2,12,thost2
 ldx #0
: lda k_host,x
 beq :+
 inx
 cpx #47
 bne :-
: stx ix
hi1: ldy #0
: sty iy
 lda k_host,y
 beq hi4
 cmp #97                     ; Kleinbuchstaben gross zeigen
 bcc hi3
 sbc #32
hi3: sec
 sbc #32
 jmp hi5
hi4: lda #0
hi5: cpy ix
 bne :+
 lda #127
: pha
 tya
 clc
 adc #2
 tay
 ldx #12
 lda #7
 sta k_col
 pla
 cpy #40
 bcs :+
 jsr k_putc
: ldy iy
 iny
 cpy #38
 bne :---
hi6: jsr k_frame
 lda k_key
 beq hi6
 bmi hi7
 cmp #6
 bne :+
 ldx ix
 beq hi1
 dec ix
 lda #0
 sta k_host-1,x
 beq hi1
: cmp #5
 bne hi6
 jsr k_keep
 lda #0
 sta k_keymode
 jmp k_netstart
hi7: ldx ix
 cpx #37
 bcs hi6
 and #$7f
 clc
 adc #32
 cmp #65                     ; klein schreiben
 bcc :+
 ora #32
: sta k_host,x
 lda #0
 sta k_host+1,x
 inc ix
 jmp hi1
tstart: .byte "FEUER = START     F5 = SERVER",$ff
troom: .byte "RAUMCODE",$ff
tscan: .byte "HANDY: QR SCANNEN",$ff
toff: .byte "KEIN SERVER VERBUNDEN",$ff
toff2: .byte "GEHT AUCH ALLEINE: FEUER",$ff
te1: .byte "DAS COMMAND INTERFACE IST AUS",$ff
te1a: .byte "IM MEN] DES ULTIMATE EINSCHALTEN:",$ff
te1b: .byte "U64: C64 AND CARTRIDGE SETTINGS",$ff
te1c: .byte "C64U: MEMORY CONFIGURATION",$ff
te1d: .byte "DANN DAS PROGRAMM NEU STARTEN",$ff
te2: .byte "IM PROGRAMM STEHT KEINE ADRESSE",$ff
te2a: .byte "F5 DR]CKEN UND ADRESSE EINGEBEN",$ff
te2b: .byte "ODER DAS PRG VOM SERVER LADEN",$ff
te3: .byte "PORT 6464 AM SERVER OFFEN?",$ff
te3a: .byte "NEUER VERSUCH L[UFT VON SELBST",$ff
tcon: .byte "RAUM WIRD GESUCHT ...",$ff
thost: .byte "SERVERADRESSE (OHNE HTTP, OHNE PORT):",$ff
thost2: .byte "RETURN = VERBINDEN",$ff
