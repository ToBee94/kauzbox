; ============================================================ Grundstuecke im REU speichern, Daten vom Server einbauen
.segment "CODE"
.macro SETR3 p,v
 lda #<(v)
 sta p
 lda #>(v)
 sta p+1
 lda #^(v)
 sta p+2
.endmacro
hd: .res 32                  ; Kleinbild Hoehen, Farben
hdb: .res 1                  ; Grundhoehe
hdo: .res 1                  ; Besitz
hdn: .res 12                 ; Name
hdx: .res 1
hdy: .res 1
nslot: .word 0
; Grundhoehe des Grundstuecks hdx,hdy -> hdb
plbase: lda hdx
 jsr x4
 stx bx+1
 ora #2
 sta bx
 lda hdy
 jsr x4
 stx by+1
 ora #2
 sta by
 jsr rowadr
 lda #1
 jsr dmalen
 DMA hdb,wt3
 lda hdb
 cmp #43
 bcs :+
 lda #43
: cmp #150
 bcc :+
 lda #150
: sta hdb
 rts
; plb16 + hdx,hdy,hdo,hdn speichern
plput: ldx hdx
 lda hdy
 jsr plotix
 bne pp1
 inc nslot                   ; neuer Platz
 bne :+
 inc nslot+1
: MOV2 slot,nslot
 lda #$90                    ; Verzeichnis schreiben (Adresse wie eben in plotix)
 jsr plotio
pp1: jsr plbase
 lda hdb
 sta plb
 ldx #0                      ; Kleinbild: hoechste Zelle je 4x4
 stx wt0
pp2: ldy wt0
 lda ppst,y
 tay
 lda #0
 sta wt1
 ldx #16
pp3: lda plb16,y
 cmp wt1
 bcc :+
 sta wt1
: iny
 dex
 beq pp4
 txa
 and #3
 bne pp3
 tya
 clc
 adc #12
 tay
 bne pp3
pp4: ldx wt0
 lda wt1
 lsr
 lsr
 lsr
 lsr
 tay
 lda cellh,y
 clc
 adc plb
 sta hd,x
 lda wt1
 and #15
 tay
 lda cellc,y
 sta hd+16,x
 inc wt0
 cpx #15
 bne pp2
 jsr slotadr
 lda #0
 sta $df07
 sta $df02
 lda #1
 sta $df08
 lda #>plb16
 sta $df03
 lda #$90
 sta $df01
 lda #<hd
 sta $df02
 lda #>hd
 sta $df03
 lda #0
 sta $df04
 sta $df08
 lda ptr+1
 ora #1
 sta $df05
 lda wt3
 sta $df06
 lda #48
 sta $df07
 lda #$90
 sta $df01
 rts
ppst: .repeat 4,j
 .repeat 4,i
 .byte j*64+i*4
 .endrepeat
 .endrepeat
; REU-Adresse des Grundstuecks slot in die DMA-Register
slotadr: jsr platadr
 lda ptr
 sta $df04
 lda ptr+1
 sta $df05
 lda wt3
 sta $df06
 rts
; ---- Netz. Server -> C64: 20 es gibt Neues, 21 Ergebnis des Speicherns, 22 Handy hat gebaut (x,y,Name 12,Handy 8)
R_NEW=$700000                ; Paket: 3 Byte Stand, 2 Byte Anzahl, 3 leer, dann je 272: x,y,Besitz,0,Name 12,Zellen 256
nw_st: .byte 0               ; 0 ruhig 1 laedt 2 baut ein
nw_ask: .byte 1              ; Stand holen
nw_rev: .res 3,0
nw_n: .word 0
nw_p: .res 3,0
nw_h: .res 8
nw_h5: .byte 0
stale: .byte 0
wasnet: .byte 0
netstep: lda k_net
 cmp #2
 beq :+
 lda #1                      ; nach neuer Verbindung wieder nachfragen
 sta nw_ask
 lda #0
 sta nw_st
 rts
: jsr k_evget
 bcc ns1
 lda k_ev+1
 cmp #20
 bne :+
 inc nw_ask
 bne :-
: cmp #21
 bne :+
 ldx k_ev+3
 cpx #6
 bcs netstep
 lda ansl,x
 sta k_s
 lda ansh,x
 sta k_s+1
 lda ansc,x
 sta k_col
 jsr say
 jmp netstep
: cmp #22
 bne netstep
 lda k_ev+2
 cmp #22
 bne netstep
 ldx #0                      ; "ANNA: SCHLOSS   FEUER=HIN"
: lda k_ev+17,x
 sta sbuf,x
 inx
 cpx #8
 bne :-
 ldx #0
: lda k_ev+5,x
 sta sbuf+9,x
 inx
 cpx #12
 bne :-
 lda k_ev+3
 sta gox
 lda k_ev+4
 sta goy
 inc goon
 lda #4
 jsr sfx
 LDW k_s,sbuf
 lda #7
 sta k_col
 jsr say
 jmp netstep
ns1: ldx nw_st
 beq ns2
 dex
 jne ns5
 lda k_ast                   ; laedt
 cmp #2
 beq :+
 bcc ns9
 lda #0
 sta nw_st
 inc nw_ask
ns9: rts
: LDW k_c,nw_h
 REUA R_NEW
 LDW k_n,8
 jsr k_fetch
 MOV3 nw_rev,nw_h
 MOV2 nw_n,nw_h+3
 lda nw_h+5
 sta nw_h5
 SETR3 nw_p,R_NEW+8
 lda #2
 sta nw_st
 rts
ns2: lda nw_ask
 beq ns9
 ldx #0                      ; Name W + 6 Hexziffern des Standes
 ldy #2
: lda nw_rev,y
 lsr
 lsr
 lsr
 lsr
 jsr hexc
 lda nw_rev,y
 and #15
 jsr hexc
 dey
 bpl :-
 LDW k_s,nw_nm
 REUA R_NEW
 jsr k_asset
 jcs ns9
 lda #1
 sta nw_st
 lda #0
 sta nw_ask
 rts
hexc: cmp #10
 bcc :+
 adc #6
: adc #16
 sta nw_nm+1,x
 inx
 rts
nw_nm: .byte "W000000",$ff
ns5: lda nw_n                ; ein Grundstueck je Bild
 ora nw_n+1
 bne :+
 sta nw_st
 lda nw_h5                   ; noch mehr da?
 beq *+5
 inc nw_ask
 lda #1
 sta stale
 rts
: lda nw_n
 bne :+
 dec nw_n+1
: dec nw_n
 MOV3 k_r,nw_p
 LDW k_c,nw_h
 LDW k_n,4
 jsr k_fetch
 LDW k_c,hdn
 lda #12
 ldx #4
 jsr nsget
 lda #0
 sta k_n
 sta k_c
 lda #1
 sta k_n+1
 lda #>plb16
 sta k_c+1
 lda #12
 jsr nsadd
 jsr k_fetch
 lda nw_h
 sta hdx
 lda nw_h+1
 sta hdy
 lda nw_h+2
 sta hdo
 jsr plput
 clc
 lda nw_p
 adc #<272
 sta nw_p
 lda nw_p+1
 adc #>272
 sta nw_p+1
 bcc :+
 inc nw_p+2
: rts
nsget: sta k_n
 txa
 jsr nsadd
 jmp k_fetch
nsadd: clc
 adc k_r
 sta k_r
 bcc :+
 inc k_r+1
 bne :+
 inc k_r+2
: rts
sbuf: .res 8
 .byte 26
 .res 12
 .byte " FEUER=HIN",$ff
ansl: .byte <a_ok,<a_bes,<a_voll,<a_fehl,<a_welt,<a_schn
ansh: .byte >a_ok,>a_bes,>a_voll,>a_fehl,>a_welt,>a_schn
ansc: .byte 13,10,10,10,10,10
a_ok: .byte "DER GANZE PLANET SIEHT ES JETZT",$ff
a_bes: .byte "HIER WOHNT SCHON JEMAND",$ff
a_voll: .byte "MEHR GEH\RT EINEM KAUZ NICHT",$ff
a_fehl: .byte "DAS HAT DER SERVER VERSCHLUCKT",$ff
a_welt: .byte "DER PLANET IST VOLL",$ff
a_schn: .byte "LANGSAM, DER M\RTEL IST NASS",$ff
; zum angebotenen Grundstueck fliegen: 50 Zellen davor
goto: lda #0
 sta goon
 sta msgt
 lda gox
 ldx #px
 jsr gocen
 lda goy
 ldx #py
 jsr gocen
 ldx #50
: jsr stepback
 dex
 bne :-
 lda #110
 sta pz+1
 lda #40
 sta spd
 lda #0
 sta turn
 sta turn+1
 sta vz
 sta vz+1
 lda #3
 jsr sfx
 inc stale
 rts
gocen: sta 1,x               ; Mitte des Grundstuecks: *16+8
 lda #0
 sta 0,x
 sta 2,x
 ldy #4
: asl 1,x
 rol 2,x
 dey
 bne :-
 lda 1,x
 ora #8
 sta 1,x
 rts
stepback: sec
 lda px
 sbc fx+1
 sta px
 lda px+1
 sbc fx+2
 sta px+1
 lda px+2
 sbc #0
 bit fx+2
 bpl :+
 clc
 adc #1
: and #15
 sta px+2
 sec
 lda py
 sbc fy+1
 sta py
 lda py+1
 sbc fy+2
 sta py+1
 lda py+2
 sbc #0
 bit fy+2
 bpl :+
 clc
 adc #1
: and #15
 sta py+2
 rts
