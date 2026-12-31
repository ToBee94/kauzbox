; HOME STREET '85 - mit dem BMX durch die eigene Strasse
.include "kauz.inc"
VT=$2D00
.segment "INTRO"
app_name: .byte "HOME STREET '85",$ff
app_help: .byte "ZEITUNGEN AUSTRAGEN, BIS DIE",$fe,"LATERNEN BRENNEN. DEINE STRASSE!",$ff
app_id: .byte 9
.include "gag.inc"
.include "gen.inc"
.include "fill.inc"
.include "../planet/disp.inc"
.include "mathe.inc"
.include "bild.inc"
.include "szene.inc"
.include "szene2.inc"
.segment "CODE"
app_start: jmp start
himmel=VT+$500
; Himmel und Wiese fuer den Stand der Uhr
hell: lda clock+1
 lsr
 sta t0
 lda #128                    ; Uhr 0: Zeile 0 = Stufe 128-?; spaeter dunkler
 sec
 sbc t0
 tax
 ldy #0
: lda himmel,x
 sta bgr,y
 inx
 iny
 cpy #HZ+1
 bne :-
 lda clock+1
 rol
 rol
 rol
 and #3
 sta t0                      ; 0-3 Abzug
 ldx #0
: txa
 lsr
 lsr
 lsr
 lsr
 clc
 adc #1+3
 sec
 sbc t0
 cmp #8
 bcc :+
 lda #7
: ora #10*8
 sta bgr,y
 iny
 inx
 cpy #160
 bne :--
 lda clock+1
 lsr
 clc
 adc #70
 sta lit
 lda clock+1
 lsr
 lsr
 lsr
 sta starn
 rts
; ---------------- Ablauf
main: ldx #$ff
 txs
 jsr ovl
 jsr menue                   ; Karte waehlen, laden (Ueberlagerung)
 jsr mapdir
 jsr reset
 jsr dp_on
 jsr hell
 jsr sprinit
 jsr hudan
fl1: jsr k_frame
 jsr netz
 lda k_key                   ; F1: Kassette wechseln
 cmp #7
 bne :+
 jmp main
:
 jsr schritt
 lda #0
 sta sg_ok
 jsr dp_wait
 jsr szene
 jsr schild
 jsr render
 ldx #255
 lda sg_ok
 beq :+
 ldx sg_x
: stx sprx
 lda sg_y
 sta spry
 lda #1
 sta dp_pend
 lda clock+1                 ; Ende: alles zugestellt oder alle Laternen an
 cmp #255
 beq :+
 lda done
 cmp nziel
 bcc fl1
: inc endt
 lda endt
 cmp #60
 bne fl1
 jsr ovl
 jsr ergebnis
 jmp main
ovl:
 LDW k_c,OV
 REUA R_OVL
 LDW k_n,ov_len
 jmp k_fetch
.segment "BSS"
kopf: .res 64
mdr: .res 2
.segment "CODE"
resident:
.export residentend
residentend:
.assert * <= VT, lderror, "residenter Teil zu gross"
.segment "DATA"
 .include "spiel.inc"
 .include "menue.inc"
.segment "DATA"
.assert * >= VT+$1300, lderror, "PAD vergroessern"
R_DORF=$020000
R_OVL=$030000
R_HI=$038000
UP=$8000                     ; entpackt nach $8000-$C3FF: Muster (12 Seiten), Tabellen (9), Kehrwerte (2), Figuren (8), Dorf
start: LDW k_c,hi_src         ; Spielteil und Ueberlagerung sichern
 REUA R_HI
 LDW k_n,hi_len
 jsr k_stash
 LDW k_c,ov_src
 REUA R_OVL
 LDW k_n,ov_len
 jsr k_stash
 LDW p1,alles
 LDW p2,UP
 jsr auspacken
.macro SEITEN n,von,nach
.repeat n,p
 .scope
: lda von+p*256,x
 sta nach+p*256,x
 inx
 bne :-
 .endscope
.endrepeat
.endmacro
 REUA R_DORF
 LDW k_c,UP+31*256
 LDW k_n,DORFLEN
 jsr k_stash
 ldx #0
 SEITEN 9,UP+12*256,VT
 SEITEN 2,UP+21*256,T_RL
 SEITEN 8,UP+23*256,TEX
 sei
 lda #$34
 sta 1
 SEITEN 12,UP,TW
 lda #$35
 sta 1
 cli
 LDW k_c,HI
 REUA R_HI
 LDW k_n,hi_len
 jsr k_fetch
 jsr mathinit
 lda #0
 sta karte
 sta mstat
 ldx #15
: sta kidz,x
 dex
 bpl :-
 jsr sndinit
 jmp main
.include "start.inc"
alles: .incbin "alles.bin"
.assert * <= UP, lderror, "gepackte Daten zu gross"
