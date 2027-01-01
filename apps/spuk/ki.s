; ============================================================ Freie Antworten aus dem Server (KI). Ohne Server, ohne Antwort, nach 10 s: die festen Saetze
; C64 -> Server: 30 [Folge, Stufe, wer (Handy oder 255), Text]. Server -> C64: 30 [Folge, Stueck, Text, $fe = neue Zeile], 31 [Folge, 1 gut | 0 selber, Stuecke]
; kist: 0 nichts, 1 Kuno denkt nach, 2 Antwort ist da, 3 abgebrochen, das Handy bekommt noch einen festen Satz, 4 keine Antwort
KIMAX=118
; Anfrage: Text ap, A = wer. C=1: laeuft, C=0: kein Server
kistart: sta kiwho
 lda k_net
 cmp #2
 bne ks8
 lda ap
 sta kitx
 lda ap+1
 sta kitx+1
 lda #0
 sta kichk
 sta kilen
 sta kitm
 sta kitm+1
 sta kisent
 inc kisq
 lda #1
 sta kist
 sec
 rts
ks8: clc
 rts
; Abbruch durch Taste oder Geschichte. ap bleibt
kicancel: lda kist
 beq kc9
 cmp #3
 beq kc9
 jsr kidots
 ldx #0
 lda kiwho
 bmi :+
 ldx #3
: stx kist
kc9: rts
kidots: ldx cy               ; Denkpunkte weg
 jsr grow
 ldy cx
 lda #0
 sta cx
: sta (bp),y
 dey
 bpl :-
 rts
; jedes Bild
kitick: lda kist
 bne :+
kt9: rts
: cmp #3
 beq kt9
 cmp #1
 bne kidone
 lda sayh                    ; kann nicht sein, aber dann waere hier Schluss
 bne kt9
 lda kisent
 bne :+
 jsr kisend
: inc kitm
 bne :+
 inc kitm+1
: lda kitm+1                 ; 500 Bilder
 beq :+
 lda kitm
 cmp #244
 bcc :+
 lda #4
 sta kist
 rts
: lda kitm                   ; Punkt, Punkt, Punkt, und von vorn
 and #15
 bne kt9
 lda cx
 cmp #3
 bcs kidots
 lda #'.'
 jsr gputc
 lda #11
 tax
 lda #$04
 jmp blip
kidone: jsr kidots
 lda kiwho
 bpl kiph
 lda kist                    ; der Spieler hat gefragt
 pha
 lda #0
 sta kist
 pla
 cmp #2
 bne :+
 LDW ap,kibuf
 jmp say
: jmp typedfix
kiph: lda kist
 pha
 lda #0
 sta kist
 sta wst
 pla
 cmp #2
 bne :+
 LDW ap,kibuf
 jmp :++
: jsr wfix
: jsr tophone
 jmp say
; Anfrage abschicken; geht es nicht, naechstes Bild wieder
kisend: lda kisq
 sta k_sbuf+2
 lda stage
 sta k_sbuf+3
 lda kiwho
 sta k_sbuf+4
 lda kitx
 sta ap
 lda kitx+1
 sta ap+1
 ldy #0
: lda (ap),y
 bmi :+
 sta k_sbuf+5,y
 iny
 cpy #38
 bne :-
: iny
 iny
 iny
 lda #30
 ldx #255
 jsr k_send
 bcs :+
 lda #1
 sta kisent
: rts
; Ereignis 30 / 31. Alles, was nicht zur laufenden Anfrage passt, faellt weg
kiev: lda kist
 cmp #1
 bne ke9
 lda k_ev+2
 cmp #3
 bcc ke9
 lda k_ev+3
 cmp kisq
 bne ke9
 lda k_ev+1
 cmp #31
 beq kiend
 lda k_ev+4                  ; genau das naechste Stueck
 cmp kichk
 bne ke9
 inc kichk
 ldy #2
 ldx kilen
: cpx #KIMAX
 bcs :++
 lda k_ev+3,y
 cmp #$fe
 beq :+
 cmp #64
 bcc :+
 lda #0
: sta kibuf,x
 inx
 iny
 cpy k_ev+2
 bcc :--
: stx kilen
 lda #$ff
 sta kibuf,x
ke9: rts
kiend: ldx #4
 lda k_ev+4
 beq :+
 lda k_ev+5
 cmp kichk
 bne :+
 lda kilen
 beq :+
 ldx #2
: stx kist
 rts
; Abgebrochenes Gefluester: das Handy soll trotzdem etwas hoeren
kiowe: lda kist
 cmp #3
 bne :+
 lda #0
 sta kist
 sta wst
 jsr wfix
 jmp tophone
: rts
; Hat der Spieler einfach drauflos geredet (ibuf)? C=1 ja
istalk: LDW tx,ibuf
 jsr skip
 cmp #'A'
 bcc it0
 cmp #'Z'+1
 bcs it0
 ldy #1                      ; A=... ist BASIC
: lda (tx),y
 bmi it1
 iny
 cmp #0
 beq :-
 cmp #'='
 beq it0
it1: ldx #0
 jsr token
 bcc it9
 lda ittab,x                 ; PRINT, POKE, GOTO, IF, NEXT, REM bleiben BASIC, auch zusammengeschrieben
 beq it0
 ldy #0                      ; LISTE, ENDE, FORT, SYSTEM: Wort geht weiter und nirgends steht ein =
 lda (tx),y
 bmi it0
 cmp #'A'
 bcc it0
 cmp #'Z'+1
 bcs it0
: lda (tx),y
 bmi it9
 iny
 cmp #'='
 bne :-
it0: clc
 rts
it9: sec
 rts
ittab: .byte 0,0,0,0,1,0,1,1,1,0,1,1,1,1,1,1
