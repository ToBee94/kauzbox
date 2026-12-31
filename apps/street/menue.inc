; ============================================================ Ueberlagerung bei $9600: Kassettenwahl, Adresse, Laden, Ergebnis (Textschirm $CC00)
OV=$9600
.segment "DATA"
ov_src:
.org OV
txton: sei                   ; Textschirm wie in der Lobby
 lda #$0b
 sta $d011
 lda #$c4
 sta $dd00
 lda #$38
 sta $d018
 lda #$c8
 sta $d016
 lda #0
 sta $d015
 sta $d010
 sta $d017
 sta $d01d
 sta $d01c
 sta $d020
 sta $d021
 LDW k_irqv,mirq
 lda #251
 sta $d012
 cli
 lda #$cc
 sta k_scrp
 lda #1
 sta k_col
 jsr k_cls
 lda #0
 sta spd
 sta thr
 lda #$1b
 sta $d011
 rts
mirq: jsr dp_tick
 jmp k_irqdef
; ---------------- Kassettenwahl
menue: jsr txton
 lda #0
 sta mwahl
me0: jsr rahmen
 PRINT 2,12,7,t_t1
 PRINT 4,4,12,t_t2
 PRINT 5,4,12,t_t3
 PRINT 9,7,15,t_k1
 PRINT 11,7,15,t_k2
 PRINT 13,7,15,t_k3
 PRINT 21,3,11,t_h1
 PRINT 22,3,11,t_h2
me1: jsr k_frame
 jsr netz
 jsr k_players
 lda karte                   ; Kassette vom Server
 beq :++
 cmp #1
 bne :+
 inc karte                   ; neu: gleich anbieten
 lda #1
 sta mwahl
: PRINT 12,9,13,absenz
 PRINT 12,17,13,t_da
: lda mstat
 beq :+
 lda mstat
 sta k_col
 LDW k_s,mtext
 ldx #17
 ldy #1
 jsr k_print
 LDW k_s,t_l
 lda #0
 sta mstat
: ldx #2                     ; Zeiger
: lda #0
 cpx mwahl
 bne :+
 lda #95
: pha
 lda #7
 sta k_col
 txa
 asl
 adc #9
 stx mx
 tax
 ldy #5
 pla
 jsr k_putc
 ldx mx
 dex
 bpl :--
 lda k_new
 and #1
 beq :+
 lda mwahl
 beq :+
 dec mwahl
: lda k_new
 and #2
 beq :+
 lda mwahl
 cmp #2
 beq :+
 inc mwahl
: lda k_new
 and #16
 jeq me1
 lda mwahl
 jeq mdorf
 cmp #1
 beq mkart
 lda k_net
 cmp #2
 bne :+
 jsr adresse
 jmp me0
: LDW k_s,t_kein
 jmp mfehl
mkart: lda karte
 bne :+
 LDW k_s,t_leerk
mfehl: lda #10
 sta k_col
 ldx #17
 ldy #1
 jsr k_print
 lda #0
 jsr klang
 jmp me1
: jsr kassette
 LDW k_s,t_kname             ; Datei KARTE holen
 REUA R_KART
 jsr k_asset
 lda #60
 sta mz
: jsr ladebild
 lda k_ast
 bmi mlf
 cmp #2
 bne :-
 lda mz
 bne :-
 REUA R_KART
 lda #^R_KART
 sta mbank
 LDW k_c,CBUF
 LDW k_n,8
 jsr k_fetch
 lda CBUF
 cmp #$4b                    ; KS
 bne mlf
 lda CBUF+1
 cmp #$53
 bne mlf
 rts
mlf: jsr txton
 lda #10
 sta mstat
 ldx #0
: lda t_bruch,x
 sta mtext,x
 bmi :+
 inx
 bne :-
: jmp me0
mdorf: lda #^R_DORF
 sta mbank
 jsr kassette
 lda #170
 sta mz
: jsr ladebild
 lda k_new
 and #16
 bne :+
 lda mz
 bne :-
: rts
R_KART=$010000
; ---------------- Adresse am C64 tippen
adresse: jsr k_cls
 jsr rahmen
 PRINT 2,7,7,t_a1
 PRINT 4,3,12,t_a2
 PRINT 5,3,12,t_a3
 PRINT 21,1,11,t_a4
 lda #1
 sta k_keymode
 lda #0
 sta mlen
ad1: jsr k_frame
 jsr netz
 lda k_frm
 and #16
 beq :+
 lda #95
: ldx #7
 stx k_col
 ldx #9
 pha
 tya
 pla
 pha
 lda mlen
 clc
 adc #2
 tay
 pla
 jsr k_putc
 lda k_key
 beq ad1
 bmi ad2
 cmp #5
 beq ad4
 cmp #6
 bne ad1
 lda mlen
 beq ad1
 lda #0                      ; Zeichen loeschen
 jsr adput
 dec mlen
 lda #0
 jsr adput
 jmp ad1
ad2: ldx mlen
 cpx #36
 bcs ad1
 and #127
 cmp #64
 bcs ad1
 sta k_sbuf+2,x
 sta mbuf,x
 jsr adput
 inc mlen
 bne ad1
ad4: lda mlen
 cmp #4
 bcc ad1
 ldx mlen
: lda mbuf-1,x
 sta k_sbuf+1,x
 dex
 bne :-
 lda #10
 ldx #255
 ldy mlen
 jsr k_send
 bcs ad4
 lda #0
 sta k_keymode
 sta karte
 lda #1
 sta mwahl
 jmp k_cls
adput: pha
 lda #1
 sta k_col
 lda mlen
 clc
 adc #2
 tay
 ldx #9
 pla
 jmp k_putc
; ---------------- Kassette zeichnen
rahmen: ldx #39
: lda #100
 sta $cc00+6*40,x
 sta $cc00+19*40,x
 lda #9
 sta $d800+6*40,x
 sta $d800+19*40,x
 dex
 bpl :-
 rts
kassette: jsr txton
 lda #<($cc00+3*40+6)        ; Gehaeuse 28x15
 sta p1
 lda #>($cc00+3*40+6)
 sta p1+1
 lda #15
 sta mz
ka1: lda p1
 sta p2
 lda p1+1
 clc
 adc #$0c
 sta p2+1
 ldy #27
: lda #72                    ; Punktmuster
 lda #119
 sta (p1),y
 lda #11
 sta (p2),y
 dey
 bpl :-
 clc
 lda p1
 adc #40
 sta p1
 bcc :+
 inc p1+1
: dec mz
 bne ka1
 ldx #23                     ; Aufkleber: hell, Schrift invers geht nicht -> gelbe Balken
: lda #79
 sta $cc00+4*40+8,x
 sta $cc00+8*40+8,x
 sta $cc00+13*40+8,x
 lda #0
 sta $cc00+5*40+8,x
 sta $cc00+6*40+8,x
 sta $cc00+7*40+8,x
 sta $cc00+9*40+8,x
 sta $cc00+10*40+8,x
 sta $cc00+11*40+8,x
 sta $cc00+12*40+8,x
 lda #7
 sta $d800+4*40+8,x
 lda #8
 sta $d800+8*40+8,x
 lda #10
 sta $d800+13*40+8,x
 dex
 bpl :-
 ldx #15                     ; unterer Steg
: lda #79
 sta $cc00+17*40+12,x
 lda #12
 sta $d800+17*40+12,x
 dex
 bpl :-
 PRINT 5,9,15,t_seite
 ldx #0
 lda #$ff
 sta mbuf+22
: lda t_dorf,x
 ldy mbank
 cpy #^R_DORF
 beq :+
 lda t_deine,x
: sta mbuf,x
 inx
 cpx #22
 bne :--
 PRINT 6,9,7,mbuf
 PRINT 20,5,14,t_lade
 PRINT 23,8,11,t_play
 ldx #0                      ; Spulen als Sprites
: lda spule,x
 sta $c400,x
 inx
 cpx #192
 bne :-
 lda #10*8+24+4
 sta $d000
 lda #0
 sta $d010
 lda #<(26*8+24-4)
 sta $d002
 lda #9*8+50+5
 sta $d001
 sta $d003
 lda #1
 sta $d027
 sta $d028
 lda #3
 sta $d015
 rts
; ein Bild des Ladens: Spulen drehen, Band wandert, Balken laeuft, Datasette fiept
ladebild: jsr k_frame
 jsr netz
 inc mdreh
 lda mdreh
 lsr
 lsr
 ldx #0
: cmp #3
 bcc :+
 sbc #3
 bcs :-
: clc
 adc #$10
 sta $cff8
 sta $cff9
 lda k_frm                   ; Farbstreifen im Rahmen, dezent
 lsr
 and #3
 tax
 lda mras,x
 sta $d020
 jsr k_rnd
 and #31
 adc #40
 sta $d421
 lda #$41
 sta $d424
 lda #8
 sta $d423
 lda mz
 beq :+
 dec mz
: lda mdreh                  ; Bandfenster: Fuellstand
 lsr
 lsr
 lsr
 cmp #10
 bcc :+
 lda #9
: tax
 lda #79
 sta $cc00+10*40+15,x
 sta $cc00+11*40+15,x
 lda #9
 sta $d800+10*40+15,x
 sta $d800+11*40+15,x
 lda mbank
 cmp #^R_DORF
 beq :+
 lda k_apos                  ; geladene Bytes
 ldx k_apos+1
 jsr k_dec
 PRINT 20,30,7,k_num
: lda mz
 bne :+
 lda #0
 sta $d020
 sta $d424
: rts
mras: .byte 0,9,0,6
; ---------------- Ergebnis
ergebnis: jsr txton
 jsr rahmen
 lda done
 cmp nziel
 bcc :+
 PRINT 2,8,7,t_e1
 jmp er1
: PRINT 2,5,7,t_e2
er1: lda done
 ldx #0
 jsr k_dec
 PRINT 9,8,7,k_num+3
 PRINT 9,11,15,t_e3
 lda nziel
 ldx #0
 jsr k_dec
 PRINT 9,15,15,k_num+3
 PRINT 9,18,15,t_e4
 ldx done
 lda erl,x
 sta k_s
 lda erh,x
 sta k_s+1
 lda #13
 sta k_col
 ldx #11
 ldy #8
 jsr k_print
 ldx #0                      ; Mitfahrer mit Treffern
 lda #14
 sta my
er2: lda k_np,x
 beq er3
 lda kidp,x
 beq er3
 stx mx
 txa
 asl
 asl
 asl
 tay
 ldx #0
: lda k_pname,y
 sta mbuf,x
 iny
 inx
 cpx #8
 bne :-
 lda #$ff
 sta mbuf,x
 LDW k_s,mbuf
 ldx mx
 lda k_pcol,x
 sta k_col
 ldx my
 ldy #8
 jsr k_print
 ldx mx
 lda kidp,x
 ldx #0
 jsr k_dec
 LDW k_s,k_num+3
 ldx my
 ldy #18
 jsr k_print
 inc my
 ldx mx
er3: inx
 cpx #16
 beq :+
 lda my
 cmp #19
 bcc er2
: PRINT 22,10,12,t_e5
: jsr k_frame
 jsr netz
 lda k_new
 and #16
 beq :-
 rts
mapreg: lda #0
 sta k_r
 sta k_r+1
 lda mbank
 sta k_r+2
 rts
; Verzeichnis der Felder anlegen, Lage der Ziele suchen
mapdir: lda #0
 sta nziel
 tax
: sta CDN,x
 sta CDN+$100,x
 sta CDN+$200,x
 sta CDN+$300,x
 inx
 bne :-
 jsr mapreg
 LDW k_c,CBUF
 LDW k_n,64
 jsr k_fetch
 ldx #0                      ; Kopf aufheben
: lda CBUF,x
 sta kopf,x
 inx
 cpx #64
 bne :-
 ldx #NZ-1
 lda #2
: sta tg_s,x
 dex
 bpl :-
 lda CBUF+3                  ; 64 + 18*Namen
 sta t0
 lda #64
 sta cxl
 lda #0
 sta cxl+1
 ldx t0
 beq md2
: clc
 lda cxl
 adc #18
 sta cxl
 bcc :+
 inc cxl+1
: dex
 bne :--
md2: MOV16 CBUF+4,hp         ; Felder
md3: lda hp
 ora hp+1
 bne :+
 rts
: lda cxl
 sta k_r
 sta mdr
 lda cxl+1
 sta k_r+1
 sta mdr+1
 lda mbank
 sta k_r+2
 LDW k_c,CBUF
 LDW k_n,8
 jsr k_fetch
 lda CBUF+1
 and #31
 lsr
 lsr
 lsr
 sta t1
 lda CBUF+1
 asl
 asl
 asl
 asl
 asl
 ora CBUF
 tay
 lda #0
 sta p1
 lda t1
 clc
 adc #>CDL
 sta p1+1
 lda cxl
 sta (p1),y
 lda p1+1
 adc #4
 sta p1+1
 lda cxl+1
 sta (p1),y
 lda p1+1
 adc #4
 sta p1+1
 clc                         ; Laenge+8
 lda CBUF+2
 adc #8
 sta t0
 lda CBUF+3
 adc #0
 sta t1
 clc
 lda cxl
 adc t0
 sta cxl
 lda cxl+1
 adc t1
 sta cxl+1
 lsr t1
 ror t0
 lsr t1
 ror t0
 lsr t1
 ror t0
 lda t0
 sta (p1),y
 lda CBUF+4                  ; Haeuser des Feldes nach Zielen durchsehen
 jeq md7
 sta nh
 lda #8
 sta k_n
 lda #0
 sta k_n+1
 ldx #5                      ; Laenge = Haeuser*24
 sec
 lda nh
 asl
 adc nh
 asl
 rol k_n+1
 asl
 rol k_n+1
 asl
 rol k_n+1
 sta k_n
 LDW k_c,CBUF+8
 jsr mapreg
 clc
 lda mdr
 adc #8
 sta k_r
 lda mdr+1
 adc #0
 sta k_r+1
 jsr k_fetch
 LDW p2,CBUF+8
md4: ldx #NZ-1
md5: txa
 asl
 tay
 lda kopf+40,y
 sta t0
 lda kopf+41,y
 ldy #11
 cmp (p2),y
 bne md6
 dey
 lda t0
 cmp (p2),y
 bne md6
 ldy #0
 lda (p2),y
 sta tg_xl,x
 iny
 lda (p2),y
 sta tg_xh,x
 iny
 lda (p2),y
 sta tg_yl,x
 iny
 lda (p2),y
 sta tg_yh,x
 lda #0
 sta tg_s,x
 inc nziel
md6: dex
 bpl md5
 clc
 lda p2
 adc #24
 sta p2
 bcc :+
 inc p2+1
: dec nh
 bne md4
md7: lda hp
 bne :+
 dec hp+1
: dec hp
 jmp md3
reset: ldx #6-1          ; Startwerte aus dem Kopf der Karte
 lda #0
: sta px,x
 dex
 bpl :-
 MOV16 kopf+6,px+1
 MOV16 kopf+8,py+1
 MOV16 kopf+10,ang
 ldx #5
: lda px,x
 sta okx,x
 dex
 bpl :-
 lda #0
 sta clock
 sta spd
 sta steer
 sta thr
 sta hit
 sta done
 sta msgt
 sta dogs
 sta endt
 sta tick
 lda #8
 sta clock+1
 LDW dogt,900
 lda #255
 sta strn
 sta strl
 sta sgsh
 sta sprx
 lda k_frm
 sta frl
 rts
mwahl: .byte 0
mx: .byte 0
my: .byte 0
mz: .byte 0
mlen: .byte 0
mdreh: .byte 0
mbuf: .res 40
t_l=mbuf
absenz=absen
t_t1: .byte "HOME STREET '85",$ff
t_t2: .byte "ES IST ABEND, DU BIST ZW\LF UND",$ff
t_t3: .byte "HAST NOCH ZEHN ZEITUNGEN DABEI.",$ff
t_k1: .byte "KAUZHAUSEN (FREI ERFUNDEN)",$ff
t_k2: .byte "KASSETTE VOM HANDY",$ff
t_k3: .byte "ADRESSE HIER EINTIPPEN",$ff
t_da: .byte " HAT GELIEFERT",$ff
t_h1: .byte "LENKEN, HOCH=TRETEN, FEUER=WERFEN",$ff
t_h2: .byte "LEERTASTE=KLINGEL. AM HANDY: ADRESSE",$ff
t_kein: .byte "OHNE RAUM KEINE ADRESSE. KAUZHAUSEN!",$ff
t_leerk: .byte "NOCH KEINE KASSETTE. AM HANDY BAUEN.",$ff
t_bruch: .byte "BANDSALAT! BITTE NOCH EINMAL SENDEN.",$ff
t_kname: .byte "KARTE",$ff
t_a1: .byte "WO HAST DU 1985 GEWOHNT?",$ff
t_a2: .byte "STRASSE NUMMER, ORT",$ff
t_a3: .byte "Z.B. RATHAUSMARKT 1, HAMBURG",$ff
t_a4: .byte "RETURN = SUCHEN (NICHTS WIRD NOTIERT)",$ff
t_seite: .byte "SEITE A     C-60",$ff
t_dorf: .byte "KAUZHAUSEN            "
t_deine: .byte "DEINE STRASSE         "
t_lade: .byte "LADE H[USER UND LATERNEN",$ff
t_play: .byte "PRESS PLAY ON TAPE",$ff
t_e1: .byte "FEIERABEND! ALLE VERSORGT",$ff
t_e2: .byte "DIE LATERNEN SIND AN: REIN!",$ff
t_e3: .byte "VON",$ff
t_e4: .byte "ZEITUNGEN ZUGESTELLT",$ff
t_e5: .byte "FEUER = NOCH EINE RUNDE",$ff
er_a: .byte "MAMA IST NUR ENTT[USCHT",$ff
er_b: .byte "DER CHEF BRUMMT",$ff
er_c: .byte "DAS TASCHENGELD IST SICHER",$ff
er_d: .byte "ZEITUNGSKAUZ DES MONATS",$ff
erl: .byte <er_a,<er_a,<er_b,<er_b,<er_b,<er_b,<er_c,<er_c,<er_c,<er_c,<er_d
erh: .byte >er_a,>er_a,>er_b,>er_b,>er_b,>er_b,>er_c,>er_c,>er_c,>er_c,>er_d
spule: .incbin "spule.bin"
ov_end:
.assert * <= $AC00, lderror, "Ueberlagerung zu gross"
.reloc
ov_len=ov_end-OV
