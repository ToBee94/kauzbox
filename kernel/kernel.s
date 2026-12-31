; KAUZ-KERN: Bildtakt, Eingabe, REU, Text, Netz (Raum). Laeuft bei $E000-$FFFF, $01=$35.
.include "kauz.inc"
.segment "ZPK":zeropage
z0: .res 2          ; $02 Kern-Zeiger
z1: .res 2
z2: .res 2
.segment "KFONT"
k_font: .incbin "../gfx/font.bin"
.segment "KERN"
; ------------------------------------------------------------ Start des Kerns
.export k_init
k_init: lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #<nmi_
 sta $fffa
 lda #>nmi_
 sta $fffb
 lda #<irq_
 sta $fffe
 lda #>irq_
 sta $ffff
 lda #<k_irqdef
 sta k_irqv
 lda #>k_irqdef
 sta k_irqv+1
 lda #$fb
 sta $d012
 lda $d011
 and #$7f
 sta $d011
 lda #1
 sta $d01a
 asl $d019
 lda #0
 sta k_frm
 sta lastf
 sta k_joy
 sta k_new
 sta k_key
 sta k_keymode
 lda $dc04
 ora #1
 sta k_seed
 lda $dc05
 sta k_seed+1
 cli
 rts
k_irqv: .res 2
lastf: .res 1
nmi_: rti
irq_: pha
 txa
 pha
 tya
 pha
 asl $d019
 jmp (k_irqv)
k_irqdef: inc k_frm
k_irqx: pla
 tay
 pla
 tax
 pla
 rti
; ------------------------------------------------------------ Bildtakt
k_frame: jsr k_pump          ; einmal sicher, dann in der Wartezeit weiter
idle: lda k_frm
 cmp lastf
 bne kf1
 lda nempty
 bne idle
 jsr np_tick
 jmp idle
kf1: sta lastf
 lda #0
 sta nempty
 jmp input
k_wait: lda k_frm            ; nur warten, kein Netz
idle2: cmp k_frm
 beq idle2
 lda k_frm
 sta lastf
 jmp input
k_hz: .byte 48               ; gemessene MHz-Stufe: 1 (kein Turbo) oder 48
; ------------------------------------------------------------ Eingabe
k_keymode: .byte 0           ; 0 = WASD/J/Leertaste wirken als Joystick, 1 = nur Zeichen
lastk: .byte 0
stopc: .byte 0               ; Bild, in dem RUN/STOP gedrueckt wurde
stopd: .byte 0
input: lda k_joy
 sta z0
 lda #0
 sta $dc02
 sta $dc03
 lda $dc00
 eor #$ff
 and #31
 sta k_joy
 lda #0
 sta k_key
 lda #$ff
 sta $dc02
 lda k_joy
 beq :+
 lda #0
 sta stopd
 jmp in8                     ; Joystick stoert die Tastatur: dann nicht lesen
: ldx #7
in1: lda colm,x
 sta $dc00
 ldy #10                     ; echte Tastaturleitungen brauchen ein paar us, sonst wirkt D auch als A
: lda $dc01                  ; (jeder Zugriff dauert auch bei 48 MHz mindestens 1 us)
 dey
 bne :-
 eor #$ff
 sta km,x
 dex
 bpl in1
 lda #$ff
 sta $dc00
 lda km+7                    ; RUN/STOP halten = zurueck in den Vorraum
 bpl in2
 lda stopd                   ; halbe Sekunde, auch wenn das Programm selten k_frame ruft
 bne :+
 inc stopd
 lda k_frm
 sta stopc
: lda k_frm
 sec
 sbc stopc
 cmp #25
 bcc in3
 lda #0
 sta stopd
 jmp k_exit
in2: lda #0
 sta stopd
in3: lda k_keymode
 bne in4
 ldx #7                      ; Tasten als Joystick
in5: ldy jkc,x
 lda km,y
 and jkb,x
 beq :+
 lda k_joy
 ora jkv,x
 sta k_joy
: dex
 bpl in5
in4: lda km+1                ; Umschalttasten
 and #$80
 sta shf
 lda km+6
 and #$10
 ora shf
 sta shf
 lda km+1
 and #$7f
 sta km+1
 lda km+6
 and #$ef
 sta km+6
 lda km+7
 and #$5b                    ; ohne STOP, CTRL, C=
 sta km+7
 ldx #7
in6: lda km,x
 bne in7
 dex
 bpl in6
 lda #0
 sta lastk
 beq in8
in7: ldy #7
: asl
 bcs :+
 dey
 bpl :-
: sty z0+1
 txa
 asl
 asl
 asl
 ora z0+1
 tay
 lda keyt,y
 ldx shf
 beq in9
 cmp #2                      ; Cursor mit Umschalt
 bne :+
 lda #1
 bne in9
: cmp #4
 bne :+
 lda #3
 bne in9
: cmp #'/'|$80
 bne :+
 lda #'?'|$80
 bne in9
: cmp #'1'|$80
 bne in9
 lda #'!'|$80
in9: cmp lastk
 beq in8
 sta lastk
 sta k_key
in8: lda z0
 eor #$ff
 and k_joy
 sta k_new
 rts
km: .res 8
shf: .res 1
colm: .byte $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
;            W    S    A    D    J   SPACE CrsD CrsR
jkc: .byte   1,   1,   1,   2,   4,   7,   0,   0
jkb: .byte $02, $20, $04, $04, $04, $10, $00, $00
jkv: .byte   1,   2,   4,   8,  16,  32,   0,   0
; 1 hoch 2 runter 3 links 4 rechts 5 RETURN 6 DEL 7 F1 8 F3 9 F5 10 F7, sonst Zeichen|$80
keyt: .byte 6,5,4,10,7,8,9,2
 .byte '3'|$80,'W'|$80,'A'|$80,'4'|$80,'Z'|$80,'S'|$80,'E'|$80,0
 .byte '5'|$80,'R'|$80,'D'|$80,'6'|$80,'C'|$80,'F'|$80,'T'|$80,'X'|$80
 .byte '7'|$80,'Y'|$80,'G'|$80,'8'|$80,'B'|$80,'H'|$80,'U'|$80,'V'|$80
 .byte '9'|$80,'I'|$80,'J'|$80,'0'|$80,'M'|$80,'K'|$80,'O'|$80,'N'|$80
 .byte '+'|$80,'P'|$80,'L'|$80,'-'|$80,'.'|$80,':'|$80,'@'|$80,','|$80
 .byte 0,'*'|$80,';'|$80,0,0,'='|$80,0,'/'|$80
 .byte '1'|$80,0,0,'2'|$80,' '|$80,0,'Q'|$80,0
; ------------------------------------------------------------ REU
k_fetch: lda #$91
 .byte $2c
k_stash: lda #$90
 .byte $2c
k_swap: lda #$92
 pha
 lda k_c
 sta $df02
 lda k_c+1
 sta $df03
 lda k_r
 sta $df04
 lda k_r+1
 sta $df05
 lda k_r+2
 sta $df06
 lda k_n
 sta $df07
 lda k_n+1
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 pla
 sta $df01
 rts
; ------------------------------------------------------------ Zurueck in den Vorraum: Programm frisch aus dem REU
k_exit: sei
 ldx #$ff
 txs
 lda #0
 sta $d015
 sta $d011
 jsr k_sidoff
 lda #<k_irqdef
 sta k_irqv
 lda #>k_irqdef
 sta k_irqv+1
 LDW k_c,$0801
 REUA $FF0801
 LDW k_n,$D000-$0801
 jsr k_fetch
 .import lobby
 jmp lobby
; ------------------------------------------------------------ Klang aus
k_sidoff: ldx #$18
 lda #0
: sta $d400,x
 sta $d420,x
 dex
 bpl :-
 rts
; ------------------------------------------------------------ Zufall (16-Bit-Xorshift) -> A
k_seed: .word 1
k_rnd: lda k_seed+1
 lsr
 lda k_seed
 ror
 eor k_seed+1
 sta k_seed+1
 ror
 eor k_seed
 sta k_seed
 eor k_seed+1
 sta k_seed+1
 rts
; ------------------------------------------------------------ Text auf dem Zeichenbildschirm (Seite k_scrp)
.global k_scrp,k_bmp,k_num,k_dec,k_putc
k_scrp: .byte $cc
k_bmp: .byte $60
; X Zeile, Y Spalte -> k_d
k_at: lda rowl,x
 sty z0
 clc
 adc z0
 sta k_d
 lda rowh,x
 adc k_scrp
 sta k_d+1
 rts
rowl: .repeat 25,i
 .byte <(i*40)
 .endrepeat
rowh: .repeat 25,i
 .byte >(i*40)
 .endrepeat
k_print: jsr k_at
 lda k_d
 sta z1
 lda k_d+1
 sec
 sbc k_scrp
 clc
 adc #$d8
 sta z1+1
 ldy #0
kp1: lda (k_s),y
 bmi kp2
 sta (k_d),y
 lda k_col
 sta (z1),y
 iny
 bne kp1
kp2: rts
k_putc: pha                  ; A Zeichen, X Zeile, Y Spalte, Farbe k_col
 jsr k_at
 lda k_d+1
 sec
 sbc k_scrp
 clc
 adc #$d8
 sta z1+1
 lda k_d
 sta z1
 ldy #0
 pla
 sta (k_d),y
 lda k_col
 sta (z1),y
 rts
k_cls: lda k_scrp            ; Bildschirm leer, Farbe = k_col
 sta z0+1
 lda #0
 sta z0
 tay
 ldx #4
: sta (z0),y
 iny
 bne :-
 inc z0+1
 dex
 bne :-
 lda k_col
: sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 inx
 bne :-
 rts
; Text ins Hires-Bitmap (Seite k_bmp): X Zeile, Y Spalte, k_s Text bis $ff
k_bmprint: jsr bmat
 ldy #0
kb1: sty z2
 lda (k_s),y
 bmi kb9
 jsr bmch
 lda k_d
 clc
 adc #8
 sta k_d
 bcc :+
 inc k_d+1
: ldy z2
 iny
 bne kb1
kb9: rts
bmat: lda #0
 sta k_d+1
 tya
 asl
 asl
 rol k_d+1
 asl
 rol k_d+1
 clc
 adc bml,x
 sta k_d
 lda k_d+1
 adc bmh,x
 clc
 adc k_bmp
 sta k_d+1
 rts
bml: .repeat 25,i
 .byte <(i*320)
 .endrepeat
bmh: .repeat 25,i
 .byte >(i*320)
 .endrepeat
bmch: sta z1
 lda #0
 asl z1
 rol
 asl z1
 rol
 asl z1
 rol
 adc #>k_font
 sta z1+1
 ldy #7
: lda (z1),y
 sta (k_d),y
 dey
 bpl :-
 rts
; Zahl A (low) X (high) -> k_num: 5 Zeichen rechtsbuendig, $ff; k_s zeigt darauf
k_num: .res 5
 .byte $ff
k_dec: sta z0
 stx z0+1
 ldx #4
kd1: ldy #16
 lda #0
: asl z0
 rol z0+1
 rol
 cmp #10
 bcc :+
 sbc #10
 inc z0
: dey
 bne :--
 clc
 adc #'0'
 sta k_num,x
 dex
 bpl kd1
 inx
: lda k_num,x
 cmp #'0'
 bne :+
 lda #0
 sta k_num,x
 inx
 cpx #4
 bne :-
: LDW k_s,k_num
 rts
; ============================================================ NETZ: Raum auf dem Server, siehe docs/PROTOKOLL.md
U_CTL=$df1c
U_CMD=$df1d
U_RSP=$df1e
U_STA=$df1f
k_net: .byte 0               ; 0 aus, 1 verbindet, 2 im Raum
.assert * < $f000, error
netid: .byte "KAUZHOST:"     ; der Server traegt hier beim Herunterladen seine Adresse ein (als ASCII)
k_host: .res 48,0
k_port: .word 6464
k_token: .res 8,0
k_room: .res 4,0             ; Raumcode als Zeichen, 0 = noch keiner
k_qrs: .byte 0               ; QR-Kantenlaenge
k_qr: .res 5*33,0            ; Zeilen zu 5 Byte, hoechstes Bit links
.global k_qr,k_qrs,k_token
k_np: .res 16,0              ; Spieler da?
k_pj: .res 16,0              ; Joystick je Spieler
k_pnew: .res 16,0
k_pcol: .res 16,0
k_pname: .res 16*8,0         ; 8 Zeichen je Name
pjo: .res 16,0
k_ast: .byte 0               ; Datei vom Server: 0 nichts, 1 laeuft, 2 fertig, $80 Fehler
k_atag: .byte 0
k_alen: .res 3,0             ; Laenge am Ende
k_apos: .res 3,0             ; schon empfangen
nst: .byte 0                 ; 0 aus 1 verbinden 2 wartet auf OPEN 3 frei 4 wartet auf WRITE 5 wartet auf READ 6 Pause
nhnd: .byte 0
nempty: .byte 0
nretry: .byte 0
npt: .byte 0
RXN=700
rxn: .word 0
hc: .byte 0
hdr: .res 3
rem: .word 0
mp: .byte 0
bhc: .byte 0
bh: .res 4
outn: .byte 0
evr: .byte 0
evw: .byte 0
.segment "KBSS"
rxb: .res RXN
msg: .res 256
outb: .res 256
evq: .res 256
k_sbuf: .res 208
k_ev: .res 68                ; Slot, Art, Laenge, Daten
k_netid: .res 1
k_nerr: .res 32               ; letzter Statustext der Firmware, Ende $ff
k_nwhy: .res 1               ; warum kein Netz: 1 Command Interface aus, 2 keine Adresse, 3 Verbindung klappt nicht (Bit 7 wechselt je Versuch)

.segment "KERN"
; Netz starten. k_host leer -> C=1
k_netstart: ldx #1
 lda U_CMD
 and #$7f                   ; $C9, bei anliegendem IRQ $49
 cmp #$49
 bne ns9
 inx
 lda k_host
 beq ns9
 lda #$0c                    ; Abbruch und Fehler loeschen
 sta U_CTL
 lda #1
 sta k_net
 sta nst
 lda #0
 sta outn
 sta evr
 sta evw
 sta hc
 sta nretry
 clc
 rts
; Verbindungsversuche anhalten, laufenden Befehl abbrechen
k_netstop: lda #$0c
 sta U_CTL
 lda #0
 sta k_net
 sta nst
 rts
ns9: stx k_nwhy
 lda #0
 sta k_net
 sta nst
 sec
 rts
k_pump: ldx #3
: txa
 pha
 jsr np_tick
 pla
 tax
 dex
 bne :-
 rts
ustate: lda U_CTL            ; Z=1: fertig/bereit; C=1 Daten liegen bereit
 and #$31
 cmp #$20
 rts
np_tick: ldx nst
 beq npr
 cpx #6
 beq np6
 cpx #1
 beq np1
 cpx #3
 bne :+
 jmp np3
: lda U_CTL                  ; auf Antwort warten
 and #$30
 cmp #$20
 bcc npr
 cpx #2
 beq np2
 cpx #4
 jeq np4
 jmp np5
np6: lda k_frm                ; Pause vor neuem Versuch: 4 x 64 Bilder
 and #$40
 cmp npt
 beq npr
 sta npt
 dec nretry
 bne npr
 lda #1
 sta nst
npr: rts
uidle: lda U_CTL             ; Z=1: Schnittstelle frei
 and #$31
 rts
np1: jsr uidle                ; OPEN TCP
 bne npr
 ldx #0
 lda #3
 sta U_CMD
 lda #7
 sta U_CMD
 lda k_port
 sta U_CMD
 lda k_port+1
 sta U_CMD
: lda k_host,x
 sta U_CMD
 beq :+
 inx
 cpx #48
 bne :-
: lda #1
 sta U_CTL
 lda #2
 sta nst
 rts
np2: lda U_RSP
 sta nhnd
 jsr ustat
 cmp #'0'
 bne nfail
 lda nhnd
 beq nfail
 lda #0
 sta hc
 sta outn
 lda #3
 sta nst
 lda k_ast                   ; laufende Datei ist verloren
 cmp #1
 bne :+
 lda #$80
 sta k_ast
: ldx #0                       ; HELLO: Version, Programm, Token
: lda k_token,x
 sta k_sbuf+2,x
 inx
 cpx #8
 bne :-
 lda #2
 sta k_sbuf
 lda app_id
 sta k_sbuf+1
 lda #1
 ldy #10
 jmp osend
nfail: lda k_nwhy
 and #$80
 eor #$83
 sta k_nwhy
 lda #0
 sta k_net
 ldx #15
: sta k_np,x
 sta k_pj,x
 dex
 bpl :-
 lda #4
 sta nretry
 lda #6
 sta nst
 rts
ustat: ldx #0                 ; Statustext nach k_nerr, bestaetigen, erstes Zeichen -> A
: bit U_CTL
 bvc :+
 lda U_STA
 cpx #31
 bcs :-
 sbc #31                     ; C=0: ASCII-32
 sta k_nerr,x
 inx
 bne :-                      ; immer
: lda #$ff
 sta k_nerr,x
 ldx #2
 stx U_CTL
 lda k_nerr
 rts
np4: jsr ustat
 lda #3
 sta nst
npr2: rts
np3: jsr uidle
 bne npr2
 lda outn
 beq np3r
 ldx #0                      ; WRITE
 lda #3
 sta U_CMD
 lda #$11
 sta U_CMD
 lda nhnd
 sta U_CMD
: lda outb,x
 sta U_CMD
 inx
 cpx outn
 bne :-
 lda #0
 sta outn
 lda #1
 sta U_CTL
 lda #4
 sta nst
 rts
np3r: lda nempty
 bne npr2
 lda #3                      ; READ
 sta U_CMD
 lda #$10
 sta U_CMD
 lda nhnd
 sta U_CMD
 lda #<RXN
 sta U_CMD
 lda #>RXN
 sta U_CMD
 lda #1
 sta U_CTL
 lda #5
 sta nst
 rts
np5: lda U_RSP
 sta rxn
 lda U_RSP
 sta rxn+1
 cmp #$ff
 bne :+
 jsr ustat                   ; nichts da: bis zum naechsten Bild warten
 inc nempty
 lda #3
 sta nst
 rts
: ora rxn
 bne :+
 jsr ustat
 jmp nfail
: lda #<rxb
 sta z1
 lda #>rxb
 sta z1+1
 ldy #0
 ldx rxn+1
 beq nr2
nr1: lda U_RSP
 sta (z1),y
 iny
 bne nr1
 inc z1+1
 dex
 bne nr1
nr2: cpy rxn
 beq nr3
 lda U_RSP
 sta (z1),y
 iny
 bne nr2
nr3: jsr ustat
 lda #3
 sta nst
; ---- Bytestrom zerlegen. z1 = Lesezeiger, rxn = Rest
 lda #<rxb
 sta z1
 lda #>rxb
 sta z1+1
pa0: lda rxn
 ora rxn+1
 bne :+
 rts
: ldx hc
 cpx #3
 beq pa2
 jsr getb                    ; Kopf: Laenge (2), Art
 sta hdr,x
 inc hc
 lda hc
 cmp #3
 bne pa0
 lda hdr
 sta rem
 lda hdr+1
 sta rem+1
 lda #0
 sta mp
 sta bhc
 lda rem
 ora rem+1
 bne pa0
 jmp pdone
pa2: lda hdr+2
 cmp #6
 beq pblob
 jsr getb
 ldx mp
 sta msg,x
 inc mp
 bne :+
 dec mp
: jsr decrem
 bne pa0
 jmp pdone
pblob: ldx bhc
 cpx #4
 beq pb1
 jsr getb
 sta bh,x
 inc bhc
 jsr decrem
 bne pa0
 jmp pdone
pb1: lda rxn                 ; Stueck = min(Rest im Puffer, Rest der Nachricht)
 ldx rxn+1
 cpx rem+1
 bcc pb2
 bne pb3
 cmp rem
 bcc pb2
pb3: lda rem
 ldx rem+1
pb2: sta z2
 stx z2+1
 lda z1
 sta $df02
 lda z1+1
 sta $df03
 lda bh+1
 sta $df04
 lda bh+2
 sta $df05
 lda bh+3
 sta $df06
 lda z2
 sta $df07
 lda z2+1
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 lda #$90
 sta $df01
 clc
 lda z1
 adc z2
 sta z1
 lda z1+1
 adc z2+1
 sta z1+1
 clc
 lda bh+1
 adc z2
 sta bh+1
 lda bh+2
 adc z2+1
 sta bh+2
 bcc :+
 inc bh+3
: clc
 lda k_apos
 adc z2
 sta k_apos
 lda k_apos+1
 adc z2+1
 sta k_apos+1
 bcc :+
 inc k_apos+2
: sec
 lda rxn
 sbc z2
 sta rxn
 lda rxn+1
 sbc z2+1
 sta rxn+1
 sec
 lda rem
 sbc z2
 sta rem
 lda rem+1
 sbc z2+1
 sta rem+1
 ora rem
 beq :+
 jmp pa0
: lda #4                     ; Bestaetigung
 ldy #0
 jsr osend
 lda #0
 sta hc
 jmp pa0
getb: ldy #0
 lda (z1),y
 inc z1
 bne :+
 inc z1+1
: pha
 lda rxn
 bne :+
 dec rxn+1
: dec rxn
 pla
 rts
decrem: lda rem
 bne :+
 dec rem+1
: dec rem
 lda rem
 ora rem+1
 rts
; ---- fertige Nachricht
pdone: lda z1
 pha
 lda z1+1
 pha
 jsr pmsg
 pla
 sta z1+1
 pla
 sta z1
 lda #0
 sta hc
 jmp pa0
pmsg: lda hdr+2
 cmp #1
 beq m_room
 cmp #2
 beq m_join
 cmp #3
 beq m_leave
 cmp #4
 jeq m_inp
 cmp #5
 jeq m_ev
 cmp #7
 beq m_dn
 cmp #8
 bne :+
 lda #$80
 sta k_ast
: rts
m_dn: ldx #2
: lda msg+1,x
 sta k_alen,x
 dex
 bpl :-
 lda msg
 sta k_atag
 lda #2
 sta k_ast
 rts
m_room: ldx #3
: lda msg,x
 sta k_room,x
 dex
 bpl :-
 ldx #7
: lda msg+4,x
 sta k_token,x
 dex
 bpl :-
 lda msg+12
 sta k_qrs
 ldx #0
: lda msg+13,x
 sta k_qr,x
 inx
 cpx #5*33
 bne :-
 lda #2
 sta k_net
 jmp k_keep
m_leave: ldx msg
 cpx #16
 bcs :+
 lda #0
 sta k_np,x
 sta k_pj,x
 sta pjo,x
: rts
m_join: lda msg
 cmp #16
 bcs :-
 tax
 lda #1
 sta k_np,x
 lda msg+1
 sta k_pcol,x
 txa
 asl
 asl
 asl
 tay
 ldx #0
: lda msg+2,x
 sta k_pname,y
 iny
 inx
 cpx #8
 bne :-
 rts
m_inp: ldx #15
: lda msg,x
 sta k_pj,x
 dex
 bpl :-
 rts
m_ev: ldy evw                ; Slot, Art, Laenge, Daten in den Ring; voll = verwerfen
 lda evr
 clc
 sbc evw                     ; frei-1
 cmp mp
 bcc :+
 beq :+
 lda msg
 sta evq,y
 iny
 lda msg+1
 sta evq,y
 iny
 lda mp
 sec
 sbc #2
 sta evq,y
 iny
 ldx #2
mv1: cpx mp
 beq mv2
 lda msg,x
 sta evq,y
 iny
 inx
 bne mv1
mv2: sty evw
: rts
; Ereignis holen: C=1 -> k_ev = Slot, Art, Laenge, Daten
k_evget: ldy evr
 cpy evw
 beq eg9
 ldx #0
: lda evq,y
 sta k_ev,x
 iny
 inx
 cpx #3
 bne :-
eg1: lda k_ev+2
 clc
 adc #3
 sta z0
eg2: cpx z0
 bcs eg3
 lda evq,y
 cpx #68
 bcs :+
 sta k_ev,x
: iny
 inx
 bne eg2
eg3: sty evr
 sec
 rts
eg9: clc
 rts
; Nachricht an Handys: A = Art, X = Slot (255 alle), Y = Laenge (<=200), Daten in k_sbuf+2. C=1: kein Platz oder kein Raum
k_send: sta k_sbuf+1
 stx k_sbuf
 lda k_net
 cmp #2
 bne os9
 iny
 iny
 lda #2
; A = Art, Y = Laenge ab k_sbuf
osend: sta z0
 sty z0+1
 tya
 clc
 adc #3
 bcs os9
 adc outn
 bcs os9
 ldx outn
 tya
 sta outb,x
 inx
 lda #0
 sta outb,x
 inx
 lda z0
 sta outb,x
 inx
 ldy #0
: cpy z0+1
 beq :+
 lda k_sbuf,y
 sta outb,x
 inx
 iny
 bne :-
: stx outn
 clc
 rts
os9: sec
 rts
; Datei anfordern: k_r = Ziel im REU, k_s = Name (Zeichen, Ende $ff). Fortschritt k_ast/k_apos/k_alen. C=1: kein Raum
k_asset: lda k_net
 cmp #2
 bne os9
 lda k_ast
 cmp #1
 beq os9
 inc k_atag
 lda k_atag
 sta k_sbuf
 ldx #2
: lda k_r,x
 sta k_sbuf+1,x
 lda #0
 sta k_apos,x
 sta k_alen,x
 dex
 bpl :-
 ldy #0
: lda (k_s),y
 bmi :+
 clc
 adc #32
 sta k_sbuf+4,y
 iny
 cpy #200
 bne :-
: tya
 clc
 adc #4
 tay
 lda #3
 jsr osend
 bcs :+
 lda #1
 sta k_ast
 clc
: rts
; Raum-Merkzettel im REU ($FEFF00): bleibt fuer das naechste Programm
.global k_keep,k_recall
KEEPN=48+2+8
k_keep: ldx #KEEPN-1
: lda k_host,x
 sta msg+4,x
 dex
 bpl :-
 ldx #3
: lda magic,x
 sta msg,x
 dex
 bpl :-
 lda #$90
keepd: pha
 lda #<msg
 sta $df02
 lda #>msg
 sta $df03
 lda #$00
 sta $df04
 lda #$ff
 sta $df05
 lda #$fe
 sta $df06
 lda #KEEPN+4
 sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 pla
 sta $df01
 rts
k_recall: lda #$91
 jsr keepd
 ldx #3
: lda msg,x
 cmp magic,x
 bne kr9
 dex
 bpl :-
 lda k_host                  ; eigene Adresse im Programm geht vor, das Token gilt trotzdem
 bne kr2
 ldx #49
: lda msg+4,x
 sta k_host,x
 dex
 bpl :-
kr2: ldx #7
: lda msg+4+50,x
 sta k_token,x
 dex
 bpl :-
kr9: rts
magic: .byte $4b,$5a,$01,$a7
; neue Tastendruecke der Handys: von der Anwendung einmal je Bild aufrufen
.global k_players
k_players: ldx #15
: lda pjo,x
 eor #$ff
 and k_pj,x
 sta k_pnew,x
 lda k_pj,x
 sta pjo,x
 dex
 bpl :-
 rts
