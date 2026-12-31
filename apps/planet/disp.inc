; ============================================================ Spaltendarstellung: 160x160 Multicolor, doppelt gepuffert, Bank 1, 5 Textzeilen darunter
; Puffer 0: Bitmap $4000, Schirm $5C00; Puffer 1: Bitmap $6000, Schirm $7C00. Zeichensatz $5800 (nur 32-127 = Kernzeichen+32). Sprites $5A00.. siehe unten
; Eine Bildspalte = Farbcodes in col0..col3 (Zeile 0-159), blit4 setzt vier Spalten = 1 Byte um.
.segment "LOWBSS"
col0: .res 160
low0: .res 96
col1: .res 160
low1: .res 96
col2: .res 160
low2: .res 96
col3: .res 160
low3: .res 96
low4: .res 512
.assert col0=$0200, lderror, "col0"
.segment "ZEROPAGE"
dp_dst: .res 2
dp_scr: .res 2
dp_back: .res 1              ; Puffer, in den gezeichnet wird
dp_pend: .res 1              ; 1 = Wechsel im naechsten Bild
dp_show: .res 1
dp_r: .res 1
dp_a01: .res 1
dp_t: .res 6
dp_x: .res 1
dp_y: .res 1
.ifndef VT
VT=$3000                     ; residente Tabellen (Seite), beim Start aus dem Ladebereich hierher kopiert
.endif
DT0=VT
DT1=VT+$100
DT2=VT+$200
DT3=VT+$300
ATT=VT+$400
.segment "CODE"
; X = Byte-Spalte 0-39: col0-3 -> Bitmap und Attribute des hinteren Puffers
blit4: ldy dp_back           ; Attribut kommt bei Y = Zeile*8+4: Zeiger = Schirm+x-4+Zeile*32
 txa
 sec
 sbc #4
 sta dp_scr
 lda dp_so,y
 sbc #0
 sta dp_scr+1
 lda #0
 sta dp_dst+1
 txa
 asl
 asl
 rol dp_dst+1
 asl
 rol dp_dst+1
 sta dp_dst
 lda dp_dst+1
 ora dp_bo,y
 sta dp_dst+1
 lda #20
 sta dp_r
 ldy #0
bl1:
.repeat 4,i
 ldx col0,y
 lda DT0+(i&1)*128,x
 ldx col1,y
 ora DT1+(i&1)*128,x
 ldx col2,y
 ora DT2+(i&1)*128,x
 ldx col3,y
 ora DT3+(i&1)*128,x
 sta (dp_dst),y
 iny
.endrepeat
 ldx col1,y
 lda ATT,x
 sta (dp_scr),y
.repeat 4,i
 ldx col0,y
 lda DT0+(i&1)*128,x
 ldx col1,y
 ora DT1+(i&1)*128,x
 ldx col2,y
 ora DT2+(i&1)*128,x
 ldx col3,y
 ora DT3+(i&1)*128,x
 sta (dp_dst),y
 iny
.endrepeat
 dec dp_r
 beq bl9
 clc
 lda dp_dst
 adc #<312
 sta dp_dst
 lda dp_dst+1
 adc #>312
 sta dp_dst+1
 clc
 lda dp_scr
 adc #32
 sta dp_scr
 bcc :+
 inc dp_scr+1
: jmp bl1
bl9: rts
dp_so: .byte $5c,$7c
dp_bo: .byte $40,$60
; Unterbrechungen: Zeile 210 -> Textteil, Zeile 251 -> Bildteil, Pufferwechsel, Klang
dp_irqs: lda dp_ph
 bne dp_low
 inc dp_ph
 lda dp_show                 ; ---- Beginn des Textteils
 beq :+
 lda #$80
: ora #$76
 tax
: lda $d012
 cmp #210
 bcc :-
 ldy #2                      ; bis in den rechten Rand von Zeile 210 (48 us)
 lda #252
: sbc #1
 bne :-
 dey
 bne :-
 lda #$1b
 sta $d011
 stx $d018
 lda #$08
 sta $d016
 lda #251
 sta $d012
 jsr dp_split
 jmp k_irqx
dp_ph: .byte 1
dp_low: lda #0
 sta dp_ph
 lda dp_pend
 beq :+
 lda dp_back
 sta dp_show
 eor #1
 sta dp_back
 jsr dp_flip                 ; Anwendung: Sprites
 lda #0
 sta dp_pend
: lda dp_show
 beq :+
 lda #$88
: ora #$70
 sta $d018
 lda #$3b
 sta $d011
 lda #$18
 sta $d016
 lda #209
 sta $d012
 jsr dp_tick
 jmp k_irqdef
; eigener IRQ-Eingang: darf auch bei $01=$34 (RAM unter I/O) kommen
dp_irq: pha
 lda 1
 sta dp_a01
 lda #$35
 sta 1
 lda #>dp_ret
 pha
 lda #<dp_ret
 pha
 php
 jmp (dp_ovec)
dp_ret: lda dp_a01
 sta 1
 pla
 rti
dp_ovec: .res 2
; Anzeige starten: Bank 1, Farben, IRQ
dp_on: sei
 lda #$0b
 sta $d011
 ldx #0
 txa
: sta $5900,x
 sta $5a00,x
 sta $5b00,x
 inx
 bne :-
 ldx #0
: lda k_font,x
 sta $5900,x
 lda k_font+$100,x
 sta $5a00,x
 inx
 bne :-
 ldx #127                    ; HUD-Zeichen 64-79 = Balken (Kern 96-111), 80-95 wie im Kern
: lda k_font+$300,x
 sta $5b00,x
 lda k_font+$280,x
 sta $5b80,x
 dex
 bpl :-
 lda #$40                    ; Bitmaps und Schirme leeren
 sta dp_dst+1
 lda #0
 sta dp_dst
 tay
 ldx #$19
 jsr dp_clr
 lda #$60
 sta dp_dst+1
 ldx #$19
 jsr dp_clr
 lda #$5c
 sta dp_dst+1
 ldx #4
 jsr dp_clr
 lda #$7c
 sta dp_dst+1
 ldx #4
 jsr dp_clr
 ldx #0
: lda #7
 sta $d800,x
 sta $d900,x
 sta $da00,x
 inx
 bne :-
 ldx #31
: sta $db00,x
 dex
 bpl :-
 ldx #199
: lda #15
 sta $db20,x
 lda #32
 sta $5f20,x
 sta $7f20,x
 dex
 cpx #255
 bne :-
 lda #0
 sta dp_show
 sta dp_pend
 lda #1
 sta dp_back
 sta dp_ph
 lda #$c6                    ; Bank 1
 sta $dd00
 lda #0
 sta $d020
 sta $d021
 lda #<dp_irqs
 sta k_irqv
 lda #>dp_irqs
 sta k_irqv+1
 lda $fffe
 cmp #<dp_irq
 bne :+
 lda $ffff
 cmp #>dp_irq
 beq :++
: lda $fffe
 sta dp_ovec
 lda $ffff
 sta dp_ovec+1
 lda #<dp_irq
 sta $fffe
 lda #>dp_irq
 sta $ffff
: lda #251
 sta $d012
 cli
 rts
dp_clr: lda #0
: sta (dp_dst),y
 iny
 bne :-
 inc dp_dst+1
 dex
 bne :-
 rts
; auf den Pufferwechsel warten (Netz laeuft weiter)
dp_wait: lda dp_pend
 beq :+
 jsr k_pump
 jmp dp_wait
: rts
; Textteil: A Zeile 0-4, Y Spalte, k_s Text (Kernzeichen, Ende $ff), k_col Farbe; schreibt in beide Schirme. Ende: Y = Spalte dahinter
hud: tax
 lda hudl,x
 sta dp_t
 sta dp_t+2
 sta dp_t+4
 lda hudh,x
 sta dp_t+1
 eor #$20
 sta dp_t+3
 and #$03
 ora #$d8
 sta dp_t+5
 sty dp_y
 ldy #0
 sty dp_x
hud1: ldy dp_x
 lda (k_s),y
 bmi hud9
 inc dp_x
 clc
 adc #32
 ldy dp_y
 cpy #40
 bcs hud9
 sta (dp_t),y
 sta (dp_t+2),y
 lda k_col
 sta (dp_t+4),y
 inc dp_y
 bne hud1
hud9: ldy dp_y
 rts
hudl: .byte <$5f20,<$5f48,<$5f70,<$5f98,<$5fc0
hudh: .byte >$5f20,>$5f48,>$5f70,>$5f98,>$5fc0
.macro HUD row,col,colour,adr
 lda #colour
 sta k_col
 LDW k_s,adr
 lda #row
 ldy #col
 jsr hud
.endmacro
