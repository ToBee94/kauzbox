; 38911: ein verspukter C64 im C64. Gastmaschine mit 4 KB Speicher (GM), eigenem BASIC und einer Bewohnerin zu viel.
; Alles, was der Gast weiss, steht in GM: Schnappschuesse davon (REU $000000, 256 x 4 KB) sind die Zeitmaschine.
.include "kauz.inc"
.import au_sfx
SCR=$cc00
GM=$9000                     ; Gastspeicher, 64 Zeilen zu 64 Byte
GS=GM+$300                   ; Systemzellen (Zeilen 12-15)
GSCR=GM+$400                 ; Gastbildschirm (Zeilen 16-31)
GPRG=GM+$800                 ; Gastprogramm (Zeilen 32-47)
GATT=GM+$c00                 ; Dachboden (Zeilen 48-63), letzte Zelle = Adresse 38911
C_LICHT=GM+8*64+12
C_S1=GM+6*64+20
C_S2=GM+8*64+20
C_S3=GM+10*64+20
C_ZAHL=GM+8*64+28
C_WORT=GM+6*64+36
C_LIST=GM+6*64+46
C_NAME=GM+10*64+46
C_BES=GM+$fff
; Systemzellen
stage=GS+0                   ; Stand der Geschichte
cx=GS+1
cy=GS+2
sayl=GS+3                    ; Kuno tippt gerade ab hier
sayh=GS+4
sayd=GS+5
lines=GS+6                   ; abgeschickte Zeilen (0-255)
tml=GS+7                     ; Bilder seit Stufenbeginn
tmh=GS+8
bord=GS+9
back=GS+10
fore=GS+11
inkind=GS+12                 ; 0 BASIC 1 Name 2 Passwort
runf=GS+13                   ; BASIC-Programm laeuft
pcl=GS+14
pch=GS+15
tpl=GS+16
tph=GS+17
fsp=GS+18                    ; FOR-Stapel: 3 Ebenen zu 8 Byte
kunox=GS+19
secd=GS+20
cycl=GS+21
answ=GS+22                   ; 1 = Name/Wort richtig eingegeben
curln=GS+24
remind=GS+26
wq=GS+27                     ; gefluesterter Text wird getippt: Rest
light=GS+28
wfrom=GS+29
door=GS+30
fst=GS+32                    ; 24 Byte
vars=GS+64                   ; A-Z zu 2 Byte
.zeropage
ap:  .res 2
bp:  .res 2
va:  .res 2                  ; Rechenwert
vb:  .res 2
tx:  .res 2                  ; Lesezeiger BASIC
tmp: .res 6
i:   .res 1
j:   .res 1
cc:  .res 1
errsp: .res 1
; Landschaft
mp:  .res 2
sdx: .res 2
sdy: .res 2
ddx: .res 2
ddy: .res 2
mx:  .res 1
my:  .res 1
d1:  .res 1
d2:  .res 1
ytop: .res 1
yn:  .res 1
eye: .res 1
hh:  .res 1
lev: .res 1
col: .res 1
prl: .res 1
th:  .res 2
rp:  .res 32                 ; 16 Zeilenzeiger
rng: .res 1
face: .res 1
edge: .res 1
ddx16: .res 1
ddy16: .res 1
c0:  .res 1
c1:  .res 1
.segment "LOWBSS"
CB:  .res 128                ; Spaltenpuffer
ibuf: .res 44
wbuf: .res 16*3              ; frei
wt:  .res 26                 ; gefluesterter Text
wslot: .res 1
stsent: .res 1
wst: .res 1                  ; 0 frei 1 wartet 2 wird getippt
outc: .res 1
kstat: .res 1
scolr: .res 1                ; gezeigte Schriftfarbe
snapc: .res 1                ; naechster Schnappschuss
snapn: .res 1                ; so viele gibt es (hoechstens 255)
view: .res 1                 ; wie viele Schritte zurueck
snapt: .res 1
posx: .res 2
posy: .res 2
ang: .res 1
eyh: .res 1
lastf: .res 1
nf:  .res 1
bank: .res 1                 ; 0/1: Puffer, der gerade gezeigt wird
grab: .res 1
gtime: .res 1
tcell: .res 2
tgt: .res 2
hmode: .res 1
mono: .res 1
hash: .res 1
fblink: .res 1
stepc: .res 1
sndv: .res 8
seq: .res 1
seqt: .res 1
clk: .res 1
wind: .res 2
bleed: .res 1
visits: .res 1
ln:  .res 41
lnp: .res 1
endt: .res 2
ended: .res 1
kbn: .res 1
kist: .res 1
kisq: .res 1
kiwho: .res 1
kitx: .res 2
kitm: .res 2
kisent: .res 1
kichk: .res 1
kilen: .res 1
kbuf: .res 34
ATTR=$0400                   ; 1 KB: Merkzellen der oberen 16 Zeilen
.segment "BSS"
bmscr: .res $400
sql: .res 512
sqh: .res 512
sqnl: .res 512
sqnh: .res 512
fsnd: .res 128               ; ab $8C40: Mattscheibe
kibuf: .res 120
.segment "INTRO"
app_name: .byte "38911",$ff
app_help: .byte "IN DEINEM C64 STECKT NOCH EIN C64.",$fe,"DARIN WOHNT JEMAND.",$ff
app_id: .byte 7
.include "gag.s"
.segment "CODE"
.include "guest.s"
.include "basic.s"
.include "story.s"
.include "ki.s"
.include "land.s"
.include "snd.s"
.segment "CODE"
app_start: ldx #0            ; Schrift: 128 Zeichen + Umkehrung
: .repeat 4,k
 lda font8+k*256,x
 sta $c000+k*256,x
 eor #$ff
 sta $c400+k*256,x
 .endrepeat
 inx
 bne :-
 jsr mktab
 ldx #0
: lda eyes8,x
 sta $c800,x
 inx
 bne :-
 lda #1
 sta k_keymode
 lda #255
 sta stsent
 lda #0
 sta kbn
 sta wst
 sta kist
 sta ended
 sta bleed
 sei
 lda #<sirq
 sta k_irqv
 lda #>sirq
 sta k_irqv+1
 cli
restart: ldx #$ff
 txs
 jsr boot
 jsr gmode
 jmp gloop
.segment "RODATA"
font8: .incbin "font8.bin"
eyes8: .incbin "../../gfx/eyes.bin"
.include "data.inc"
