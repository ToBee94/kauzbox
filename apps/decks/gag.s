; Gag: eine Hand greift in den Jingle. Waehrend der Phasen 0-2 wird jedes Bild der SID-Register mitgeschrieben (REU $000000),
; in Phase 3 liest der Kauz sie vor- und rueckwaerts wieder ab; seine Augen drehen sich dabei wie Platten.
.global au_sfx,au_init
geye: .incbin "augen.bin"
app_gag: lda gadr+1           ; Adresse der Registerkopie steht im Code von au_init
 bne :+
 lda au_init+7
 sta gadr
 lda au_init+8
 sta gadr+1
: lda ig_phase
 cmp #3
 beq gscr
 lda gpos+1                   ; mitschreiben, hoechstens 1023 Bilder
 cmp #4
 bcs :+
 jsr gaddr
 jsr k_stash
 inc gpos
 bne :+
 inc gpos+1
: clc
 rts
gaddr: lda gadr
 sta k_c
 lda gadr+1
 sta k_c+1
 lda gpos+1                   ; * 64
 sta k_r+1
 lda gpos
 lsr k_r+1
 ror
 ror k_r
 lsr k_r+1
 ror
 ror k_r
 ldx k_r+1
 sta k_r+1
 stx k_r+2
 lda k_r
 and #$c0
 sta k_r
 LDW k_n,50
 rts
gscr: lda ig_t
 cmp #2
 bcs gs1
 ldx #0
: lda geye,x
 sta $c100,x
 lda geye+$100,x
 sta $c200,x
 inx
 bne :-
 stx gseg
 stx gcnt
 stx gfrc
 lda gpos                     ; ab hier zurueck
 sta gend
 lda gpos+1
 sta gend+1
 clc
 rts
gs1: lda gcnt                 ; naechster Griff
 bne :+
 ldx gseg
 lda gtab,x
 jeq gdone
 sta gcnt
 lda gtab+1,x
 sta gvel
 inc gseg
 inc gseg
 lda #9
 ldx #128
 bit gvel
 bpl :+
 jsr au_sfx
: dec gcnt
 lda gadr                     ; Tonmaschine anhalten, sie gibt nur noch die Register aus
 sta ggo+1
 sta ggi+1
 lda gadr+1
 sta ggo+2
 sta ggi+2
 lda #0
 ldx #51
ggo: sta $ffff,x
 lda gvel                     ; Lage in Viertelbildern
 clc
 adc gfrc
 tax
 and #3
 sta gfrc
 txa
 cmp #$80
 ror
 cmp #$80
 ror
 ldy #0
 cmp #$80
 bcc :+
 dey
: sty gt0
 clc
 adc gpos
 tax
 lda gpos+1
 adc gt0
 bmi gs3
 cmp gend+1
 bcc gs2
 bne gs3
 cpx gend
 bcs gs3
gs2: sta gpos+1
 stx gpos
gs3: jsr gaddr
 jsr k_fetch
 ldx #5                       ; Tonhoehe nach dem Betrag der Geschwindigkeit: * |v| / 4
gs4: ldy grg,x
ggi: lda $ffff,y              ; (Adresse eingesetzt)
 sta gt0
 iny
 lda (k_c),y
 sta gt1
 lda gvel
 bpl :+
 eor #255
 clc
 adc #1
: sta gt2
 lda #0
 sta gt3
 sta gt4
: dec gt2
 bmi :+
 clc
 lda gt3
 adc gt0
 sta gt3
 lda gt4
 adc gt1
 sta gt4
 jmp :-
: lsr gt4
 ror gt3
 lsr gt4
 ror gt3
 lda gt4
 sta (k_c),y
 dey
 lda gt3
 sta (k_c),y
 dex
 bpl gs4
 lda gpos                     ; Augen
 lsr
 and #7
 clc
 adc #4
 sta $cff8
 sta $cff9
 clc
 rts
gdone: lda #0
 sta $cff8
 sta $cff9
 ldx #50                      ; still
 lda gadr
 sta k_c
 lda gadr+1
 sta k_c+1
 ldy #49
 txa
 lda #0
: sta (k_c),y
 dey
 bpl :-
 sec
 rts
grg: .byte 0,7,14,25,32,39
; Dauer, Geschwindigkeit in Viertelbildern
gtab: .byte 10,<-4, 8,<-12, 4,1, 7,14, 7,<-14, 5,6, 5,<-6, 5,6, 5,<-6, 9,16, 9,<-16, 4,0, 6,10, 6,<-8, 6,10, 14,<-10, 30,4, 6,<-16, 12,3, 10,2, 8,1, 0
gadr: .res 2,0
gpos: .res 2,0
gend: .res 2,0
gseg: .byte 0
gcnt: .byte 0
gvel: .byte 0
gfrc: .byte 0
gt0: .byte 0
gt1: .byte 0
gt2: .byte 0
gt3: .byte 0
gt4: .byte 0
