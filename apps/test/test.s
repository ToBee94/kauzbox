.include "kauz.inc"
.segment "INTRO"
app_name: .byte "TESTPROGRAMM",$ff
app_help: .byte "ERSTE ZEILE",$fe,"ZWEITE ZEILE",$ff
app_id: .byte 1
app_gag: clc
 rts
.segment "CODE"
; Netztest: Joystick, Ereignisse, Datei
app_start: lda #1
 sta k_col
 jsr k_cls
 lda #$1b
 sta $d011
 PRINT 0,0,7,t1
 REUA $010000
 LDW k_s,fn
 jsr k_asset
l1: jsr k_frame
 jsr k_players
 ldx #15
: lda k_pj,x
 sta $cc00+80,x
 dex
 bpl :-
 lda k_ast
 clc
 adc #'0'
 sta $cc00+120
l2: jsr k_evget
 bcc l1
 ldx #20
: lda k_ev,x
 sta $cc00+160,x
 dex
 bpl :-
 lda #42                     ; Echo an alle
 sta k_sbuf+2
 lda #9
 ldx #255
 ldy #1
 jsr k_send
 jmp l2
t1: .byte "NETZTEST",$ff
fn: .byte "UPLOAD:TON",$ff
