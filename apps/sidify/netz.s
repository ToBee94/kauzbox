; Handys: Lied hochladen (UPLOAD:SONG), Knoepfe (Art 10), Titel (Art 2). Anzeige fuer die Handys: Art 1
.segment "LOWBSS"
nsnd: .res 1
uppct: .res 1
.segment "CODE"
netrun: jsr k_evget
 bcc nr5
 lda k_ev+1
 cmp #250
 bne :+
 lda k_ev+3
 cmp #'S'                    ; SONG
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
 sta ttmp,x
 inx
 cpx #20
 bne :--
 beq netrun
nr2: cmp #10
 bne netrun
 lda k_ev+3
 jsr command
 jmp netrun
nr5: lda upq
 beq nr6
 lda upst
 bne nr6
 ldy #$20                    ; Ziel: die Bank, die gerade nicht spielt
 lda base
 cmp #$20
 bne :+
 ldy #$30
: sty upbank
 sty k_r+2
 LDW k_r,OFFO
 LDW k_s,tup
 jsr k_asset
 bcs nr6
 lda #1
 sta upst
 lda #0
 sta upq
nr6: lda upst
 jeq nr9
 lda k_ast
 cmp #1
 beq nr8
 ldx #0
 stx upst
 inc hdrdirty
 cmp #2
 jne nr9
 lda k_alen+2                ; Laenge begrenzen: hoechstens 500000
 cmp #7
 bcc :+
 lda #7
 sta k_alen+2
 lda #0
 sta k_alen
 sta k_alen+1
: lda mode
 pha
 beq :+
 lda #0
 sta mode
 jsr setmode
: jsr hush
 lda #0
 sta sidon
 jsr k_sidoff
 lda base
 pha
 ldx #2
: lda k_alen,x
 sta len,x
 dex
 bpl :-
 lda upbank
 sta base
 sta have2
 jsr savelen
 BT 0,1,3,tzer
 jsr prep
 pla
 lda base
 jsr usesong
 pla
 sta mode
 jsr setmode
 rts
nr8: lda k_frm               ; Fortschritt
 and #15
 bne nr9
 lda k_apos+1
 lsr
 lsr
 sta t0
 lda k_apos+2
 asl
 asl
 asl
 asl
 asl
 asl
 ora t0
 ldx #0
 jsr k_dec
 ldx #4
: lda k_num,x
 sta buf+11,x
 dex
 bpl :-
 ldx #10
: lda tlad,x
 sta buf,x
 dex
 bpl :-
 lda #'K'
 sta buf+16
 lda #$ff
 sta buf+17
 BT 0,1,3,buf
nr9: lda k_net               ; Zustand an alle Handys, 5-mal je Sekunde
 cmp #2
 bne nr99
 inc nsnd
 lda nsnd
 cmp #10
 bcc nr99
 lda #0
 sta nsnd
 lda mode
 sta k_sbuf+2
 lda inst
 sta k_sbuf+3
 lda trans
 sta k_sbuf+4
 lda loopf
 sta k_sbuf+5
 lda playing
 sta k_sbuf+6
 lda secs
 sta k_sbuf+7
 lda cc
 sta k_sbuf+8
 ldx #5
: lda vn,x
 sta k_sbuf+9,x
 lda vl,x
 sta k_sbuf+15,x
 dex
 bpl :-
 lda upst
 sta k_sbuf+21
 lda have2
 sta k_sbuf+22
 lda base
 sta k_sbuf+23
 lda #1
 ldx #255
 ldy #22
 jsr k_send
nr99: rts
tup: .byte "UPLOAD:SONG",$ff
tlad: .byte "LIED KOMMT "
tzer: .byte "EULE H\RT ZU ...    ",$ff
command: cmp #1
 bne :+
 jmp c_mode
: cmp #2
 bne :+
 jmp c_insp
: cmp #3
 bne :+
 jmp c_up
: cmp #4
 bne :+
 jmp c_dn
: cmp #5
 bne :+
 jmp c_rew
: cmp #6
 bne :+
 inc hdrdirty
 jmp c_loop
: cmp #7
 bne :+
 jmp c_song
: cmp #8
 bne :+
 jmp c_pause
: rts
