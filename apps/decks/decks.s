; ============================================================ TWO DECKS - zwei Plattenspieler, je ein echtes SID-Lied auf einem eigenen SID (Kauzbau Studios)
.include "kauz.inc"
.segment "INTRO"
app_name: .byte "TWO DECKS",$ff
app_help: .byte "ZWEI PLATTENSPIELER, ZWEI SID-CHIPS.",$fe,"HANDYS SCRATCHEN UND LADEN .SID HOCH.",$ff
app_id: .byte 8
.include "gag.s"
; ---- Meldungen
M_KEIN = 1
M_RSID = 2
M_NTSC = 3
M_2SID = 4
M_NOPL = 5
M_MULTI = 6
M_60HZ = 7
M_DIGI = 8
M_CRASH = 9
M_SYNC = 10
M_DU = 11
M_NEU = 12
M_FEHLT = 13
.segment "RODATA"
msgtab: .word m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,m12,m13
m1: .byte "DAS IST KEINE BRAUCHBARE SID-DATEI.",$ff
m2: .byte "RSID BRAUCHT EINEN GANZEN C64. GEHT NICHT",$ff
m3: .byte "NUR F]R NTSC. HIER IST PAL.",$ff
m4: .byte "DAS LIED WILL ZWEI SIDS. HIER HAT ES EINEN",$ff
m5: .byte "DAS LIED SPIELT NUR AUF EIGENE FAUST.",$ff
m6: .byte "MEHRFACHTEMPO: ZU SCHNELL F]R DIE NADEL.",$ff
m7: .byte "L[UFT NICHT MIT 50 HERTZ. ABGELEHNT.",$ff
m8: .byte "GESAMPELTE KL[NGE KANN DIE PLATTE NICHT.",$ff
m9: .byte "DAS LIED IST ABGEST]RZT. SCHADE.",$ff
m10: .byte "NOCH KEIN TAKT GEFUNDEN. GLEICH.",$ff
m11: .byte "DU LEGST AUF. M HOLT DEN AUTO-DJ ZUR]CK.",$ff
m12: .byte "NEUE PLATTE IM REGAL.",$ff
m13: .byte "DIE DATEI KAM NICHT AN.",$ff
.segment "PAGED"
.include "optab.inc"
tex: .incbin "tex.bin"
platte: .incbin "platte.bin"
armbin: .incbin "arm.bin"
tunes: .incbin "tunes.bin"
iobuf = $9000
arec = $9100
prec = $9180
cbuf = $9200
qr = $0600
qv = $0700
.include "vm.s"
.include "ana.s"
.include "play.s"
.include "scr.s"
.include "ui.s"
.segment "RODATA"
.include "tab.inc"
.segment "DATA"
lname: .res NLIB*12
libl: .res NLIB
libh: .res NLIB
.segment "CODE"
app_start: lda #0
 sta $d015
 sta pcp
 sta eap
 jsr unpack
 jsr mkplt
 jsr mkarm
 ldx #0                       ; Fachliste des Caches: hinter dem Programm, $94-$9F, $C0-$CF
 ldy #>CACHE0
: tya
 sta slth,x
 inx
 iny
 cpy #$80
 bne :+
 ldy #$94
: cpy #$a0
 bne :+
 ldy #$c0
: cpy #$d0
 bne :---
 stx nslot
 lda #1
 sta k_keymode
 lda #255
 sta adk
 lda #0
 sta vbusy
 sta bst
 sta msgn
 sta msgk
 sta drow
 sta frow
 sta fside
 sta adjd
 jsr playini
 jsr netini
 lda #1
 sta auton
 jsr autoini
 lda #255                     ; das erste Lied ist Nummer 0
 sta atr
 sta dtrk
 sta dtrk+1
 jsr scrini
main: jsr k_frame
 lda k_frm
 sta vfr
 jsr decks
 jsr strips
 ldx #0
 jsr record
 ldx #1
 jsr record
 jsr arms
 jsr knob
 jsr vu
 jsr net
 jsr ui
 jsr auto
 jsr mixer
 jsr texts
 jsr ana
 jmp main
mkarm: ldx #0
: lda armbin,x
 sta SPR,x
 lda armbin+$100,x
 sta SPR+$100,x
 lda armbin+$200,x
 sta SPR+$200,x
 lda armbin+$300,x
 sta SPR+$300,x
 inx
 bne :-
 LDW ip,SPR                   ; gespiegelt fuer Deck B
 LDW ip2,SPR+$400
 ldx #16
mka: ldy #0
mka1: jsr mirr
 pha
 iny
 iny
 jsr mirr
 dey
 dey
 sta (ip2),y
 iny
 jsr mirr
 sta (ip2),y
 iny
 pla
 sta (ip2),y
 iny
 cpy #63
 bne mka1
 clc
 lda ip
 adc #64
 sta ip
 sta ip2
 bcc :+
 inc ip+1
 inc ip2+1
: dex
 bne mka
 rts
mirr: lda (ip),y
 sty t1
 ldy #8
: lsr
 rol t0
 dey
 bne :-
 ldy t1
 lda t0
 rts
; ---- eigene Lieder auspacken: erstes nach $9000 (Woerterbuch), die anderen dahinter
unpack: LDW ip,tunes
 LDW ip2,$9000
 lda #0
 sta t3
un1: ldy #0
 lda (ip),y
 jsr unip
 cmp #$ff
 beq un8
 cmp #$80
 bcs un4
 tax                          ; n+1 Bytes woertlich
 inx
: lda (ip),y
 sta (ip2),y
 jsr unip
 inc ip2
 bne :+
 inc ip2+1
: dex
 bne :--
 beq un1
un4: and #$7f
 clc
 adc #4
 tax
 sec
 lda ip2
 sbc (ip),y
 sta mm
 jsr unip
 lda ip2+1
 sbc (ip),y
 sta mm+1
 jsr unip
: lda (mm),y
 sta (ip2),y
 inc mm
 bne :+
 inc mm+1
: inc ip2
 bne :+
 inc ip2+1
: dex
 bne :---
 beq un1
un8: LDW k_c,$a000
 ldx t3
 bne :+
 lda #$90
 sta k_c+1
: lda #0
 sta k_r
 sta k_r+1
 sta k_n
 txa
 clc
 adc #$a0
 sta k_r+2
 lda #$10
 sta k_n+1
 jsr k_stash
 ldx t3
 txa
 asl
 tay
 lda llen0,y
 sta libl,x
 lda llen0+1,y
 sta libh,x
 LDW ip2,$a000
 inc t3
 lda t3
 cmp #8
 jne un1
 ldx #95
: lda lname0,x
 sta lname,x
 dex
 bpl :-
 ldx #7
 lda #0
: sta libl+8,x
 sta libh+8,x
 dex
 bpl :-
 rts
unip: inc ip                  ; A und C bleiben
 bne :+
 inc ip+1
: rts
.segment "PAGED"
CACHE0 = tunes
