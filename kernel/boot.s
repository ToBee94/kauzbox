; Startteil: Turbo, Kern nach $E000, Programmabbild ins REU, dann Intro
.include "kauz.inc"
.import __KERN_LOAD__,__KFONT_LOAD__,k_init,intro
.segment "HDR"
 .word $0801
.segment "STUB"
 .word sbe
 .word 2026
 .byte $9e,$32,$30,$36,$31,0
sbe: .word 0
 .assert * = 2061, error, "SYS-Adresse"
start: sei
 cld
 ldx #$ff
 txs
 lda #$2f
 sta 0
 lda #$35
 sta 1
 lda #$0b
 sta $d011
 lda #0
 sta $d020
 sta $d021
 sta $d015
 lda #$8f                    ; hoechste Stufe, Badlines aus
 sta $d031
 lda #0                      ; Tempo messen: 20480 Takte gegen CIA2
 sta $dd0e
 lda #$ff
 sta $dd04
 sta $dd05
 lda #$19
 sta $dd0e
 ldy #16
 ldx #0
: dex
 bne :-
 dey
 bne :-
 lda #0
 sta $dd0e
 sec
 lda #$ff
 sbc $dd05
 tax                         ; X = Mikrosekunden/256: 48 MHz 427 -> 1, 64 MHz 320 -> 1
 stx spd
 lda #$ff
 sec
 sbc $dd04
 cpx #1
 bne :+
 cmp #<373
 bcs :+
 lda #$8e                    ; C64 Ultimate: Stufe 14 = 48 MHz
 sta $d031
: ldx #>8192                 ; Kern an seinen Platz
 ldy #0
s1: lda __KFONT_LOAD__,y
s2: sta $e000,y
 iny
 bne s1
 inc s1+2
 inc s2+2
 dex
 bne s1
 lda #>__KFONT_LOAD__         ; Abbild muss wieder starten koennen
 sta s1+2
 lda #$e0
 sta s2+2
 lda spd
 cmp #4
 lda #48
 bcc :+
 lda #1
: sta k_hz
 LDW k_c,$0801               ; ganzes Programm sichern
 REUA $FF0801
 LDW k_n,$D000-$0801
 jsr k_stash
 ldx #0                      ; REU da?
 lda #$55
 sta $df04
 cmp $df04
 bne :+
 inx
: stx reuok
 jsr k_init
 jmp intro
spd: .byte 0
.global reuok
reuok: .byte 0
