; ============================================================ Rennen: bis zu acht Bahnen, halbe Groesse, einfarbige Grafik in der Farbe des Besitzers
.segment "DATA"
rn: .byte 0                   ; Teilnehmer
rst: .byte 0                  ; 0 Start 1 laeuft 2 Ergebnis
rct: .res 1
rcol: .res 8
rname: .res 64
rdl: .res 8
rdh: .res 8
rpl: .res 8                   ; Platz
rsl: .res 8                   ; Handy oder 255
rh8: .res 1                   ; Zeilen je Bahn
rlow: .res 1                  ; erste Zeile der Bahn
rheat: .res 1                 ; erstes Handy des naechsten Laufs
rtmp: .res 2
.segment "CODE"
; Name X-te Zeile auf rname
raceloop: lda #0
 sta rheat
ra0: jsr rsetup
 lda rn
 cmp #2
 bcs :+
 lda #0
 sta mode
 rts
: jsr race_in
ral: jsr k_frame
 lda k_frm
 sta fr0
 jsr flip
 jsr netin
 jsr rframe
 lda rst
 cmp #2
 bne ral2
 lda k_new
 ora k_pnew16
 and #16
 bne ra9
 dec rct
 bne ral2
ra9: lda rheat                ; noch ein Lauf?
 beq :+
 cmp #16
 bcc ra0
: lda #0
 sta mode
 rts
ral2: lda k_new               ; hoch: abbrechen
 and #1
 bne :+
 jmp ral
: lda #0
 sta mode
 rts
; Teilnehmer aufstellen: Handywesen, sonst Fossilien
rsetup: lda #0
 sta rn
 jsr evcancel
 jsr spcount
 ldx phsp+16                  ; Handywesen und eigenes: ab zweien laufen sie gegeneinander
 beq :+
 clc
 adc #1
: cmp #2
 bcc rs1
 jmp rphones
rs1: lda #0                   ; ---- Fossilien: Anfang, 1/8, 1/2, jetzt
 sta di
rs2: ldx di
 lda spgen
 sta t0
 lda spgen+1
 sta t1
 ldy rsh,x
 bmi rs3
 beq rs4
: lsr t1
 ror t0
 dey
 bne :-
 beq rs4
rs3: lda #0
 sta t0
 sta t1
rs4: lda t0
 sta rtmp
 lda t1
 sta rtmp+1
 lda spgen                    ; der letzte ist der lebende Meister
 ora spgen+1
 bne :+
 ldx di                       ; noch keine Generation: nur Zufall gegen Meister
 cpx #3
 beq rs5
 jsr k_rnd
 and #POPN-1
 jsr popp
 jmp rs6
: ldx di
 cpx #3
 bne :+
rs5: lda spbi
 jsr popp
 jmp rs6
: ldx rtmp
 ldy rtmp+1
 jsr fosget
 LDW gp,fbuf
 jmp rs7
rs6: lda kp
 sta gp
 lda kp+1
 sta gp+1
rs7: LDW bp,spbody
 jsr setup
 jsr findhead
 lda headm
 sta sab2
 lda rn
 jsr simnew
 lda rtmp
 ldx rtmp+1
 jsr k_dec
 lda rn                       ; Name "GEN 0012"
 asl
 asl
 asl
 tax
 ldy #0
: lda tgn,y
 sta rname,x
 inx
 iny
 cpy #4
 bne :-
 ldy #1
: lda k_num,y
 sta rname,x
 inx
 iny
 cpy #5
 bne :-
 ldx rn
 lda rcf,x
 sta rcol,x
 lda #255
 sta rsl,x
 inc rn
 inc di
 lda di
 cmp #4
 jne rs2
 rts
rsh: .byte 255,3,1,0
rcf: .byte 12,14,13,7
tgn: .byte "GEN "
; Handywesen ab rheat, hoechstens acht
rphones: jsr spsave
 lda cursp
 pha
rp1: ldx rheat
 cpx #17
 jcs rp8
 lda phsp,x                   ; Eintrag 16: das eigene Wesen laeuft mit
 jeq rp2
 lda rn
 cmp #8
 jcs rp9
 stx cursp
 jsr spload
 lda spini
 beq rp2
 lda spbi
 jsr popp
 lda kp
 sta gp
 lda kp+1
 sta gp+1
 LDW bp,spbody
 jsr setup
 jsr findhead
 lda headm
 sta sab2
 lda rn
 jsr simnew
 ldx rn
 lda rheat
 sta rsl,x
 cmp #16
 beq :+
 tay
 lda k_pcol,y
 jsr okcol
 ldx rn
 sta rcol,x
 lda rheat
 jsr pnamep                   ; -> pnb
 jmp :++
: lda #15
 sta rcol,x
 lda #255
 sta rsl,x
 jsr cname
: lda rn
 asl
 asl
 asl
 tax
 ldy #0
: lda pnb,y
 sta rname,x
 inx
 iny
 cpy #8
 bne :-
 inc rn
rp2: inc rheat
 jmp rp1
rp8: lda #16
 sta rheat
rp9: pla
 sta cursp
 jsr spload
 lda #0
 sta evs
 rts
cname: ldy #7
: lda tckz,y
 sta pnb,y
 dey
 bpl :-
 rts
tckz: .byte "C64     "
evcancel: lda #0              ; laufende Rechnung verwerfen
 sta evs
 rts
race_in: jsr gradoff
 jsr k_sidoff
 jsr sndinit
 lda #0
 sta shpri
 sta foson
 jsr sproff
 jsr clrall
 lda #8
 sta lim
 lda #$08
 sta mode16
 lda #3
 ldx rn
 cpx #5
 bcs :+
 lda #6
: sta rh8
 lda #0
 sta di
 LDW ip,$5c00
 LDW kp,$8000
 lda #$70
 ldx #1
 jsr ricol
ri1: ldx di
 lda rcol,x
 asl
 asl
 asl
 asl
 ldx rh8
 jsr ricol
 inc di
 lda di
 cmp rn
 bne ri1
ri2: lda di                   ; leere Bahnen darunter schwarz
 cmp #4
 bcs :+
 lda rh8
 cmp #6
 bne :+
 tax
 lda #0
 jsr ricol
 inc di
 bne ri2
: lda #0
 sta rst
 lda #100
 sta rct
 lda #0
 sta camt
 sta camt+12
 sta camf
 rts
ricol: sta t0                 ; X Zeilen mit Farbe A
: ldy #39
: lda t0
 sta (ip),y
 sta (kp),y
 dey
 bpl :-
 clc
 lda ip
 adc #40
 sta ip
 sta kp
 bcc :+
 inc ip+1
 inc kp+1
: dex
 bne :---
 rts
; ---- ein Bild
rframe: ldx buf
 bne :+
 CLRP $6000,32
 jmp :++
: CLRP $a000,32
: jsr sproff
 lda #0
 sta shmc
 sta t0
 sta t1
 ldx rn                       ; Kamera: der Fuehrende
 dex
: lda t0
 cmp rdl,x
 lda t1
 sbc rdh,x
 bcs :+
 lda rdl,x
 sta t0
 lda rdh,x
 sta t1
: dex
 bpl :--
 lda rst
 beq rf0
 lda t0                       ; weich nach
 sec
 sbc camt
 sta t0
 lda t1
 sbc camt+12
 sta t1
 bmi rf0
 ldx #3
: lsr t1
 ror t0
 dex
 bne :-
 clc
 lda t0
 adc camt
 sta camt
 lda t1
 adc camt+12
 sta camt+12
rf0: lda #1
 jsr pen
 lda #1
 sta pbone
 sta pmus
 ldx #0                       ; bis vier Bahnen in voller Groesse
 lda rn
 cmp #5
 bcc :+
 inx
: stx vsx
 stx vsy
 lda rbl,x
 sta blobr
 lda rtb,x
 sta tbone
 lda rtw,x
 sta tkw
 sec
 sbc #1
 sta tkm
 lda rts_,x
 sta tks
 LDW vox,200
 LDW vmin,8
 LDW vmax,316
 lda #0
 sta rlane
 lda #1
 sta rlow
rf1: jsr rlane1
 lda rlow
 clc
 adc rh8
 sta rlow
 inc rlane
 lda rlane
 cmp rn
 bne rf1
 lda rst
 bne :+
 dec rct                      ; Countdown
 beq rfgo
 lda rct
 lsr
 lsr
 lsr
 lsr
 lsr
 clc
 adc #'0'
 sta rcd
 BMP 0,14,rcdt
 lda rct
 and #31
 cmp #31
 bne rf9
 lda #24
 jmp blip
rf9: rts
rfgo: lda #1
 sta rst
 lda #72
 jmp blip
: cmp #2
 beq rf5
 BMP 0,1,trace
 ldx #0                       ; Uhr des Laufs aus Wesen 0
 lda sims+sfr-xl
 cmp #<STEPS
 lda sims+sfr-xl+1
 sbc #>STEPS
 bcc rf9
 jsr rank
 lda #2
 sta rst
 lda #250
 sta rct
 jsr rsend
 jmp fanf
rf5: LDW k_s,twin             ; Sieger
 ldx #0
 ldy #1
 jsr k_bmprint
 ldx #0
: lda rpl,x
 beq :+
 inx
 bne :-
: jsr rnptr
 LDW k_s,pnb
 ldx #0
 ldy #9
 jsr k_bmprint
 jmp fanf2
.segment "DATA"
rlane: .res 1
rbl: .byte 5,0
rtb: .byte 2,1
rtw: .byte 32,16
rts_: .byte 5,4
rcdt: .byte "ACHTUNG "
rcd: .byte "3",$ff
fanc: .byte 0
.segment "RODATA"
trace: .byte "RENNEN: ZEHN SEKUNDEN, WEITE Z[HLT",$ff
twin: .byte "SIEGER:",$ff
.segment "CODE"
rnptr: txa                    ; Name des Teilnehmers X -> pnb
 asl
 asl
 asl
 tay
 ldx #0
: lda rname,y
 sta pnb,x
 iny
 inx
 cpx #8
 bne :-
 rts
; ---- eine Bahn
rlane1: lda #1
 jsr pen
 lda rlow              ; Bodenlinie
 clc
 adc rh8
 asl
 asl
 asl
 sec
 sbc #2
 sta vgy
 sta ly0
 sta ly1
 inc ly0
 inc ly1
 lda #0
 sta lx0
 sta lx0+1
 LDW lx1,250
 jsr line
 LDW lx0,250
 LDW lx1,319
 lda vgy
 sta ly0
 sta ly1
 inc ly0
 inc ly1
 jsr line
 jsr ticks
 lda rlane
 jsr simload
 lda rst
 cmp #1
 bne :+
 jsr step
: jsr score
 ldx rlane
 lda t0
 sta rdl,x
 lda t1
 sta rdh,x
 lda camt
 clc
 adc #32
 sta cam
 lda camt+12
 adc #0
 sta cam+1
 lda sab2
 sta headm
 jsr creat
 ldx rlane                    ; Augen: Sprites, bei vielen Bahnen kleine
 lda vsx
 asl
 asl
 sta dxh
 jsr eyespr
 ldx rlane                    ; die letzten zwei Bahnen klingen
 inx
 cpx rn
 bne :+
 jsr gait1
 jmp :++
: inx
 cpx rn
 bne :+
 jsr gait2
: lda rlane
 jsr simsave
 ldx rlane                    ; Name und Weite links
 jsr rnptr
 LDW k_s,pnb
 ldx rlow
 ldy #0
 jsr k_bmprint
 ldx rlane
 lda rdl,x
 sta t0
 lda rdh,x
 sta t1
 jsr dist
 ldx rlow
 inx
 ldy #0
 jsr k_bmprint
 LDW k_s,tm
 ldx rlow
 inx
 ldy #5
 jsr k_bmprint
 lda rst
 cmp #2
 bne :+
 ldx rlane                    ; Platz
 lda rpl,x
 clc
 adc #'1'
 sta tpl+6
 cmp #'1'
 bne :++
 lda k_frm
 and #8
 beq :+
: rts
: LDW k_s,tpl
 ldx rlow
 ldy #32
 jmp k_bmprint
.segment "DATA"
tpl: .byte "PLATZ 1",$ff
.segment "CODE"
; Metermarken: alle 160 Punkte (10 M) ein hoher, alle 16 ein kurzer Strich
ticks: lda camt+12             ; camt in Bildpunkten der Bahn
 sta t1
 lda camt
 ldx vsx
 beq :+
 lsr t1
 ror
: sec                         ; links vom Bild: cam-200
 sbc #200
 sta t2
 lda t1
 sbc #0
 sta t1
 lda t2                       ; erster Strich: Rest bis zum naechsten Vielfachen
 eor #255
 clc
 adc #1
 and tkm
 sta tkx
 clc
 adc t2
 sta t2
 bcc :+
 inc t1
: ldx tks                     ; Nummer des Strichs mod 10 (>= -20)
: lda t1
 cmp #$80
 ror t1
 ror t2
 dex
 bne :-
 lda t2
 clc
 adc #20
: cmp #10
 bcc :+
 sbc #10
 bcs :-
: sta tkn
 lda #0
 sta tkx+1
tk1: lda tkx+1
 beq :+
 lda tkx
 cmp #60
 bcs tk9
: lda tkx
 sta lx0
 sta lx1
 lda tkx+1
 sta lx0+1
 sta lx1+1
 lda vgy
 clc
 adc #1
 sta ly1
 ldx tkn
 beq :+
 sec
 sbc #3
 jmp :++
: sec
 sbc #14
: sta ly0
 cpx #0
 beq :+
 lda vgy
 sta ly0
: jsr line
 inc tkn
 lda tkn
 cmp #10
 bcc :+
 lda #0
 sta tkn
: clc
 lda tkx
 adc tkw
 sta tkx
 bcc tk1
 inc tkx+1
 lda tkx+1
 cmp #2
 bcs :+
tk2: jmp tk1
: rts
tk9 = *-1
.segment "DATA"
tkn: .res 1
tkw: .res 1                   ; Strichabstand (1 M), Maske, Schiebezahl
tkm: .res 1
tks: .res 1
tkx: .res 2
.segment "CODE"
; ---- Rangliste
rank: ldx #0
rk1: stx di
 lda #0
 sta dth
 ldy #0
rk2: cpy di
 beq rk3
 lda rdl,x                    ; besser als X? (bei Gleichstand zaehlt die Bahn)
 cmp rdl,y
 lda rdh,x
 sbc rdh,y
 bcs rk3
 inc dth
 jmp rk4
rk3: cpy di
 bcs rk4
 lda rdl,x
 cmp rdl,y
 bne rk4
 lda rdh,x
 cmp rdh,y
 bne rk4
 inc dth
rk4: iny
 cpy rn
 bne rk2
 lda dth
 sta rpl,x
 inx
 cpx rn
 bne rk1
 rts
; ---- Toene
blip: tay                     ; Y Tonzahl
 sty $d401
 sty $d421
 lda #$09
 sta $d405
 sta $d425
 lda #$00
 sta $d406
 sta $d426
 lda #$10
 sta $d404
 sta $d424
 lda #$11
 sta $d404
 sta $d424
 rts
fanf: lda #0
 sta fanc
 rts
fanf2: lda fanc
 cmp #56
 bcs :+
 inc fanc
 and #7
 bne :+
 lda fanc
 lsr
 lsr
 lsr
 tax
 lda fant,x
 jmp blip
: rts
fant: .byte 17,22,26,34,26,34,45
