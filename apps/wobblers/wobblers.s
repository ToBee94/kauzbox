; ============================================================ WOBBLERS - weiche Wesen lernen laufen (Kauzbau Studios)
.include "kauz.inc"
.segment "INTRO"
app_name: .byte "WOBBLERS",$ff
app_help: .byte "WESEN AUS PUNKTEN, KNOCHEN UND MUSKELN",$fe,"LERNEN LAUFEN. ZUSEHEN REICHT.",$ff
app_id: .byte 6
.include "gag.s"
.segment "PAGED"
wave: .incbin "tab_wave.bin"
moved: .incbin "tab_lgl.bin"
 .incbin "tab_lgh.bin"
tabk: .incbin "tab_k.bin"
sprbin: .incbin "spr.bin"
wald: .incbin "tab_wald.bin"
NSIM = 11
.assert wave+$400+NSIM*208 <= $5a00, error, "Programm zu lang fuer die Bitmaps"
LGL = $9000
LGH = $c000
STRIP = $060000               ; Waldkante 3 Zeilen, Boden 1 Zeile, je 4 Verschiebungen zu 832 Byte
.include "phys.s"
.include "ga.s"
.include "draw.s"
.include "view.s"
.include "race.s"
.include "edit.s"
.include "net.s"
.segment "CODE"
app_start: lda #0
 sta $d015
 jsr mktabs
 LDW ip,moved                 ; Tafeln an ihren Platz
 LDW ip2,LGL
 ldx #16
 jsr cpypg
 LDW ip2,LGH
 ldx #16
 jsr cpypg
 ldx #0
: lda sprbin,x
 sta SPR1,x
 sta SPR2,x
 lda sprbin+$100,x
 sta SPR1+$100,x
 sta SPR2+$100,x
 inx
 bne :-
 LDW ip,tabk
 LDW ip2,KLL
 ldx #4
 jsr cpypg
 jsr mkstrip                  ; braucht $6000 als Arbeitsplatz, wald muss vorher gelesen sein
 lda k_seed
 sta rnd0
 lda k_seed+1
 ora #1
 sta rnd1
 lda #16
 sta cursp
 lda #0
 sta evs
 ldx #15
: sta phsp,x
 dex
 bpl :-
 sta evals
 sta evals+1
 sta evals+2
 jsr sndinit
 jmp select
cpypg: ldy #0
: lda (ip),y
 sta (ip2),y
 iny
 bne :-
 inc ip+1
 inc ip2+1
 dex
 bne :-
 rts
; ---- Landschaftsstreifen rechnen: Phase, Zeile, Zelle
mkstrip: ldx #0
: lda wald,x
 sta $8000,x
 lda wald+$100,x
 sta $8100,x
 inx
 bne :-
 REUA STRIP
 lda #0
 sta t0                       ; Phase
ms1: lda #0
 sta t1                       ; Zeile
ms2: LDW ip,$6000
 lda t0
 sta dxl                      ; Spalte
 lda #104
 sta dxh
ms3: ldy #0
ms4: lda t1                   ; Hoehe dieser Zeile
 asl
 asl
 asl
 sty t2
 ora t2
 sta t3
 lda #0
 sta qx
 ldx dxl
 lda #4
 sta qy
ms5: jsr mspix
 asl qx
 asl qx
 ora qx
 sta qx
 inx
 dec qy
 bne ms5
 lda qx
 sta (ip),y
 iny
 cpy #8
 bne ms4
 stx dxl
 clc
 lda ip
 adc #8
 sta ip
 bcc :+
 inc ip+1
: dec dxh
 bne ms3
 LDW k_c,$6000
 LDW k_n,832
 jsr k_stash
 clc
 lda k_r
 adc #<832
 sta k_r
 lda k_r+1
 adc #>832
 sta k_r+1
 bcc :+
 inc k_r+2
: inc t1
 lda t1
 cmp #4
 bne ms2
 inc t0
 lda t0
 cmp #4
 jne ms1
 rts
mspix: lda t1                 ; X Spalte, t3 Linie 0-31 -> A Farbpaar
 cmp #3
 beq msg
 lda #23
 sec
 sbc t3
 cmp $8000,x
 bcs :+
 lda t3                       ; ein paar Augen im Wald
 cmp #15
 bne ms_1
 txa
 and #$7f
 cmp #40
 jeq ms_e
 cmp #43
 beq ms_e
ms_1: lda #1
 rts
: lda #0
 rts
ms_e: lda $8000,x
 cmp #11
 bcc ms_1
 lda #2
 rts
msg: lda t3                   ; Boden: Grashalme, Kante, Erde, Metermarken
 and #7
 cmp #2
 bcs :+
 eor #3
 cmp $8100,x
 lda #1
 bcc ms_z
 beq ms_z
 lda #0
ms_z: rts
: cmp #4
 bcs :+
 lda #1
 rts
: txa
 and #15
 bne :+
 lda #3
 rts
: txa
 eor t3
 lsr
 and $8100,x
 and #1
 beq :+
 lda #2
: rts
