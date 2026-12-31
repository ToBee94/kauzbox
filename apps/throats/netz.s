; Handys: Stimme hochladen (UPLOAD:VOICE), Titel (Art 2), Akkord (Art 10), Knoepfe (Art 11). Anzeige fuer die Handys: Art 1
.segment "LOWBSS"
upq: .res 1
upst: .res 1
nsnd: .res 1
.segment "CODE"
netrun: jsr k_evget
 bcc nr5
 lda k_ev+1
 cmp #250
 bne :+
 lda k_ev+3
 cmp #'V'
 bne netrun
 sta upq
 beq netrun
: cmp #2
 bne nr2
 ldx #0
: lda k_ev+3,x
 cpx k_ev+2
 bcc :+
 lda #0
: and #$7f
 sta titl,x
 inx
 cpx #14
 bne :--
 lda #$ff
 sta titl+14
 bmi netrun
nr2: cmp #10
 bne nr3
 lda k_ev+4
 and #3
 sta ctyp
 lda k_ev+3
 cmp #12
 bcc :+
 lda #$ff
: sta crot
 jsr setscale
 inc touched
 jmp netrun
nr3: cmp #11
 bne netrun
 inc touched
 lda k_ev+3
 jsr command
 jmp netrun
nr5: lda upq
 beq nr6
 lda upst
 bne nr6
 LDW k_r,OFFO
 lda #$20
 sta k_r+2
 LDW k_s,tup
 jsr k_asset
 bcs nr6
 lda #1
 sta upst
 lda #0
 sta upq
nr6: lda upst
 beq nr9
 lda k_ast
 cmp #1
 beq nr9
 ldx #0
 stx upst
 cmp #2
 bne nr9
 inc touched
 lda #0                      ; Stimme ist da: Eulen lauschen, C64 rechnet
 sta playing
 sta note
 sta note+1
 jsr engstop
 BT 1,13,7,tlau
 ldx #5
 lda #0
: sta syl,x
 dex
 bpl :-
 jsr bigsyl
 jsr analyze
 lda #3
 sta phr
 sta mapd
 lda #$ff
 sta pold
 lda pm
 cmp #3
 beq nr9
 jsr start
nr9: lda k_net
 cmp #2
 bne nr99
 inc nsnd
 lda nsnd
 cmp #8
 bcc nr99
 lda #0
 sta nsnd
 lda phr
 sta k_sbuf+2
 lda pm
 sta k_sbuf+3
 lda zw
 sta k_sbuf+4
 lda vib
 sta k_sbuf+5
 lda playing
 sta k_sbuf+6
 lda note
 sta k_sbuf+7
 lda note+1
 sta k_sbuf+8
 lda crot
 sta k_sbuf+9
 lda ctyp
 sta k_sbuf+10
 lda vn
 ora vn+1
 beq :+
 lda #1
: sta k_sbuf+11
 lda upst
 sta k_sbuf+12
 lda tempo
 sta k_sbuf+13
 lda trans
 sta k_sbuf+14
 lda #1
 ldx #255
 ldy #13
 jsr k_send
nr99: rts
tup: .byte "UPLOAD:VOICE",$ff
tlau: .byte " WIR LAUSCHEN ",$ff
command: cmp #1
 bne :+
 jmp c_text
: cmp #2
 bne :+
 jmp c_mode
: cmp #3
 bne :+
 jmp c_zw
: cmp #4
 bne :+
 jmp c_vib
: cmp #5
 bne :+
 jmp c_play
: cmp #6
 bne :+
 jmp c_up
: cmp #7
 bne :+
 jmp c_dn
: cmp #8
 bne :+
 jmp c_slow
: cmp #9
 bne :+
 jmp c_fast
: rts
