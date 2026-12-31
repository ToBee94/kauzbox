; KAUZPLANET - Voxelflug ueber einen Planeten, der seinen Spielern gehoert
.include "kauz.inc"
.segment "INTRO"
app_name: .byte "KAUZPLANET",$ff
app_help: .byte "FLIEGEN, LANDEN, BAUEN",$fe,"JEDES GRUNDST]CK GEH\RT DEM, DER BAUT",$ff
app_id: .byte 3
.include "gag.inc"
.include "gen.inc"
.include "disp.inc"
.include "cast.inc"
.include "win.inc"
.include "flug.inc"
.include "ton.inc"
.include "platz.inc"
.segment "CODE"
PAD=$1C00
app_start: jmp start
STARTX=(CX-7)*16
STARTY=CY*16+16
main: jsr dp_on
 jsr sprinit
 jsr sndinit
 jsr hudstat
 jsr hereupd
fl1: jsr k_frame
 jsr netstep
 lda goon                    ; Angebot vom Handy: Feuer = hinfliegen
 beq :+
 lda k_new
 and #16
 beq :+
 jsr goto
: lda msgt
 beq :++
 dec msgt
 bne :+
 lda #0
 sta goon
 HUD 3,1,0,t_l31
: 
: lda stale
 beq :+
 lda #0
 sta stale
 jsr winreset
 jsr hereupd
: lda mode
 beq :+
 LDW k_c,OVL                 ; gelandet
 REUA R_OVL
 LDW k_n,$1000
 jsr k_fetch
 jsr bau
: jsr flystep
 jsr herenow
 inc fpsc
 lda fpsc
 and #3
 bne :+
 jsr hudbars
: jsr picture
 jmp fl1
t_l31: .res 33,0
 .byte $ff
picture: jsr winupd
 jsr dp_wait
 jsr render
 jsr sky
 jsr moons
 jsr mapdot
 lda #1
 sta dp_pend
 rts
fpsc: .byte 0
resident:
.assert * <= VT, lderror, "residenter Teil zu gross"
.segment "DATA"
 .res PAD
.assert * >= VT+$F00, lderror, "PAD vergroessern"
.include "erde.inc"
.include "bau.inc"
.include "stadt.inc"
.segment "DATA"
start: lda #1
 sta k_col
 jsr k_cls
 ldx #0                      ; Tabellen an ihren Platz
.repeat 13,p
 .scope
: lda tabs+p*256,x
 sta VT+p*256,x
 inx
 bne :-
 .endscope
.endrepeat
 ldx #127
: lda moonsrcd,x
 sta moond,x
 dex
 bpl :-
 lda #$1b
 sta $d011
 PRINT 1,1,7,tgen
 jsr genesis
 jsr stadt
 jsr mkmap
 LDW k_c,ovl_src
 REUA R_OVL
 LDW k_n,$1000
 jsr k_stash
 jsr winreset
 ldx #$ff
 txs
 lda #0
 ldx #$20                    ; Zeropage
: sta 0,x
 inx
 bne :-
 LDW px+1,STARTX
 LDW py+1,STARTY
 lda #70
 sta spd
 lda #90
 sta pz+1
 lda #$3e
 sta ang+1
 lda k_frm
 sta frl
 jmp main
; kleine Karte 24x21 aus der Grundkarte
mkmap: lda #1
 jsr dmalen
 ldx #0
 stx wt0                     ; Byte
 lda #24
 sta by
 lda #0
 sta by+1
mm1: lda #21
 sta bx
 lda #0
 sta bx+1
 lda #3
 sta w_i
mm2: lda #8
 sta w_j
mm3: jsr rowadr
 DMA plb,wt3
 lda plb
 cmp #41
 ldx wt0
 rol mapbits,x
 clc
 lda bx
 adc #42
 sta bx
 bcc :+
 inc bx+1
: dec w_j
 bne mm3
 inc wt0
 dec w_i
 bne mm2
 clc
 lda by
 adc #48
 sta by
 bcc :+
 inc by+1
: lda wt0
 cmp #63
 bne mm1
 rts
tgen: .byte "EIN PLANET ENTSTEHT",$ff
moonsrcd: .incbin "moon.bin"
tabs: .incbin "tabs.bin"
