; ============================================================ Gastmaschine: Bildschirm, Tastatur, Hauptschleife
gmode: jsr k_wait            ; Textbild des Gastes: Bank 3, Schirm $CC00, Zeichen $C000
 lda #0
 sta hmode
 sta $d015
 lda #250
 sta $d012
 lda #$1b
 sta $d011
 lda #$c4
 sta $dd00
 lda #$30
 sta $d018
 lda #$08
 sta $d016
 lda #255
 sta scolr
 rts
sirq: lda hmode              ; in der Landschaft: oben Nachthimmel und Mehrfarbe, unten Schrift
 beq sq9
 lda $d012
 cmp #200
 bcs sq2
 cmp #120
 bcs sq1
 ldx light                   ; Himmel: je Rasterzeile eine Farbe bis zum Horizont
 beq sq0
 ldx #0
sqa: lda sky,x
: ldy $d012
 cpy skl
 beq :-
 sty skl
 sta $d021
 inx
 cpx #SKN
 bne sqa
sq0: lda #0
 sta $d021
 lda #179
 sta $d012
 jmp k_irqx
sq1: lda #$08
 sta $d016
 lda #250
 sta $d012
 jmp k_irqx
sq2: lda flip
 beq :+
 lda fdd
 sta $dd00
 lda fd8
 sta $d018
 lda #0
 sta flip
: lda #$18
 sta $d016
 lda #100-SKN
 sta $d012
sq9: jmp k_irqdef
skl: .byte 0
sky: .byte 6,0,0,0,6,0,0,6,0,6,0,6,6,0,6,6,6,6,6,6,4,6,6,4,6,4,4,4
SKN=*-sky
; ------------------------------------------------------------ Einschalten
boot: jsr kicancel
 lda wst
 cmp #2                      ; Angefangenes Gefluester noch einmal
 bne :+
 lda #1
 sta wst
: LDW ap,GM
 ldx #16
 lda #0
 tay
: sta (ap),y
 iny
 bne :-
 inc ap+1
 dex
 bne :-
 lda #17                     ; immer dieselbe Stadt
 sta k_seed
 sta k_seed+1
 LDW ap,GM                   ; Zeilen 0-4: Tuerme
 lda #0
 sta my
bo1: lda #0
 sta mx
bo2: lda my
 cmp #2
 beq bo4
 lda mx
 and #3
 beq bo4
 cmp #1
 bne :+
 jsr k_rnd                   ; je zwei bis drei Felder gleich hoch
 and #127
 clc
 adc #50
 sta hh
: cmp #3
 bne :+
 jsr k_rnd
 bmi bo4
: lda hh
 ldy mx
 sta (ap),y
bo4: inc mx
 lda mx
 cmp #64
 bne bo2
 lda ap
 clc
 adc #64
 sta ap
 bcc :+
 inc ap+1
: inc my
 lda my
 cmp #5
 bne bo1
 LDW ap,GATT                 ; Dachboden: Mauer aus 255, dahinter Pfeiler
 ldy #63
 lda #255
: sta (ap),y
 dey
 bpl :-
 lda #15
 sta my
bo5: lda ap
 clc
 adc #64
 sta ap
 bcc :+
 inc ap+1
: ldy #63
: jsr k_rnd
 cmp #22
 bcs :+
 ora #160
 sta (ap),y
: dey
 bpl :--
 dec my
 bne bo5
 lda #0                      ; Platz um das letzte Byte
 sta GATT+15*64+62
 sta GATT+14*64+63
 sta GATT+14*64+62
 sta GATT+13*64+62
 sta GATT+15*64+61
 lda #1
 sta C_BES
 lda #9
 sta C_ZAHL
 lda #4
 sta C_S1
 sta C_S2
 sta C_S3
 ldx #3
: lda tkuno,x
 sta C_LIST,x
 dex
 bpl :-
 ldx #4
: lda #'?'
 sta C_WORT,x
 dex
 bpl :-
 ldx #0                      ; ein Programm liegt schon im Speicher
: lda prg0,x
 sta GPRG,x
 inx
 cpx #prg0e-prg0
 bne :-
 lda #14
 sta bord
 sta fore
 lda #6
 sta back
 lda #1
 sta light
 lda #0
 sta snapc
 sta snapn
 sta view
 sta snapt
 LDW ap,boot1
 ldx #1
 ldy #4
 jsr gat
 LDW ap,boot2
 lda ended
 beq :+
 LDW ap,boot2b
: ldx #3
 ldy #1
 jsr gat
 LDW ap,boot3
 ldx #5
 ldy #0
 jsr gat
 lda #6
 sta cy
 rts
; Text ap nach Zeile X, Spalte Y des Gastschirms
gat: sty tmp
 jsr grow
 ldy #0
: lda (ap),y
 bmi :+
 sty tmp+1
 pha
 tya
 clc
 adc tmp
 tay
 pla
 sta (bp),y
 ldy tmp+1
 iny
 bne :-
: rts
grow: lda rl,x               ; bp = Zeile X
 sta bp
 lda rh,x
 sta bp+1
 rts
rl: .repeat 25,k
 .byte <(GSCR+k*40)
 .endrepeat
rh: .repeat 25,k
 .byte >(GSCR+k*40)
 .endrepeat
boot1: .byte "**** KOMMODORE 64 BASIC V2 ****",$ff
boot2: .byte "64K RAM SYSTEM  38910 BASIC BYTES FREE",$ff
boot2b: .byte "64K RAM SYSTEM  38911 BASIC BYTES FREE",$ff
boot3: .byte "READY.",$ff
tkuno: .byte "KUNO"
.macro PLINE no,txt
 .byte .strlen(txt)+1,<no,>no
 .byte txt,$ff
.endmacro
prg0: PLINE 10,"REM ANGEFANGEN AM 24.12.1985"
 PLINE 20,"REM KUNO, BITTE ZUM ESSEN KOMMEN"
 .byte 25,30,0,"PRINT ",2,"ICH KOMME GLEICH",2,$ff
 PLINE 40,"GOTO 30"
 .byte 0
prg0e:
; ------------------------------------------------------------ Bild: GM -> Schirm, Blinkmarke
gdraw: lda bord
 sta $d020
 lda back
 sta $d021
 ldx #0
: lda GSCR,x
 sta SCR,x
 lda GSCR+250,x
 sta SCR+250,x
 lda GSCR+500,x
 sta SCR+500,x
 lda GSCR+750,x
 sta SCR+750,x
 inx
 cpx #250
 bne :-
 lda sayh
 bne :+
 lda runf
 bne :+
 lda k_frm
 and #32
 bne :+
 ldx cy
 jsr grow
 ldy cx
 lda (bp),y
 ora #$80
 pha
 lda bp+1
 clc
 adc #>(SCR-GSCR)
 sta bp+1
 pla
 sta (bp),y
: lda fore
 cmp scolr
 beq :++
 sta scolr
 ldx #0
: sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 inx
 bne :-
: rts
; ------------------------------------------------------------ Zeichen an der Marke ausgeben (A), Umbruch, Rollen
gputc: pha
 ldx cy
 jsr grow
 ldy cx
 pla
 sta (bp),y
 inc cx
 lda cx
 cmp #40
 bcc gp9
gnl: lda #0
 sta cx
 inc cy
 lda cy
 cmp #25
 bcc gp9
 lda #24
 sta cy
 txa
 pha
 ldx #0                      ; Bildschirm rollt
: lda GSCR+40,x
 sta GSCR,x
 inx
 bne :-
: lda GSCR+296,x
 sta GSCR+256,x
 inx
 bne :-
: lda GSCR+552,x
 sta GSCR+512,x
 inx
 bne :-
: lda GSCR+808,x
 sta GSCR+768,x
 inx
 cpx #192
 bne :-
 ldx #39
 lda #0
: sta GSCR+960,x
 dex
 bpl :-
 pla
 tax
gp9: rts
gstr: ldy #0                 ; Text ap sofort ausgeben
: sty tmp+4
 lda (ap),y
 bmi :+
 jsr gputc
 ldy tmp+4
 iny
 bne :-
: rts
gcls: jsr kicancel
 ldx #0
 txa
: sta GSCR,x
 sta GSCR+256,x
 sta GSCR+512,x
 sta GSCR+744,x
 inx
 bne :-
 sta cx
 sta cy
 rts
; ------------------------------------------------------------ Kuno tippt: ap = Text. $fe neue Zeile, $fd Pause, $fc Name, $fb Schirm leeren
say: jsr kicancel
 lda ap
 sta sayl
 lda ap+1
 sta sayh
 lda #20
 sta sayd
 lda cx
 beq :+
 jsr gnl
: rts
.macro SAY adr
 LDW ap,adr
 jsr say
.endmacro
saytick: lda sayh
 jeq st9
 dec sayd
 bne st9
sy0: lda sayl
 sta ap
 lda sayh
 sta ap+1
 ldy #0
 lda (ap),y
 bmi sy1
 jsr gputc
 jsr sndtyp
 jsr synext
 jsr k_rnd                   ; mal schneller, mal langsamer
 and #3
 clc
 adc #2
 sta sayd
 rts
sy1: cmp #$ff
 bne :+
 lda #0
 sta sayh
 lda cx
 beq st9
 jmp gnl
: pha
 jsr synext
 pla
 cmp #$fe
 bne :+
 jsr gnl
 lda #8
 sta sayd
 rts
: cmp #$fd
 bne :+
 lda #40
 sta sayd
 rts
: cmp #$fc
 bne syclr
 ldx #0
: lda C_NAME,x
 beq :+
 cmp #96
 bcs :+
 stx tmp+5
 jsr gputc
 ldx tmp+5
 inx
 cpx #8
 bne :-
: lda #4
 sta sayd
 rts
syclr: jsr gcls
 inc cy
 lda #10
 sta sayd
st9: rts
synext: inc sayl
 bne :+
 inc sayh
: rts
; ------------------------------------------------------------ Tastatur. Der Kern kennt keine umgeschalteten 2 8 9 , . : selbst nachsehen
getkey: lda k_key            ; -> A: 0 nichts, 1-10 Steuertaste, sonst Zeichen | $80
 bmi :+
 rts
: and #$7f
 ldx #6
: cmp shk,x
 beq :+
 dex
 bpl :-
 ora #$80
 rts
: pha
 lda #$fd
 jsr kscan
 and #$80
 beq gksh
 lda #$bf
 jsr kscan
 and #$10
 beq gksh
 lda #$ff
 sta $dc00
 pla
 ora #$80
 rts
gksh: lda #$ff
 sta $dc00
 pla
 lda shv,x
 ora #$80
 rts
; Spalte A waehlen, Zeilen lesen. Auf echter Hardware steigen die Leitungen langsam: zehnmal lesen, der letzte Wert gilt. X bleibt
kscan: sta $dc00
 ldy #9
: lda $dc01
 dey
 bne :-
 lda $dc01
 rts
shk: .byte "289,.35"
shv: .byte 2,"()<>#%"
gkeys: jsr getkey
 cmp #10
 bne :+
 jmp enter                   ; F7: anhalten und hinausgehen
: cmp #0                     ; alles andere durch einen Puffer fuer 32 Tasten
 beq :+
 ldx kbn
 cpx #32
 bcs :+
 sta kbuf,x
 inc kbn
: lda sayh                   ; Kuno redet: warten, aber zur Eile treiben
 beq :+
 lda kbn
 beq gkz
 lda #1
 sta sayd
gkz: rts
: lda kbn
 beq gkz
 jsr kicancel               ; wer tippt, wartet nicht
 ldy kbuf
 ldx #0
 stx remind
: lda kbuf+1,x
 sta kbuf,x
 inx
 cpx #32
 bne :-
 dec kbn
 tya
ldx runf
 beq :+

 lda #0                      ; laufendes Programm: jede Taste haelt an
 sta runf
 jmp bbrk
: cmp #1
 bne :+
 lda cy
 beq gk8
 dec cy
gk8: rts
: cmp #2
 bne :+
 lda cy
 cmp #24
 bcs gk8
 inc cy
 rts
: cmp #3
 bne :+
 lda cx
 beq gk8
 dec cx
 rts
: cmp #4
 bne :+
 lda cx
 cmp #39
 bcs gk8
 inc cx
 rts
: cmp #6
 bne :+
 lda cx
 beq gk8
 dec cx
 ldx cy
 jsr grow
 ldy cx
 lda #0
 sta (bp),y
 jmp sndkey
: cmp #5
 beq return
 cmp #$80                    ; F1, F3, F5 tun hier nichts
 bcc gk8
 and #$7f
 pha
 jsr sndkey
 pla
 ldx cx
 cpx #39
 bcs gk8
 jmp gputc
; ------------------------------------------------------------ RETURN: Zeile unter der Marke lesen
return: jsr sndkey
 ldx cy
 jsr grow
 ldy #39
: lda (bp),y
 sta ibuf,y
 dey
 bpl :-
 ldy #39
: lda ibuf,y
 bne :+
 dey
 bpl :-
: iny
 lda #$ff
 sta ibuf,y
 sty tmp+3
 lda #0
 sta cx
 jsr gnl
 inc lines
 lda tmp+3
 bne :+
 rts
: lda inkind
 beq basicin
 jmp storyin
basicin: lda stage           ; BASIC oder ein Wort an Kuno? Erst wenn man sich kennt, denkt er selber nach
 cmp #4
 bcc basicfix
 cmp #18
 beq basicfix
 cmp #19
 beq basicfix
 jsr istalk
 bcc basicfix
 ldx #0
 jsr keyword
 bcc :+
 lda j                       ; HILFE bleibt immer fest
 beq talkfix
: LDW ap,ibuf
 lda #255
 jsr kistart
 bcc talkfix
 rts
typedfix: lda inkind
 cmp #2
 bne talkfix
 jmp swfix
talkfix: ldx #0
 jsr wfix1
 jmp say
basicfix: LDW tx,ibuf
 jsr skip
 cmp #'?'
 beq bdir
 jsr isdig
 bcs bdir
 ldx #0
 jsr token
 bcs bdir
 ldx #0
 jsr keyword
 bcs :+
bdir: jmp direct
: jsr gstr
 lda cx
 beq :+
 jsr gnl
: jmp ready
ready: LDW ap,boot3
 jsr gstr
 jmp gnl
; ------------------------------------------------------------ Hauptschleife des Gastes
gloop: jsr k_frame
 jsr gdraw
 jsr gkeys
 jsr saytick
 jsr story
 jsr whisper
 jsr kitick
 jsr brun
 jsr snap
 jsr snd
 jsr net
 jmp gloop
; ------------------------------------------------------------ Schnappschuss alle 16 Bilder
snap: inc snapt
 lda snapt
 and #15
 bne :+
snapnow: lda snapc
 jsr snadr
 jsr k_stash
 inc snapc
 lda snapn
 cmp #250
 bcs :+
 inc snapn
: rts
snadr: sta tmp               ; REU = Nummer * 4096
 LDW k_c,GM
 lda #0
 sta k_r
 sta k_n
 lda tmp
 asl
 asl
 asl
 asl
 sta k_r+1
 lda tmp
 lsr
 lsr
 lsr
 lsr
 sta k_r+2
 lda #$10
 sta k_n+1
 rts
