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
 lda upst                     ; und die Zugabe zum alten Lied, die noch laedt, auch
 beq netrun
 lda upk
 cmp #4
 bcc netrun
 lda #0
 sta upst
 sta k_ast
 beq netrun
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
 ldx #5                      ; der Reihe nach: Lied, Partitur, Gesang, Original
: lda uporder,x
 and upq
 bne :+
 dex
 bpl :-
 jmi nr6
: sta upk
 lda base                    ; Gesang und Original gehoeren zum laufenden Lied
 cpx #4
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
 cpx #2
 bcs nru4
 lda #0                       ; 16 Bit: feste Baenke
 sta k_r
 sta k_r+1
 lda uphb,x
 sta k_r+2
 bne nru5
nru4:
 LDW k_r,16                  ; Stille vor dem Anfang
 LDW k_n,OFFO-16
 lda upbank
 clc
 adc upbo,x
 sta k_r+2
 cpx #4
 beq :+
 stx t0
 jsr fill128
 ldx t0
 LDW k_r,OFFO
 jmp :++
: LDW k_r,0
:
nru5: lda upnl,x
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
 pha
 jsr hlimit
 pla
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
 jsr hauto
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
 sta mtouch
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
uporder: .byte 32,16,4,8,2,1
upbo: .byte 0,0,0,$20,8,0
uphb: .byte HBO,HBV
upnl: .byte <tuho,<tuhv,<tup,<tuv,<tun,<tup
upnh: .byte >tuho,>tuhv,>tup,>tuv,>tun,>tup
; 16 Bit: wie viel ist da? Nach dem ersten Viertel darf es losgehen, der Rest kommt schneller, als er gespielt wird
hlimit: ldy #0
 lda upk
 cmp #16
 beq :+
 ldy #3
 cmp #32
 bne hl9
: ldx #0
 lda k_ast
 cmp #2
 beq hl2
 cmp #1
 bne hl9
: lda k_apos,x
 sta hlimv,y
 iny
 inx
 cpx #3
 bne :-
hl9: rts
hl2: lda k_alen,x
 sta hlimv,y
 iny
 inx
 cpx #3
 bne hl2
 rts
hearly: lda len+2            ; Gesang: 1/4 von 1,03*len; Original: 1/4 von 3,06*len
 sta s1+1
 lda len+1
 lsr s1+1
 ror
 ldx upk
 cpx #16
 bne :+
 lsr s1+1
 ror
: sta s1
 cpx #32
 bne :+
 lsr                         ; 3/4
 sta t0
 lda s1+1
 lsr
 php
 sta t1
 plp
 lda t0
 bcc he1
 ora #$80
he1: clc
 adc s1
 sta s1
 lda s1+1
 adc t1
 sta s1+1
: lda k_apos+1
 cmp s1
 lda k_apos+2
 sbc s1+1
 bcc :+
 jsr slot
 bcs :+
 lda upk
 lsr
 lsr
 ora oda,x
 cmp oda,x
 beq :+
 sta oda,x
hauto: lda hua               ; der Gesang setzt von selbst ein, wenn niemand etwas anderes gewaehlt hat
 beq :+
 lda mode
 ora mtouch
 bne :+
 jsr slot
 bcs :+
 lda oda,x
 and #4
 beq :+
 lda #2
 sta mode
 jmp setmode
: rts
nr8: lda upk
 cmp #16
 bcc :+
 jsr hlimit
 jsr hearly
 jmp nr9
: lda k_frm                  ; Fortschritt, nur solange noch kein neues Lied spielt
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
 jcc nr99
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
 lda vvol                    ; Gesang-Pegel, Bit 0: Sampler da
 asl
 ora hua
 sta k_sbuf+26
 lda #1
 ldx #255
 ldy #25
 jsr k_send
nr99: rts
tup: .byte "UPLOAD:SONG",$ff
tun: .byte "UPLOAD:NOTEN",$ff
tuv: .byte "UPLOAD:GESANG",$ff
tuho: .byte "UPLOAD:HORIG",$ff
tuhv: .byte "UPLOAD:HGESANG",$ff
tlad: .byte "LIED KOMMT "
tzer: .byte "EULE H\RT ZU ...    ",$ff
command: cmp #13
 bne :+
 jmp c_vu
: cmp #14
 bne :+
 jmp c_vd
: cmp #1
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
