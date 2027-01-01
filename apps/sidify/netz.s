; Handys: Knoepfe (Art 10), Titel (Art 2), Datei da (Art 3: 1 Lied ohne Noten, 2 Partitur, 4 Original dazu, 8 Gesang dazu). Anzeige fuer die Handys: Art 1
.segment "LOWBSS"
nsnd: .res 1
uppct: .res 1
.segment "CODE"
netrun: jsr k_evget
 bcc nr5
 lda k_ev+1
 cmp #3
 bne nr1
 lda k_ev+3
 and #3                      ; neues Lied: alte Reste verfallen
 beq :+
 lda k_ev+3
 sta upq
 bne netrun
: lda k_ev+3
 ora upq
 sta upq
 bne netrun
nr1:cmp #2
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
 jeq nr6
 lda upst
 jne nr6
 ldx #3                      ; der Reihe nach: Lied, Partitur, Gesang, Original
: lda uporder,x
 and upq
 bne :+
 dex
 bpl :-
 bmi nr6
: sta upk
 lda base                    ; Gesang und Original gehoeren zum laufenden Lied
 cpx #2
 bcc nru2
 ldy #$20                    ; Lied, Partitur: der Platz, der gerade nicht spielt
 cmp #$20
 bne :+
 ldy #$30
: tya
 bne nru3
nru2: lda have2
 beq nr6
nru3: sta upbank
 LDW k_r,16                  ; Stille vor dem Anfang
 LDW k_n,OFFO-16
 lda upbank
 clc
 adc upbo,x
 sta k_r+2
 cpx #2
 beq :+
 stx t0
 jsr fill128
 ldx t0
 LDW k_r,OFFO
 jmp :++
: LDW k_r,0
: lda upnl,x
 sta k_s
 lda upnh,x
 sta k_s+1
 jsr k_asset
 bcs nr6
 lda #1
 sta upst
 lda upk
 eor #$ff
 and upq
 sta upq
nr6: lda upst
 jeq nr9
 lda k_ast
 cmp #1
 jeq nr8
 ldx #0
 stx upst
 inc hdrdirty
 cmp #2
 jne nr9
 lda upk
 cmp #4
 bcc nr7
 lsr                         ; Zugabe zum Lied: Bit 0 Original, Bit 1 Gesang
 lsr
 sta t0
 lda upbank
 and #$10
 lsr
 lsr
 lsr
 lsr
 tax
 lda oda,x
 ora t0
 sta oda,x
 jmp nr9
nr7: lda upbank
 and #$10
 lsr
 lsr
 lsr
 lsr
 tax
 lda #0
 sta oda,x
 lda upk
 lsr
 sta nda,x
 bcc nrpar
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
 lda base
 jsr usesong
 pla
 sta mode
 jsr setmode
 rts
nrpar: lda upbank            ; Partitur: Laenge aus dem Kopf, dann sofort spielen
 sta have2
 sta base
 clc
 adc #8
 sta k_r+2
 LDW k_r,0
 jsr rowin
 lda nrow+3                  ; Bilder*160 = Bilder*5*32
 sta s1
 lda nrow+4
 sta s1+1
 lda #0
 sta s1+2
 ldx #7
: asl s1
 rol s1+1
 rol s1+2
 cpx #3
 bne :+
 lda s1                      ; *32
 sta len
 lda s1+1
 sta len+1
 lda s1+2
 sta len+2
: dex
 bne :--
 clc
 lda len                     ; + *128
 adc s1
 sta len
 lda len+1
 adc s1+1
 sta len+1
 lda len+2
 adc s1+2
 sta len+2
 jsr savelen
 lda base
 jmp usesong
.segment "LOWBSS"
upk: .res 1
.segment "CODE"
uporder: .byte 4,8,2,1
upbo: .byte 0,$20,8,0
upnl: .byte <tup,<tuv,<tun,<tup
upnh: .byte >tup,>tuv,>tun,>tup
nr8: lda k_frm               ; Fortschritt, nur solange noch kein neues Lied spielt
 and #15
 bne nr9
 lda upk
 cmp #4
 bcs nr9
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
 jne nr99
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
 lda sids
 sta k_sbuf+24
 lda #0                      ; Bit 1 Original, Bit 2 Gesang waehlbar
 sta k_sbuf+25
 lda #2
 jsr modeok
 rol k_sbuf+25
 lda #1
 jsr modeok
 rol k_sbuf+25
 lda k_sbuf+25
 eor #3
 asl
 sta k_sbuf+25
 lda #1
 ldx #255
 ldy #24
 jsr k_send
nr99: rts
tup: .byte "UPLOAD:SONG",$ff
tun: .byte "UPLOAD:NOTEN",$ff
tuv: .byte "UPLOAD:GESANG",$ff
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
: cmp #9
 bne :+
 jmp c_sids
: sec                         ; 10, 11, 12: Betriebsart direkt
 sbc #10
 cmp #3
 bcs :+
 jmp c_setm
: rts
