; ============================================================ Bauen (Ueberlagerung bei $C000, solange kein Fernfenster gebraucht wird)
OVL=$C000
R_OVL=$3F0000
.segment "DATA"
ovl_src:
.org OVL
bau: lda #1
 sta nearv
 lda #0
 jsr sfx
 lda plx
 sta hdx
 lda ply
 sta hdy
 ldx plx                     ; vorhandenes Grundstueck laden
 lda ply
 jsr plotix
 beq bn1
 jsr slotadr
 lda #0
 sta $df02
 sta $df07
 lda #>plb16
 sta $df03
 lda #1
 sta $df08
 lda #$91
 sta $df01
 ldx #11
: lda rname,x
 sta hdn,x
 dex
 bpl :-
 lda own
 sta hdo
 bne bn2
bn1: ldx #0                  ; neu: flache Wiese mit Zaunpfaehlen in den Ecken
 txa
: sta plb16,x
 inx
 bne :-
 lda #$14
 sta plb16
 sta plb16+15
 sta plb16+240
 sta plb16+255
 lda #1
 sta hdo
 jsr mkname
bn2: jsr plbase
 lda hdb
 sta hdb
 lda #7
 sta curx
 sta cury
 lda #0
 sta tool
 sta held
 sta used
 sta dirty
 sta turn
 sta turn+1
 lda #6
 sta colr
 lda ang+1                   ; auf die naechste Himmelsrichtung drehen
 clc
 adc #$20
 and #$c0
 sta tang
 jsr bauhud
bl: jsr k_frame
 jsr netmin
 lda k_frm
 sec
 sbc frl
 beq :+
 sta nf
: lda k_frm
 sta frl
 jsr bctrl
 lda bend
 bne bx9
 lda tang                    ; Kamera sanft drehen
 sec
 sbc ang+1
 sta wt0
 beq :++
 bpl :+
 lda ang+1
 sbc #3
 sta ang+1
 lda wt0
 cmp #256-4
 bcc :++
 bcs :+++
: lda ang+1
 clc
 adc #4
 sta ang+1
 lda wt0
 cmp #5
 bcs :+
 bcc :++
: jmp :++
: lda tang
 sta ang+1
: lda #0
 sta ang
 jsr heading
 jsr baucam
 jsr winupd
 jsr showplot
 jsr dp_wait
 jsr render
 jsr sky
 jsr moons
 jsr mapdot
 inc fpsc
 lda #1
 sta dp_pend
 jmp bl
bx9: lda #0                  ; Abflug
 sta bend
 sta nearv
 sta vz
 sta mode
 lda #1
 sta vz+1
 lda #70
 sta spd
 lda hdb
 clc
 adc #40
 bcc :+
 lda #210
: sta pz+1
 inc stale
 jmp hudstat
curx: .byte 0
cury: .byte 0
tool: .byte 0
colr: .byte 0
held: .byte 0
used: .byte 0
dirty: .byte 0
tang: .byte 0
bend: .byte 0
rept: .byte 0
; waehrend des Bauens nur Ereignisse lesen
netmin: lda k_net
 cmp #2
 bne :+
 jmp netstep
: rts
; Kamera: 22 Zellen hinter der Mitte, 30 hoch
baucam: lda hdx
 ldx #px
 jsr gocen
 lda hdy
 ldx #py
 jsr gocen
 lda #22
 sta wt3
: jsr stepback
 dec wt3
 bne :-
 lda hdb
 clc
 adc #32
 sta pz+1
 lda #0
 sta pz
 sta hzb
 sta hzd
 sta hzd+1
 lda #6
 sta hzb+1
 rts
; Bedienung
bctrl: lda k_key
 cmp #' '|$80
 beq :+
 lda k_new
 and #32
 beq :++
: lda tang
 clc
 adc #$40
 sta tang
: lda hdo                    ; fremdes Grundstueck: nur gucken
 cmp #2
 bne :++
 lda k_new
 and #17
 beq :+
 inc bend
: rts
: lda k_joy
 and #16
 beq bc5
 lda held
 bne :+
 lda #1
 sta held
 lda #0
 sta used
: lda k_new                  ; Feuer + Richtung waehlt
 and #15
 beq bcr
 inc used
 pha
 lda #1
 jsr sfx
 pla
 lsr
 bcs bcu
 lsr
 bcs bcd
 lsr
 bcs bcl
 inc tool
 lda tool
 cmp #NTOOL
 bcc :+
 lda #0
 sta tool
: jmp bauhud
bcl: dec tool
 bpl :+
 lda #NTOOL-1
 sta tool
: jmp bauhud
bcu: inc colr
 bne :+
bcd: dec colr
: lda colr
 and #15
 sta colr
 jmp bauhud
bcr: rts
bc5: lda held
 beq bc6
 lda #0
 sta held
 lda used
 bne bc6
 jmp apply
bc6: lda k_joy               ; Zeiger bewegen, mit Wiederholung
 and #15
 beq bc9
 lda k_new
 and #15
 beq :+
 lda #0
 sta rept
 beq :++
: lda rept
 clc
 adc nf
 sta rept
 cmp #9
 bcc bcr
 lda #5
 sta rept
: lda ang+1                  ; Himmelsrichtung 0-3
 clc
 adc #$20
 rol
 rol
 rol
 and #3
 sta wt0
 lda k_joy
 ldx #3
: lsr
 bcs :+
 dex
 bpl :-
: lda bcdir,x                ; 3 hoch 2 runter 1 links 0 rechts -> Drehung
 clc
 adc wt0
 and #3
 tax
 lda curx
 clc
 adc bcdx,x
 and #15
 sta curx
 lda cury
 clc
 adc bcdy,x
 and #15
 sta cury
 rts
bc9: sta rept
 rts
bcdir: .byte 1,3,2,0         ; rechts links runter hoch -> 0 vor 1 rechts 2 zurueck 3 links
bcdx: .byte 0,1,0,255
bcdy: .byte 1,0,255,0
; Werkzeug anwenden
apply: lda cury
 asl
 asl
 asl
 asl
 ora curx
 sta wt0
 tay
 lda tool
 cmp #NTOOL-2
 jeq bsave
 cmp #NTOOL-1
 bne :+
 lda dirty
 beq ap9
 cmp #2
 beq ap9
 lda #2                      ; einmal warnen
 sta dirty
 lda #5
 jsr sfx
 LDW k_s,b_warn
 lda #10
 sta k_col
 jmp say
ap9: inc bend
 rts
: pha
 lda #1
 sta dirty
 lda #2
 jsr sfx
 pla
 bne :+
 lda plb16,y                 ; hoeher
 cmp #$f0
 bcs ap8
 adc #16
 and #$f0
 ora colr
 sta plb16,y
ap8: rts
: cmp #1
 bne :+
 lda plb16,y                 ; tiefer
 cmp #$10
 bcc ap8
 sbc #16
 sta plb16,y
 rts
: cmp #2
 bne :+
 lda plb16,y                 ; malen
 and #$f0
 ora colr
 sta plb16,y
 rts
: cmp #3
 bne stamp
 lda plb16,y                 ; 5x5 einebnen
 and #$f0
 ora colr
 sta bfl
 ldx #4
 .byte $2c
stamp: tax                   ; Bauwerk X-4 (4 = Fertigteil aus einem Wert)
 lda stlo-4,x
 sta ap3+1
 lda sthi-4,x
 sta ap3+2
 lda cury
 sec
 sbc #2
 sta wt1
 ldx #0
ap1: lda curx
 sec
 sbc #2
 sta wt2
ap3: lda $ffff,x
 beq ap4
 cmp #1                      ; 1 = Farbe/Hoehe des Einebnens
 bne :+
 lda bfl
: pha
 lda wt1
 cmp #16
 bcs ap5
 asl
 asl
 asl
 asl
 sta wt3
 lda wt2
 cmp #16
 bcs ap5
 ora wt3
 tay
 pla
 sta plb16,y
 .byte $24
ap5: pla
ap4: inc wt2
 inx
 txa
 ldy #5
: sec
 sbc #5
 bcs :-
 adc #5
 beq :+
 jmp ap3
: inc wt1
 cpx #25
 bne ap1
 rts
bfl: .byte 0
stlo: .byte <s_eben,<s_baum,<s_haus,<s_turm,<s_tempel,<s_kauz
sthi: .byte >s_eben,>s_baum,>s_haus,>s_turm,>s_tempel,>s_kauz
s_eben: .res 25,1
s_baum: .byte 0,0,$31,0,0, 0,$41,$51,$41,0, $31,$51,$61,$51,$31, 0,$41,$51,$41,0, 0,0,$31,0,0
s_haus: .byte $4d,$4d,$4d,$4d,$4d, $58,$58,$58,$58,$58, $68,$68,$68,$68,$68, $58,$58,$58,$58,$58, $4d,$4d,$4d,$4d,$4d
s_turm: .byte 0,0,0,0,0, 0,$ed,$ed,$ed,0, 0,$ed,$fe,$ed,0, 0,$ed,$ed,$ed,0, 0,0,0,0,0
s_tempel: .byte $33,$33,$33,$33,$33, $33,$63,$63,$63,$33, $33,$63,$9e,$63,$33, $33,$63,$63,$63,$33, $33,$33,$33,$33,$33
s_kauz: .byte 0,$a9,0,$a9,0, $84,$84,$84,$84,$84, $9e,$8f,$83,$8f,$9e, $84,$84,$84,$84,$84, 0,$74,$74,$74,0
; Speichern: REU, danach zum Server
bsave: lda #0
 sta dirty
 jsr plput
 lda #4
 jsr sfx
 lda #1
 sta own
 lda k_net
 cmp #2
 beq :+
 LDW k_s,b_lokal
 lda #13
 sta k_col
 jmp say
: ldx #0                     ; Teil 0/1: x,y,Teil,128 Zellen; Teil 2: Name
 stx wt3
bs1: lda hdx
 sta k_sbuf+2
 lda hdy
 sta k_sbuf+3
 lda wt3
 sta k_sbuf+4
 lsr
 ror
 tax                         ; 0 oder 128
 ldy #0
: lda plb16,x
 sta k_sbuf+5,y
 inx
 iny
 bpl :-
 lda wt3
 cmp #2
 bne :++
 ldx #11
: lda hdn,x
 sta k_sbuf+5,x
 dex
 bpl :-
: jsr bsend
 bcs bs9
 inc wt3
 lda wt3
 cmp #3
 bne bs1
 LDW k_s,b_send
 lda #15
 sta k_col
 jmp say
bs9: LDW k_s,a_fehl
 lda #10
 sta k_col
 jmp say
bsend: lda #200
 sta m0
bsd: lda #10
 ldx #255
 ldy #131
 jsr k_send
 bcc :+
 jsr k_frame
 dec m0
 bne bsd
 sec
: rts
; Name aus zwei Silben
mkname: lda plx
 eor ply
 and #7
 asl
 asl
 asl
 tax
 ldy #0
: lda mkn1,x
 beq :+
 sta hdn,y
 iny
 inx
 cpy #5
 bne :-
: lda plx
 clc
 adc ply
 lsr
 lsr
 and #7
 asl
 asl
 asl
 tax
: lda mkn2,x
 sta hdn,y
 iny
 inx
 cpy #12
 bne :-
 rts
mkn1: .byte "EULEN   KAUZ    NACHT   MOND    FEDER   MAUS    UHU     GOLD    "
mkn2: .byte "STEIN   HAUSEN  BURG    NEST    DORF    TAL     ECK     RUH     "
; Grundstueck samt Zeiger ins nahe Fenster schreiben
showplot: lda #0
 sta wt0
 lda hdx
 and #3
 asl
 asl
 asl
 asl
 sta ptr
 clc
 adc #64
 sta m0                      ; Farben
 lda hdy
 and #3
 asl
 asl
 asl
 asl
 ora #$80
 sta ptr+1
 sta m0+1
 ldx #0
sh1: ldy #0
 lda #0
 sta wt3
sh2: lda plb16,x
 lsr
 lsr
 lsr
 lsr
 sta wt2
 stx wt1
 tax
 lda cellh,x
 clc
 adc hdb
 bcc :+
 lda #255
: sta (ptr),y
 ldx wt1
 lda plb16,x
 and #15
 tax
 lda cellc,x
 cpx #13
 bcs sh3
 pha
 lda wt3
 cmp wt2
 pla
 bcs :+
 adc #2
 bne sh3
: beq sh3
 sbc #1
sh3: sta (m0),y
 lda wt2
 sta wt3
 ldx wt1
 inx
 iny
 cpy #16
 bne sh2
 inc ptr+1
 inc m0+1
 txa
 bne sh1
 lda hdo                     ; Zeiger blinkt
 cmp #2
 beq sh9
 lda k_frm
 and #16
 bne sh9
 lda hdy
 asl
 asl
 asl
 asl
 ora cury
 and #63
 ora #$80
 sta ptr+1
 lda hdx
 and #3
 asl
 asl
 asl
 asl
 ora curx
 tay
 lda #0
 sta ptr
 lda (ptr),y
 clc
 adc #4
 bcs :+
 sta (ptr),y
: tya
 ora #64
 tay
 lda #127
 sta (ptr),y
sh9: rts
; Anzeige
bauhud: HUD 2,1,0,t_l31
 ldx hdo
 lda ownc,x
 sta k_col
 LDW k_s,hdn
 lda #1
 ldy #19
 jsr hudn12
 lda hdo
 cmp #2
 bne :+
 HUD 2,1,12,b_gast
 HUD 4,1,11,b_gast2
 rts
: HUD 2,1,12,b_wz
 lda tool
 asl
 asl
 asl
 adc tool
 adc tool
 adc tool                    ; *11
 adc #<b_tools
 sta k_s
 lda #>b_tools
 adc #0
 sta k_s+1
 lda #7
 sta k_col
 lda #2
 ldy #11
 ldx #10
 jsr hudnx
 ldx colr
 lda b_fc,x
 sta k_col
 LDW k_s,b_far
 lda #2
 ldy #23
 jsr hud
 HUD 4,1,11,b_hilf
 rts
hudn12: ldx #12              ; X Zeichen ohne Endmarke
hudnx: pha
 stx wt1
 sty wt2
 ldy #0
: lda (k_s),y
 sta sbuf+9,y
 iny
 cpy wt1
 bne :-
 lda sbuf+9,y
 pha
 lda #$ff
 sta sbuf+9,y
 LDW k_s,sbuf+9
 pla
 sta wt3
 sty wt1
 pla
 ldy wt2
 jsr hud
 ldy wt1
 lda wt3
 sta sbuf+9,y
 rts
b_wz: .byte "WERKZEUG: ",$ff
b_far: .byte 79,79,79,79,79,79,$ff
b_fc: .byte 13,5,14,8,9,1,11,12,2,10,15,4,3,7,7,11
NTOOL=11
b_tools: .byte "H\HER      "
 .byte "TIEFER     "
 .byte "MALEN      "
 .byte "EINEBNEN   "
 .byte "BAUM       "
 .byte "HAUS       "
 .byte "TURM       "
 .byte "TEMPEL     "
 .byte "KAUZ       "
 .byte "SPEICHERN  "
 .byte "ABFLUG     "
b_hilf: .byte "FEUER BAUT, +RICHTUNG W[HLT  ",$ff
b_gast: .byte "SCH\N HIER. ABER NICHT DEINS.",$ff
b_gast2: .byte "FEUER ABFLUG  LEERTASTE DREHT",$ff
b_warn: .byte "NICHT GESPEICHERT! DOCH? FEUER",$ff
b_lokal: .byte "GESPEICHERT BIS ZUM AUSSCHALTEN",$ff
b_send: .byte "BRIEFTAUBE IST UNTERWEGS ...",$ff
.assert * <= $CFFF, error, "Bauen zu gross"
.reloc
ovl_end:
