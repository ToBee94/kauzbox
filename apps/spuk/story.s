; ============================================================ Die Geschichte: Stufen, Kunos Saetze, Antworten
; Stufe s: Einstieg beim ersten Bild (tml=tmh=0), danach jedes Bild. Kuno muss erst ausreden.
gost: sta stage
 lda #0
 sta tml
 sta tmh
 sta remind
 rts
.macro GOST n
 lda #n
 jmp gost
.endmacro
story: lda sayh
 beq :+
 rts
: lda tml
 ora tmh
 pha
 inc tml
 bne :+
 inc tmh
: ldx stage
 lda sjh,x
 sta ap+1
 lda sjl,x
 sta ap
 pla                         ; Z=1: erstes Bild der Stufe
 jmp (ap)
sjl: .byte <s0,<s1,<s2,<s3,<s4,<s5,<s6,<s7,<s8,<s9,<s10,<s11,<s12,<s13,<s14,<s15,<s16,<s17,<s18,<s19,<s20
sjh: .byte >s0,>s1,>s2,>s3,>s4,>s5,>s6,>s7,>s8,>s9,>s10,>s11,>s12,>s13,>s14,>s15,>s16,>s17,>s18,>s19,>s20
; 0: der Startschirm. Nach der ersten Zeile (oder 14 s) antwortet jemand
s0: lda ended
 beq :+
 GOST 19
: lda lines
 bne :+
 lda tmh
 cmp #2
 bcs :+
 rts
: GOST 1
s1: lda lines                ; erst wenn der Spieler eine Pause macht
 cmp #6
 bcs :+
 lda cx
 ora runf
 bne :++
 lda tml
 cmp #110
 bcs :+
 rts
: jmp s1b
: lda #1
 sta tml
 rts
s1b: SAY t_hallo
 GOST 2
s2: bne :+
 lda #1
 sta inkind
 lda #0
 sta answ
: lda answ
 beq sr
 lda #0
 sta inkind
 GOST 3
sr: rts
s3: SAY t_kuno
 GOST 4
; 4: dunkel, bis das Licht-Byte nicht mehr 0 ist
s4: bne :+
 lda #0
 sta light
 sta back
 sta bord
 lda #12
 sta fore
: lda C_LICHT
 bne :+
 ldx #0
 jmp nag
: lda #1
 sta light
 lda #6
 sta back
 lda #14
 sta bord
 sta fore
 jsr sndhit
 GOST 5
s5: SAY t_licht
 GOST 6
s6: lda tml                  ; das Zimmer
 cmp #60
 bcs :+
 rts
: lda #0
 sta door
 jsr room
 lda #13
 sta cy
 SAY t_tuer
 GOST 7
s7: lda C_S1
 cmp #7
 bne :+
 lda C_S2
 cmp #1
 bne :+
 lda C_S3
 cmp #9
 bne :+
 GOST 8
: ldx #1
 jmp nag
s8: lda #1
 sta door
 jsr room
 jsr sndhit
 SAY t_offen
 GOST 9
s9: lda tml
 cmp #50
 bcs :+
 rts
: lda #0
 sta kunox
 sta secd
 sta cycl
 jsr gcls
 jsr hall
 lda #11
 sta cy
 SAY t_flur
 GOST 10
; 10: Kuno laeuft durch den Flur, solange ZAEHLER noch nicht 0 ist
s10: inc secd
 lda secd
 cmp #25
 bcs :+
 rts
: lda #0
 sta secd
 lda C_ZAHL
 beq :+
 dec C_ZAHL
 lda kunox
 clc
 adc #1
 sta kunox
 jsr sndstep
 jsr hall
 lda kunox
 cmp #36
 bcc :++
 GOST 11
: lda #9                     ; Tuer zu, alles von vorn
 sta C_ZAHL
 lda #0
 sta kunox
 jsr sndhit
 jsr hall
 inc cycl
 lda cycl
 and #3
 cmp #1
 bne :+
 SAY t_langsam
: rts
s11: SAY t_stimme
 GOST 12
; 12: das Wort steht kurz im Speicher und auf dem Schirm, dann ist es weg
s12: bne :++
 ldx #4
: lda tsalat,x
 sta C_WORT,x
 dex
 bpl :-
 LDW ap,t_wort
 jsr gstr
: lda tml
 cmp #70
 bcs :+
 rts
: ldx #4
: lda #'*'
 sta C_WORT,x
 dex
 bpl :-
 lda #0
 sta cx
 LDW ap,t_wortx
 jsr gstr
 jsr gnl
 SAY t_zuspaet
 lda #2
 sta inkind
 lda #0
 sta answ
 GOST 13
s13: lda answ
 bne :+
 ldx #2
 jmp nag
: lda #0
 sta inkind
 SAY t_salat
 GOST 14
s14: jsr gcls
 inc cy
 SAY t_loesch
 lda #0
 sta cycl
 GOST 15
; 15: der Loescher sucht alle 9 s den Namen auf der Liste
s15: lda cycl                ; nach dem dritten Mal hat er es nicht mehr so eilig
 cmp #3
 lda tmh
 bcc :+
 sbc #4
 bcc :++
 lda #1
: cmp #1
 bcs :++
: rts
: jsr kicancel
 jsr gnl
 LDW ap,t_suche
 jsr gstr
 ldx #0
: lda C_LIST,x
 cmp #96
 bcc :+
 lda #'?'
: stx tmp+5
 jsr gputc
 ldx tmp+5
 inx
 cpx #4
 bne :--
 ldx #3
: lda C_LIST,x
 cmp tkuno,x
 bne :+
 dex
 bpl :-
 jsr sndhit
 inc cycl
 lda cycl
 and #3
 cmp #1
 beq :++
 SAY t_gefunden2
 GOST 15
: jsr isyou                  ; steht jetzt der Spieler darauf?
 bcs :++
 SAY t_nicht
 GOST 16
: SAY t_gefunden
 GOST 15
: SAY t_dich
 GOST 16
isyou: ldx #3
: lda C_LIST,x
 cmp C_NAME,x
 bne :+
 dex
 bpl :-
 sec
 rts
: clc
 rts
s16: SAY t_mauer
 GOST 17
s17: lda C_BES
 beq :+
 ldx #3
 jmp nag
: jsr sndhit
 SAY t_frei
 GOST 18
; 18: Neustart, diesmal stimmt die Zahl
s18: lda tml
 cmp #120
 bcs :+
 rts
: lda #1
 sta ended
 lda #0
 sta visits
 jmp restart
s19: lda tml                 ; der leere Startschirm, dann Augen hinter READY
 cmp #200
 bcs :+
 rts
: jsr sndhit
 GOST 20
s20: jsr owl
 lda tmh
 cmp #2
 bcs :+
 rts
: lda tml
 bne :+
 lda tmh
 cmp #2
 bne :+
 SAY t_ende
: rts
; Kaeuzin hinter dem Text am Ende
owl: lda #38
 sta $d000
 lda #62
 sta $d002
 lda #88
 sta $d001
 sta $d003
 lda #0
 sta $d010
 sta $d017
 sta $d01d
 sta $d025
 lda #1
 sta $d026
 lda #7
 sta $d027
 sta $d028
 lda #3
 sta $d01b
 sta $d01c
 sta $d015
 lda tml
 lsr
 lsr
 and #63
 tax
 lda #0
 cpx #56
 bcc :+
 lda owlf-56,x
: ora #$20
 sta SCR+$3f8
 sta SCR+$3f9
 rts
owlf: .byte 1,2,3,3,2,1,0,0
; Kuno wird ungeduldig: alle ~25 s Hinweis X
nag: lda remind
 cmp #3
 bcs :+
 lda tmh
 cmp #5
 bcc :+
 lda #1
 sta tml
 lda #0
 sta tmh
 inc remind
 lda ngl,x
 sta ap
 lda ngh,x
 sta ap+1
 jmp say
: rts
ngl: .byte <n0,<n1,<n2,<n3
ngh: .byte >n0,>n1,>n2,>n3
n0: .byte "F7. UND DANN ZUM GELBEN TURM.",$fe,"ICH SITZE IM DUNKELN.",$ff
n1: .byte "DAS BILD AN DER WAND HAT DREI ZIFFERN.",$fe,"UND DAS SCHLOSS HAT DREI T]RME.",$ff
n2: .byte "F7, DANN F1: DIE ZEIT L[UFT ZUR]CK.",$fe,"DIE T]RME WISSEN DAS WORT NOCH.",$ff
n3: .byte "ICH SITZE AUF 38911, HINTEN RECHTS.",$fe,"MACH AUS MEINER 1 EINE 0.",$ff
; ------------------------------------------------------------ Zimmer und Flur in den Gastschirm malen (Zeilen 0-11)
room: jsr gcls
 LDW ap,troom
 lda #0
 sta i
: ldx i
 ldy #4
 jsr gat
 lda ap                      ; je Zeile 33 Byte
 clc
 adc #33
 sta ap
 bcc :+
 inc ap+1
: inc i
 lda i
 cmp #11
 bne :--
 lda door
 beq :++
 lda #3                      ; Tuer offen: Fluegel weg
 sta i
: ldx i
 LDW ap,topen
 ldy #26
 jsr gat
 inc i
 lda i
 cmp #10
 bne :-
: rts
topen: .byte 0,0,112,113,114,0,$ff
.macro RL txt
 .byte txt,$ff
.endmacro
.charmap 35,79
.charmap 61,80
.charmap 33,81
troom: RL "################################"
 RL "#                              #"
 RL "#    #######         #######   #"
 RL "#    #     #        #      #   #"
 RL "#    #7 1 9#        #      #   #"
 RL "#    #     #        #    * #   #"
 RL "#    #######        #  ### #   #"
 RL "#           __      #  ### #   #"
 RL "#  ======  !__!     #      #   #"
 RL "#  !    !  !  !     #      #   #"
 RL "################################"
hall: ldx #0
: lda thall,x
 sta GSCR+2*40,x
 sta GSCR+8*40,x
 txa                         ; Lampen und Bodenfugen
 and #7
 tay
 lda tlamp,y
 sta GSCR+3*40,x
 lda tfloor,y
 sta GSCR+7*40,x
 lda #0
 sta GSCR+4*40,x
 sta GSCR+5*40,x
 sta GSCR+6*40,x
 sta GSCR+40,x
 inx
 cpx #40
 bne :-
 lda #5                      ; Tuer am Ende: die letzten fuenf Schritte faellt sie zu
 sec
 sbc C_ZAHL
 bcs :+
 lda #0
: sta tmp
 ldx #0
: lda #0
 cpx tmp
 bcs :+
 lda #79
: ldy hrow,x
 sta GSCR+3*40+37,y
 lda #67
 sta GSCR+3*40+38,y
 inx
 cpx #5
 bne :--
 ldx kunox
 lda #94
 sta GSCR+5*40,x
 lda #90
 sta GSCR+6*40,x
 LDW ap,tzahl
 ldx #1
 ldy #1
 jsr gat
 lda C_ZAHL
 ldx #0
 jsr lnum0
 ldy #22
 ldx #0
: lda k_num,x
 beq :+
 bmi :++
 sta GSCR+40,y
 iny
: inx
 bne :--
: rts
hrow: .byte 0,40,80,120,160
tlamp: .byte 0,0,0,71,75,0,0,0
tfloor: .byte 0,0,0,0,0,0,0,13
lnum0: jsr k_dec             ; Vornullen werden 0
 rts
tzahl: .byte "DIE T]R SCHLIESST IN",$ff
thall: .byte "########################################"
.charmap 35,3
.charmap 61,29
.charmap 33,1
; ------------------------------------------------------------ Eingaben, die kein BASIC sind
storyin: cmp #1
 bne spass
 ldy #7                      ; Name: 8 Zeichen
: lda ibuf,y
 cmp #$ff
 bne :+
 lda #0
: sta C_NAME,y
 dey
 bpl :--
 ldy #0                      ; hinter dem Ende ist nichts
stn: lda ibuf,y
 bmi stn2
 iny
 cpy #8
 bne stn
 beq stn3
stn2: lda #0
: sta C_NAME,y
 iny
 cpy #8
 bne :-
stn3: lda #1
 sta answ
 rts
spass: ldx #0                 ; Passwort irgendwo in der Zeile
sw1: ldy #0
: lda ibuf,x
 bmi sw9
 cmp tsalat,y
 bne sw2
 inx
 iny
 cpy #5
 bne :-
 lda #1
 sta answ
 rts
sw2: tya
 beq :+
 dex
 dey
 bne sw2
: inx
 bne sw1
sw9: ldx #0
 jsr keyword
 bcc :+
 lda j
 beq swfix
: LDW ap,ibuf
 lda #255
 jsr kistart
 bcc swfix
 rts
swfix: ldx #0
 jsr keyword
 bcs :+
 LDW ap,t_falsch
: jmp say
tsalat: .byte "SALAT"
; Stichwort in ibuf (X=0) oder wt (X=1)? C=1: ap = Antwort
keyword: cpx #0
 bne :+
 LDW tx,ibuf
 jmp kw0
: LDW tx,wt
kw0: LDW bp,kwords
 lda #0
 sta j                       ; Nummer
kw1: lda tx                  ; Wort bp irgendwo in tx?
 sta tmp
 lda tx+1
 sta tmp+1
kw2: ldy #0
: lda (bp),y
 bmi kwhit
 cmp (tmp),y
 bne :+
 iny
 bne :-
: ldy #0
 lda (tmp),y
 bmi kwno
 inc tmp
 bne kw2
 inc tmp+1
 bne kw2
kwno: ldy #0                 ; naechstes Wort
: lda (bp),y
 bmi :+
 iny
 bne :-
: iny
 tya
 clc
 adc bp
 sta bp
 bcc :+
 inc bp+1
: inc j
 ldy #0
 lda (bp),y
 cmp #$fe
 bne kw1
 clc
 rts
kwhit: ldx j
 bne :+
 ldx stage                   ; HILFE haengt von der Stufe ab
 lda hstg,x
 tax
 lda hpl,x
 sta ap
 lda hph,x
 sta ap+1
 sec
 rts
: lda anl-1,x
 sta ap
 lda anh-1,x
 sta ap+1
 sec
 rts
kwords: .byte "HILFE",$ff,"KUNO",$ff,"WER",$ff,"HALLO",$ff,"LICHT",$ff,"T]R",$ff,"SALAT",$ff,"KAUZ",$ff,"EULE",$ff,"ANGST",$ff,"LIEBE",$ff,"WARUM",$ff,"1985",$ff,"TSCH]SS",$ff,"ESSEN",$ff,"INTERNET",$ff,"WETTER",$ff,"GEIST",$ff,"BUH",$ff,$fe
anl: .byte <a1,<a2,<a3,<a4,<a5,<a6,<a7,<a7,<a8,<a9,<a10,<a11,<a12,<a13,<a14,<a15,<a16,<a17
anh: .byte >a1,>a2,>a3,>a4,>a5,>a6,>a7,>a7,>a8,>a9,>a10,>a11,>a12,>a13,>a14,>a15,>a16,>a17
a1: .byte "JA?",$ff
a2: .byte "KUNO.",$ff
a3: .byte "HALLO!",$ff
a4: .byte "HELL IST BESSER.",$ff
a5: .byte "DIE IST MEISTENS ZU.",$ff
a6: .byte "KARTOFFELSALAT? ICH HAB HUNGER.",$ff
a7: .byte "DER SITZT HINTER READY.",$fe,"DER SAGT NIE WAS.",$ff
a8: .byte "NUR VOR DEM L\SCHER.",$ff
a9: .byte "KEINE AHNUNG.",$ff
a10: .byte "WEISS ICH NICHT.",$ff
a11: .byte "DA WOLLTE ICH NUR KURZ SPEICHERN.",$ff
a12: .byte "JA, TSCH]SS!",$ff
a13: .byte "BEI UNS GIBT ES KARTOFFELSALAT.",$ff
a14: .byte "KENN ICH NICHT. WAS IST DAS?",$ff
a15: .byte "HIER DRIN IST ES IMMER WARM.",$ff
a16: .byte "ICH BIN KEIN GEIST!",$ff
a17: .byte "HAHA.",$ff
hstg: .byte 0,0,0,1,1,1,2,2,3,3,3,4,4,4,5,5,6,6,7,7,7
hpl: .byte <h0,<h1,<h2,<h3,<h4,<h5,<h6,<h7
hph: .byte >h0,>h1,>h2,>h3,>h4,>h5,>h6,>h7
h0: .byte "TIPP IRGENDWAS UND DR]CK RETURN.",$ff
h1: .byte "F7, ZUM GELBEN TURM, FEUER, HOCH, F7.",$fe,"ODER POKE 524,1. WIE DU WILLST.",$ff
h2: .byte "BILD: 7 1 9. DREI T]RME: DAS SCHLOSS.",$ff
h3: .byte "DER Z[HLER IST NUR EIN BYTE.",$fe,"MACH IHN GROSS, DANN HABE ICH ZEIT.",$ff
h4: .byte "F7, DANN F1 HALTEN, BIS DIE T]RME",$fe,"WIEDER BUCHSTABEN SIND. MERK DIR DAS.",$ff
h5: .byte "AUF DER LISTE STEHT K U N O.",$fe,"[NDERE EINEN BUCHSTABEN. IRGENDEINEN.",$ff
h6: .byte "DIE MAUER IST 255 HOCH. MACH EIN LOCH.",$fe,"DAHINTER, GANZ IN DER ECKE: ICH.",$ff
h7: .byte "DU HAST ALLES GESCHAFFT.",$ff
; ------------------------------------------------------------ Kunos Text
t_hallo: .byte "HALLO?",$fd,$fe,"NICHT ERSCHRECKEN.",$fd,$fe,"ICH BIN HIER DRIN.",$fd,$fe,"WIE HEISST DU?",$ff
t_kuno: .byte "HALLO ",$fc,". ICH BIN KUNO.",$fd,$fe,"ICH WOLLTE 1985 NUR KURZ SPEICHERN.",$fe,"SEITDEM STECK ICH HIER.",$fd,$fe,$fe,"SIEHST DU DIE ZAHL DA OBEN? 38910.",$fe,"DA M]SSTE 38911 STEHEN.",$fd,$fe,"DAS FEHLENDE BYTE BIN ICH.",$fd,$fe,$fe,"ES IST SO DUNKEL HIER UNTEN.",$fe,"DR]CK F7. DANN SIEHST DU, WO ICH BIN.",$ff
t_licht: .byte "OH. LICHT.",$fd,$fe,"ICH H[TTE AUFR[UMEN SOLLEN.",$fd,$ff
t_tuer: .byte "MEIN ZIMMER. DIE T]R HAT EIN SCHLOSS",$fe,"AUS DREI BYTES. ICH VERGESSE SIE IMMER,",$fe,"DARUM H[NGT DORT DAS BILD.",$ff
t_offen: .byte "KLICK. SIEBEN EINS NEUN. STIMMT.",$fd,$fe,"JETZT DER FLUR.",$fd,$ff
t_flur: .byte "ICH LAUFE, SO SCHNELL ICH KANN.",$fe,"DIE T]R GEHT GLEICH ZU, ",$fc,"!",$ff
t_langsam: .byte "MIST, ZU. ICH SCHAFF DAS NICHT.",$fe,"KANNST DU AN DER ZAHL WAS MACHEN?",$ff
t_stimme: .byte "GESCHAFFT!",$fd,$fe,"EINE STIMME FRAGT NACH EINEM WORT.",$fd,$ff
t_wort: .byte "DAS WORT HEISST SALAT",$ff
t_wortx: .byte "DAS WORT HEISST *****",$ff
t_zuspaet: .byte "WEG. HAST DU ES GESEHEN? ICH NICHT.",$fe,"ZEIT KANN MAN HIER ZUR]CKDREHEN: F7.",$fe,"DANN TIPP DAS WORT EIN.",$ff
t_salat: .byte "SALAT. STIMMT!",$fd,$fd,$ff
t_loesch: .byte "OH NEIN. DER L\SCHER KOMMT.",$fd,$fe,"ER HAT EINE LISTE MIT VIER BUCHSTABEN.",$fe,"DA STEHT MEIN NAME.",$ff
t_suche: .byte "L\SCHER SUCHT: ",$ff
t_gefunden: .byte "GEFUNDEN.",$fe,"AU! ER HAT MICH FAST GEHABT.",$fe,"MACH WAS MIT DER LISTE.",$ff
t_gefunden2: .byte "GEFUNDEN. AU.",$ff
t_nicht: .byte "KENNT HIER KEINER.",$fd,$fe,"ER GEHT WIEDER. DANKE, ",$fc,".",$fd,$fd,$ff
t_dich: .byte "GEFUNDEN: ",$fc,".",$fd,$fd,$fd,$fe,"WAR NUR SPASS. ER IST WEG.",$fd,$fd,$ff
t_mauer: .byte $fb,"JETZT WILL ICH NACH HAUSE.",$fd,$fe,"ICH WARTE AUF DEM DACHBODEN,",$fe,"ADRESSE 38911. DAVOR IST EINE MAUER.",$fe,"DORT STEHT EINE 1. DIE BIN ICH.",$fd,$fe,"MACH EINE 0 DRAUS, DANN KOMM ICH RAUS.",$ff
t_frei: .byte $fb,"ICH SEH DEN AUSGANG!",$fd,$fe,"ES RIECHT NACH KARTOFFELSALAT.",$fd,$fe,$fe,"DANKE, ",$fc,".",$fd,$fe,"TSCH]SS!",$fd,$fd,$ff
t_ende: .byte $fe,$fe,"HUHU.",$fd,$fe,$fe,"ENDE. (F7: NOCH EINMAL VON VORN)",$ff
t_falsch: .byte "DAS IST ES NICHT.",$ff
; ============================================================ Gefluestertes von den Handys: Art 1, hoechstens 24 Zeichen
net: jsr kiowe
net1: jsr k_evget
 bcc nt9
 lda k_ev+1
 cmp #30
 beq :+
 cmp #31
 bne :++
: jsr kiev
 jmp net1
: cmp #1
 bne net1
 lda wst
 bne ntbusy
 ldx k_ev+2
 beq net1
 cpx #25
 bcc :+
 ldx #24
: lda #$ff
 sta wt,x
 dex
: lda k_ev+3,x
 cmp #64
 bcc :+
 lda #0
: sta wt,x
 dex
 bpl :--
 lda k_ev
 sta wslot
 lda #1
 sta wst
 jmp net1
ntbusy: lda #0               ; gerade besetzt: das Handy soll es noch einmal versuchen
 sta k_sbuf+2
 lda #21
 ldx k_ev
 ldy #1
 jsr k_send
 jmp net1
nt9: lda k_net                ; Stand fuers Handy: Stufe, eingefroren, Name
 cmp #2
 beq :+
 lda #255
 sta stsent
 rts
: lda hmode
 beq :+
 lda #$80
: ora stage
 cmp stsent
 beq nt8
 sta tmp+3
 and #$7f
 sta k_sbuf+2
 ldx #0
 lda hmode
 beq :+
 inx
: stx k_sbuf+3
 ldx #7
: lda C_NAME,x
 sta k_sbuf+4,x
 dex
 bpl :-
 lda #22
 ldx #255
 ldy #10
 jsr k_send
 bcs nt8
 lda tmp+3
 sta stsent
nt8: rts
whisper: lda wst
 bne :+
 rts
: cmp #1
 bne wh2
 lda kist
 jne wh9
 lda sayh                    ; warten, bis Kuno und der Spieler nichts tippen
 ora runf
 jne wh9
 lda cx
 jne wh9
 lda stage
 cmp #19
 jeq wh9
 cmp #20
 bne :+
 lda tmh                     ; erst nach dem Schlusswort
 cmp #3
 jcc wh9
: LDW ap,tpsst                ; "PSST, ANNA: "
 jsr gstr
 lda wslot
 and #15
 asl
 asl
 asl
 tax
 ldy #8
 lda k_pname,x
 beq :++
: lda k_pname,x
 beq :+
 stx tmp+5
 sty tmp+3
 jsr gputc
 ldx tmp+5
 ldy tmp+3
 inx
 dey
 bne :-
: lda #':'
 jsr gputc
 lda #0
 jsr gputc
 LDW ap,wt
 jsr say
 lda #2
 sta wst
 rts
wh2: cmp #2
 bne wh9
 lda sayh
 bne wh9
 ldx #1
 jsr keyword
 bcc :+
 lda j
 beq wh3
: LDW ap,wt
 lda wslot
 jsr kistart
 bcc wh3
 lda #3
 sta wst
 rts
wh3: lda #0
 sta wst
 jsr wfix
 jsr tophone
 jmp say
wfix: ldx #1                 ; fester Satz auf Gefluestertes (1) oder Getipptes (0) -> ap
wfix1: jsr keyword
 bcs :+
 jsr k_rnd
 and #7
 tax
 lda dfl,x
 sta ap
 lda dfh,x
 sta ap+1
: rts
tophone: ldy #0              ; ap an das Handy, das gefluestert hat. ap bleibt
: lda (ap),y
 cmp #$ff
 beq :+
 sta k_sbuf+2,y
 iny
 cpy #120
 bne :-
: lda #20
 ldx wslot
 jmp k_send
wh9: rts
tpsst: .byte "PSST ",$ff
dfl: .byte <x0,<x1,<x2,<x3,<x4,<x5,<x6,<x7
dfh: .byte >x0,>x1,>x2,>x3,>x4,>x5,>x6,>x7
x0: .byte "H[?",$ff
x1: .byte "WEISS ICH NICHT.",$ff
x2: .byte "WAS MEINST DU?",$ff
x3: .byte "KANN SEIN.",$ff
x4: .byte "ACH SO.",$ff
x5: .byte "HM.",$ff
x6: .byte "NOCH MAL BITTE?",$ff
x7: .byte "VERSTEH ICH NICHT.",$ff
