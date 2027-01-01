; ============================================================ Kleines BASIC des Gastes: PRINT ? POKE PEEK LET GOTO IF THEN FOR TO STEP NEXT LIST RUN NEW REM END CLR
; Programm: je Zeile Laenge, Nummer (2), Text, $ff; Laenge 0 = Ende. Variablen A-Z, 16 Bit
.macro TXW                   ; naechstes Zeichen ohne Leerzeichen nach A
 jsr skip
.endmacro
direct: tsx
 stx errsp
 LDW tx,ibuf
 lda #0
 sta curln
 sta curln+1
 jsr skip
 jsr isdig
 bcc :+
 jmp edline
:
dir1: jsr stmts
 lda runf
 bne dir9
 lda jmpd                    ; NEXT ohne Programm: gleiche Zeile noch einmal
 cmp #2
 bne dir2
 inc dcnt                    ; Endlosschleifen lassen sich mit einer Taste abbrechen
 bne :+
 jsr k_frame
 jsr gdraw
 lda k_key
 beq :+
 jmp bbrk
: jsr skip
 cmp #$ff
 beq :+
 cmp #':'
 bne dir2
 jsr nxt
: jmp dir1
dcnt: .byte 0
dir2: lda needrdy
 beq dir9
 jmp ready
dir9: rts
needrdy: .byte 1
skip: ldy #0
: lda (tx),y
 bne :+
 inc tx
 bne :-
 inc tx+1
 bne :-
: rts
nxt: inc tx
 bne :+
 inc tx+1
: jmp skip
isdig: cmp #'0'
 bcc :+
 cmp #':'
 bcs :+
 sec
 rts
: clc
 rts
; Fehler Nummer X: Stapel zurueck, Meldung
berr: lda errl,x
 sta ap
 lda errh,x
 sta ap+1
 lda #0
 sta runf
 ldx errsp
 txs
 lda cx
 beq :+
 jsr gnl
: lda #'?'
 jsr gputc
 jsr gstr
 LDW ap,eerr
 jsr gstr
brin: lda curln
 ora curln+1
 beq :+
 LDW ap,ein
 jsr gstr
 lda curln
 ldx curln+1
 jsr gnum
: jsr gnl
 jmp ready
bbrk: lda cx
 beq :+
 jsr gnl
: LDW ap,ebrk
 jsr gstr
 jmp brin
errl: .byte <e0,<e1,<e2,<e3,<e4
errh: .byte >e0,>e1,>e2,>e3,>e4
e0: .byte "SYNTAX ",$ff
e1: .byte "UNDEF'D STATEMENT ",$ff
e2: .byte "ILLEGAL QUANTITY ",$ff
e3: .byte "OUT OF MEMORY ",$ff
e4: .byte "NEXT WITHOUT FOR ",$ff
eerr: .byte "ERROR",$ff
ein: .byte " IN ",$ff
ebrk: .byte "BREAK",$ff
syn: ldx #0
 jmp berr
gnum: cpx #$ea               ; ab 59904 ist es eine kleine negative Zahl
 bcc :+
 pha
 txa
 pha
 lda #'-'
 jsr gputc
 pla
 eor #255
 tax
 pla
 eor #255
 clc
 adc #1
 bne :+
 inx
: jsr k_dec
 ldx #0
: lda k_num,x
 bne :+
 inx
 bne :-
: lda k_num,x
 bmi :+
 stx tmp+5
 jsr gputc
 ldx tmp+5
 inx
 bne :-
: rts
; ------------------------------------------------------------ Anweisungen ab tx bis Zeilenende
stmts: jsr stmt
 lda jmpd
 bne :+
 jsr skip
 cmp #':'
 bne :+
 jsr nxt
 jmp stmts
: cmp #$ff
 beq :+
 lda jmpd
 bne :+
 jmp syn
: rts
jmpd: .byte 0                ; Sprung ausgefuehrt: Rest der Zeile gilt nicht
stmt: lda #0
 sta jmpd
 lda #1
 sta needrdy
 jsr skip
 cmp #$ff
 bne :+
 rts
: cmp #':'
 bne :+
 rts
: cmp #'?'
 bne :+
 jsr nxt
 jmp bprint
: ldx #0
 jsr token
 jcc let
 lda sth,x
 pha
 lda stl,x
 pha
 rts
stl: .byte <(bprint-1),<(bpoke-1),<(bgoto-1),<(bif-1),<(bfor-1),<(bnext-1),<(blist-1),<(brunp-1),<(bnew-1),<(brem-1),<(bend-1),<(let-1),<(bclr-1),<(bload-1),<(bload-1),<(bsys-1)
sth: .byte >(bprint-1),>(bpoke-1),>(bgoto-1),>(bif-1),>(bfor-1),>(bnext-1),>(blist-1),>(brunp-1),>(bnew-1),>(brem-1),>(bend-1),>(let-1),>(bclr-1),>(bload-1),>(bload-1),>(bsys-1)
kwt: .byte "PRINT",$ff,"POKE",$ff,"GOTO",$ff,"IF",$ff,"FOR",$ff,"NEXT",$ff,"LIST",$ff,"RUN",$ff,"NEW",$ff,"REM",$ff,"END",$ff,"LET",$ff,"CLR",$ff,"LOAD",$ff,"SAVE",$ff,"SYS",$ff,$fe
kwe: .byte "THEN",$ff,"TO",$ff,"STEP",$ff,"PEEK",$ff,"RND",$ff,$fe
; Schluesselwort aus kwt+X an tx? C=1, X = Nummer, tx dahinter
token: stx tmp
 lda #0
 sta tmp+1
tk1: ldy #0
: lda kwt,x
 bmi tk3
 cmp (tx),y
 bne tk2
 inx
 iny
 bne :-
tk2: lda kwt,x               ; naechstes Wort
 bmi :+
 inx
 bne tk2
: inx
 inc tmp+1
 lda kwt,x
 cmp #$fe
 bne tk1
 clc
 rts
tk3: tya
 clc
 adc tx
 sta tx
 bcc :+
 inc tx+1
: ldx tmp+1
 sec
 rts
need: sta tmp+2              ; hier muss Zeichen A stehen
 jsr skip
 cmp tmp+2
 beq :+
 jmp syn
: jmp nxt
needkw: stx tmp+3            ; hier muss Wort X (0 THEN 1 TO 2 STEP) stehen
 jsr skip
 ldx #kwe-kwt
 jsr token
 bcc :+
 cpx tmp+3
 bne :+
 rts
: jmp syn
var: jsr skip                ; Variable -> X = Index*2
 cmp #'A'
 bcc :+
 cmp #'Z'+1
 bcs :+
 sec
 sbc #'A'
 asl
 pha
 jsr nxt
 pla
 tax
 rts
: jmp syn
let: jsr var
 txa
 pha
 lda #'='
 jsr need
 jsr expr
 pla
 tax
 lda va
 sta vars,x
 lda va+1
 sta vars+1,x
 rts
bprint: jsr skip
 cmp #$ff
 jeq bpnl
 cmp #':'
 jeq bpnl
bp1: jsr skip
 cmp #$ff
 jeq bp9
 cmp #':'
 jeq bp9
 cmp #';'
 bne :+
 jsr nxt
 jsr skip
 cmp #$ff
 jeq bpx
 cmp #':'
 jeq bpx
 jmp bp1
: cmp #','
 bne :++
: lda #0
 jsr gputc
 lda cx
 cmp #10
 beq :+
 cmp #20
 beq :+
 cmp #30
 beq :+
 cmp #0
 bne :-
: jsr skip
 cmp #','
 bne :+
 jsr nxt
 jmp bp1
: cmp #2                     ; "Text", auch mit zwei Hochkommas
 beq bps
 cmp #7
 bne :+
 ldy #1
 lda (tx),y
 cmp #7
 bne :+
 inc tx
 bne bps
 inc tx+1
 bne bps
: jsr expr
 lda va
 ldx va+1
 cpx #$ea
 bcs :+
 pha
 txa
 pha
 lda #0
 jsr gputc
 pla
 tax
 pla
: jsr gnum
 lda #0
 jsr gputc
 jmp bp1
bps: inc tx
 bne :+
 inc tx+1
: ldy #0
 lda (tx),y
 bmi bp1x
 cmp #2
 beq :+
 cmp #7
 bne :++
 iny
 lda (tx),y
 cmp #7
 bne :++
 inc tx
 bne :+
 inc tx+1
: inc tx
 bne bp1x
 inc tx+1
bp1x: jmp bp1
: ldy #0
 lda (tx),y
 jsr gputc
 jmp bps
bp9: lda cx
 beq bpx
bpnl: jsr gnl
bpx: rts
; Adresse va: C=1 im Gastspeicher, ap zeigt darauf. Sonst Z=1: Rahmen usw.
adr: lda va+1
 cmp #$10
 bcc ad1
 sec                         ; 37888-38911 = Dachboden
 sbc #$88
 cmp #$0c
 bcc ad9
 cmp #$10
 bcs ad9
ad1: clc
 adc #>GM
 sta ap+1
 lda va
 sta ap
 sec
 rts
ad9: clc
 rts
bpoke: jsr expr
 lda va
 pha
 lda va+1
 pha
 lda #','
 jsr need
 jsr expr
 lda va
 sta tmp+4
 ldx va+1
 pla
 sta va+1
 pla
 sta va
 cpx #0
 beq :+
 ldx #2
 jmp berr
: jsr adr
 bcc bpk2
 jsr locked                  ; Systemzellen sind verplombt
 bcc :+
 LDW ap,tplomb
 jsr gstr
 jmp gnl
: ldy #0
 lda tmp+4
 sta (ap),y
 rts
bpk2: lda va+1
 cmp #$d0
 bne bpk3
 lda va
 cmp #$20
 bne :+
 lda tmp+4
 and #15
 sta bord
 rts
: cmp #$21
 bne bpk9
 lda tmp+4
 and #15
 sta back
 rts
bpk3: cmp #$d4               ; der Gast hat einen echten SID
 bne bpk9
 ldx va
 cpx #25
 bcs bpk9
 lda tmp+4
 sta $d400,x
bpk9: rts
tplomb: .byte "FINGER WEG, DAVON LEBE ICH.",$ff
; C=1: ap zeigt auf Systemzelle (Zeilen 12, 768-831)
locked: lda ap+1
 cmp #>GS
 bne :+
 lda ap
 cmp #64
 bcs :+
 sec
 rts
: clc
 rts
bgoto: jsr expr
gotova: jsr findln
 bcs :+
 ldx #1
 jmp berr
: lda ap
 sta pcl
 lda ap+1
 sta pch
 lda #1
 sta jmpd
 sta runf
 rts
; Zeile va suchen: C=1 ap zeigt darauf; sonst zeigt ap auf die erste groessere
findln: LDW ap,GPRG
fl1: ldy #0
 lda (ap),y
 beq fl8
 iny
 iny
 lda (ap),y
 cmp va+1
 bcc fl2
 bne fl8
 dey
 lda (ap),y
 cmp va
 beq fl9
 bcs fl8
fl2: jsr nextln
 jmp fl1
fl8: clc
 rts
fl9: sec
 rts
nextln: ldy #0               ; ap += Laenge+3
 lda (ap),y
 clc
 adc #3
 clc
 adc ap
 sta ap
 bcc :+
 inc ap+1
: rts
bif: jsr expr
 lda va
 ora va+1
 pha
 ldx #0
 jsr needkw
 pla
 bne :++
: ldy #0                     ; falsch: Rest der Zeile ueberspringen
 lda (tx),y
 bmi :+++
 inc tx
 bne :-
 inc tx+1
 bne :-
: jsr skip
 jsr isdig
 bcc :+
 jmp bgoto
: jmp stmt
: rts
bfor: jsr var
 txa
 pha
 lda #'='
 jsr need
 jsr expr
 pla
 tax
 lda va
 sta vars,x
 lda va+1
 sta vars+1,x
 lda fsp
 cmp #3
 bcc :+
 ldx #3
 jmp berr
: asl
 asl
 asl
 pha
 tay
 lda pch                     ; Bits 6,7: Seite der Programmzeile
 lsr
 ror
 ror
 and #$c0
 sta tmp
 txa
 ora tmp
 sta fst,y
 ldx #1
 jsr needkw
 jsr expr
 pla
 tay
 lda va
 sta fst+1,y
 lda va+1
 sta fst+2,y
 lda #1
 sta fst+3,y
 lda #0
 sta fst+4,y
 tya
 pha
 jsr skip
 ldx #kwe-kwt
 jsr token
 pla
 tay
 bcc :+
 tya
 pha
 jsr expr
 pla
 tay
 lda va
 sta fst+3,y
 lda va+1
 sta fst+4,y
: lda tx                     ; Ruecksprung: Text und Zeile
 sta fst+5,y
 lda tx+1
 sta fst+6,y
 inc fsp
 lda pcl                     ; Zeilennummer reicht als Versatz in der Programmseite
 sta fst+7,y
 rts
bnext: lda fsp
 bne :+
 ldx #4
 jmp berr
: jsr skip
 cmp #'A'
 bcc :+
 cmp #'Z'+1
 bcs :+
 jsr nxt
: lda fsp
 sec
 sbc #1
 asl
 asl
 asl
 tay
 lda fst,y
 and #$3f
 tax
 lda vars,x
 clc
 adc fst+3,y
 sta vars,x
 sta tmp
 lda vars+1,x
 adc fst+4,y
 sta vars+1,x
 sta tmp+1
 lda fst+4,y                 ; negative Schrittweite?
 bmi :+
 lda fst+1,y
 cmp tmp
 lda fst+2,y
 sbc tmp+1
 bcs bnl
 bcc bnx
: lda tmp+1
 bmi bnx
 lda tmp
 cmp fst+1,y
 lda tmp+1
 sbc fst+2,y
 bcc bnx
bnl: lda fst+5,y
 sta tx
 lda fst+6,y
 sta tx+1
 lda fst+7,y
 sta pcl
 lda fst,y
 asl
 rol
 rol
 and #3
 ora #>GPRG
 sta pch
 lda #2                      ; weiter mitten in der Zeile
 sta jmpd
 rts
bnx: dec fsp
 rts
bnew: lda #0
 sta GPRG
 sta runf
brem: ldy #0
: lda (tx),y
 bmi :+
 inc tx
 bne :-
 inc tx+1
 bne :-
: rts
bend: lda #0
 sta runf
 lda #1
 sta jmpd
 rts
bclr: ldx #51
 lda #0
: sta vars,x
 dex
 bpl :-
 sta fsp
 rts
bload: jsr brem
 LDW ap,tload
 jsr gstr
 jmp gnl
tload: .byte "PRESS PLAY ON TAPE. ACH NEIN.",$ff
bsys: jsr brem
 LDW ap,tsys
 jsr gstr
 jmp gnl
tsys: .byte "DA GEHE ICH NICHT REIN.",$ff
brunp: jsr bclr
 lda #<GPRG
 sta pcl
 lda #>GPRG
 sta pch
 lda #1
 sta runf
 sta jmpd
 lda #0
 sta tph
 rts
blist: LDW ap,GPRG
bl1: ldy #0
 lda (ap),y
 beq bl9
 iny
 lda (ap),y
 pha
 iny
 lda (ap),y
 tax
 pla
 jsr gnum
 lda #0
 jsr gputc
 ldy #3
: lda (ap),y
 bmi :+
 sty tmp+4
 jsr gputc
 ldy tmp+4
 iny
 bne :-
: jsr gnl
 jsr nextln
 jmp bl1
bl9: rts
; ------------------------------------------------------------ laufendes Programm: einige Anweisungszeilen je Bild
brun: lda runf
 bne :+
 rts
: tsx
 stx errsp
 lda #0
 sta curln
 sta curln+1
 lda #3
 sta cc
br1: lda pcl
 sta ap
 lda pch
 sta ap+1
 lda tph                     ; mitten in einer Zeile (nach NEXT)?
 beq br2
 sta tx+1
 lda tpl
 sta tx
 lda #0
 sta tph
 beq br3
br2: ldy #0
 lda (ap),y
 beq brend
 lda ap
 clc
 adc #3
 sta tx
 lda ap+1
 adc #0
 sta tx+1
br3: ldy #1
 lda (ap),y
 sta curln
 iny
 lda (ap),y
 sta curln+1
 jsr skip
 cmp #':'
 bne :+
 jsr nxt
: jsr stmts
 lda runf
 beq brend
 lda jmpd
 cmp #1
 beq br4
 cmp #2
 bne :+
 lda tx                      ; NEXT: Text hinter FOR
 sta tpl
 lda tx+1
 sta tph
 bne br4
: lda pcl
 sta ap
 lda pch
 sta ap+1
 jsr nextln
 lda ap
 sta pcl
 lda ap+1
 sta pch
br4: dec cc
 jne br1
 rts
brend: lda #0
 sta runf
 lda cx
 beq :+
 jsr gnl
: jmp ready
; ------------------------------------------------------------ Programmzeile einfuegen, ersetzen, loeschen
edline: jsr number
 lda va
 sta vb
 lda va+1
 sta vb+1
 jsr findln
 bcc ed2
 ldy #0                      ; alte Zeile weg
 lda (ap),y
 clc
 adc #3
 tay
 lda ap
 sta bp
 lda ap+1
 sta bp+1
 sty tmp
ed1: lda bp                    ; hinter dem Programm liegt der Dachboden: von dort nichts holen
 clc
 adc tmp
 lda bp+1
 adc #0
 cmp #>GATT
 lda #0
 bcs :+
 ldy tmp
 lda (bp),y
: ldy #0
 sta (bp),y
 inc bp
 bne :+
 inc bp+1
: lda bp+1
 cmp #>GATT
 bcc ed1
ed2: jsr skip
 cmp #$ff
 bne :+
 rts
: lda ap                     ; noch Platz?
 pha
 lda ap+1
 pha
 LDW ap,GPRG
: ldy #0
 lda (ap),y
 beq :+
 jsr nextln
 jmp :-
: lda ap+1
 cmp #>GATT-1
 bcc :+
 lda ap
 cmp #$a0
 bcc :+
 ldx #3
 jmp berr
: pla
 sta ap+1
 pla
 sta ap
 ldy #0                     ; Laenge des Textes mit $ff
: lda (tx),y
 bmi :+
 iny
 bne :-
: iny
 sty tmp
 tya
 clc
 adc #3
 sta tmp+1
 LDW bp,GATT-48              ; Platz schaffen, von hinten
ed3: ldy #0
 lda (bp),y
 ldy tmp+1
 sta (bp),y
 lda bp
 cmp ap
 bne :+
 lda bp+1
 cmp ap+1
 beq ed4
: lda bp
 bne :+
 dec bp+1
: dec bp
 jmp ed3
ed4: ldy #0
 lda tmp
 sta (ap),y
 iny
 lda vb
 sta (ap),y
 iny
 lda vb+1
 sta (ap),y
 lda ap
 clc
 adc #3
 sta ap
 bcc :+
 inc ap+1
: ldy #0
: lda (tx),y
 sta (ap),y
 iny
 cpy tmp
 bne :-
 rts
; ------------------------------------------------------------ Ausdruecke -> va
number: lda #0
 sta va
 sta va+1
: ldy #0
 lda (tx),y
 jsr isdig
 bcc :++
 sbc #'0'
 pha
 lda va                      ; *10
 ldx va+1
 stx tmp+1
 asl
 rol tmp+1
 asl
 rol tmp+1
 clc
 adc va
 sta va
 lda tmp+1
 adc va+1
 sta va+1
 asl va
 rol va+1
 pla
 clc
 adc va
 sta va
 bcc :+
 inc va+1
: inc tx
 bne :--
 inc tx+1
 bne :--
: jmp skip
push2: pla                   ; va auf den Stapel
 sta tmp
 pla
 sta tmp+1
 lda va
 pha
 lda va+1
 pha
 lda tmp+1
 pha
 lda tmp
 pha
 rts
pop2: pla                    ; -> vb (linker Wert)
 sta tmp
 pla
 sta tmp+1
 pla
 sta vb+1
 pla
 sta vb
 lda tmp+1
 pha
 lda tmp
 pha
 rts
expr: jsr sum
ex1: jsr skip
 ldx #0                      ; Maske 1 < 2 = 4 >
ex2: cmp #'<'
 bne :+
 inx
 bne ex3
: cmp #'='
 bne :+
 inx
 inx
 bne ex3
: cmp #'>'
 bne ex4
 inx
 inx
 inx
 inx
ex3: txa
 pha
 jsr nxt
 pla
 tax
 jsr skip
 jmp ex2
ex4: cpx #0
 bne :+
 rts
: txa
 sta cc2
 pha
 jsr push2
 jsr sum
 jsr pop2
 pla
 sta cc2
 lda vb                      ; vb ? va
 cmp va
 bne :+
 lda vb+1
 cmp va+1
 bne :+
 lda #2
 bne ex5
: lda vb
 cmp va
 lda vb+1
 sbc va+1
 lda #1
 bcc ex5
 lda #4
ex5: and cc2
 beq :+
 lda #255
: sta va
 sta va+1
 jmp ex1
cc2: .byte 0
sum: jsr term
su1: jsr skip
 cmp #'+'
 bne :+
 jsr nxt
 jsr push2
 jsr term
 jsr pop2
 lda vb
 clc
 adc va
 sta va
 lda vb+1
 adc va+1
 sta va+1
 jmp su1
: cmp #'-'
 bne :+
 jsr nxt
 jsr push2
 jsr term
 jsr pop2
 lda vb
 sec
 sbc va
 sta va
 lda vb+1
 sbc va+1
 sta va+1
 jmp su1
: rts
term: jsr fac
te1: jsr skip
 cmp #'*'
 bne te3
 jsr nxt
 jsr push2
 jsr fac
 jsr pop2
 lda #0
 sta tmp
 sta tmp+1
 ldx #16
: asl tmp
 rol tmp+1
 asl vb
 rol vb+1
 bcc :+
 lda tmp
 clc
 adc va
 sta tmp
 lda tmp+1
 adc va+1
 sta tmp+1
: dex
 bne :--
 lda tmp
 sta va
 lda tmp+1
 sta va+1
 jmp te1
te3: cmp #'/'
 bne te9
 jsr nxt
 jsr push2
 jsr fac
 jsr pop2
 lda va
 ora va+1
 bne :+
 ldx #2
 jmp berr
: lda #0
 sta tmp
 sta tmp+1
 ldx #16
: asl vb
 rol vb+1
 rol tmp
 rol tmp+1
 lda tmp
 sec
 sbc va
 tay
 lda tmp+1
 sbc va+1
 bcc :+
 sta tmp+1
 sty tmp
 inc vb
: dex
 bne :--
 lda vb
 sta va
 lda vb+1
 sta va+1
 jmp te1
te9: rts
fac: jsr skip
 jsr isdig
 bcc :+
 jmp number
: cmp #'('
 bne :+
 jsr nxt
 jsr expr
 lda #')'
 jmp need
: cmp #'-'
 bne :+
 jsr nxt
 jsr fac
 lda #0
 sec
 sbc va
 sta va
 lda #0
 sbc va+1
 sta va+1
 rts
: ldx #kwe-kwt
 jsr token
 bcs :+
 jsr var
 lda vars,x
 sta va
 lda vars+1,x
 sta va+1
 rts
: cpx #3
 beq :+
 cpx #4
 beq :++
 jmp syn
: lda #'('
 jsr need
 jsr expr
 lda #')'
 jsr need
 jsr peek
 sta va
 lda #0
 sta va+1
 rts
: lda #'('                   ; RND(N): 0 .. N-1
 jsr need
 jsr expr
 lda #')'
 jsr need
 lda va
 sta tmp+2
 jsr k_rnd
 sta tmp+3
 lda #0
 sta va+1
 ldx #8
: lsr tmp+3
 bcc :+
 clc
 adc tmp+2
: ror
 dex
 bne :--
 sta va
 rts
peek: jsr adr
 bcc :+
 ldy #0
 lda (ap),y
 rts
: lda va+1
 cmp #$d0
 bne :++
 lda va
 cmp #$20
 bne :+
 lda bord
 rts
: cmp #$21
 bne :+
 lda back
 rts
: jmp k_rnd
