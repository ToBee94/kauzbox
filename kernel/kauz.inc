; ============================================================ KAUZ-KERN: gemeinsame Schnittstelle, siehe docs/API.md
.setcpu "6502"
.macpack longbranch
; ---- Zeropage $02-$1F gehoert dem Kern, $20-$FF der Anwendung
k_c   = $08   ; REU-DMA: C64-Adresse (2)
k_r   = $0a   ; REU-Adresse (3)
k_n   = $0d   ; Laenge (2)
k_s   = $0f   ; Textzeiger (2)
k_d   = $11   ; Bildschirmziel (2)
k_frm = $13   ; Bildzaehler (IRQ)
k_joy = $14   ; 1 hoch 2 runter 4 links 8 rechts 16 Feuer 32 Leertaste
k_new = $15   ; neu gedrueckt
k_key = $16   ; neu gedrueckte Taste als Zeichen, 0 = keine
k_col = $17   ; Farbe fuer k_print
.global k_frame,k_wait,k_pump,k_fetch,k_stash,k_swap,k_print,k_at,k_cls,k_font,k_bmprint
.global k_irqv,k_irqdef,k_irqx,k_exit,k_keymode,k_hz,k_rnd,k_seed
.global k_net,k_room,k_np,k_pj,k_pnew,k_pcol,k_pname,k_ev,k_evget,k_send,k_sbuf,k_asset,k_ast,k_atag,k_alen,k_apos,k_host,k_port,k_sidoff,k_netstart,k_netid,k_nerr,k_nwhy,k_netstop
.global app_start,app_name,app_gag,app_id,app_help,ig_phase,ig_t
.repeat 64,i
.charmap 32+i,i
.endrepeat
.macro LDW dst,val
 lda #<(val)
 sta dst
 lda #>(val)
 sta dst+1
.endmacro
.macro REUA val            ; 24-Bit-REU-Adresse nach k_r
 lda #<(val)
 sta k_r
 lda #>(val)
 sta k_r+1
 lda #^(val)
 sta k_r+2
.endmacro
.macro PRINT row,col,colour,adr   ; Text (Ende $ff) auf den Zeichenbildschirm
 lda #colour
 sta k_col
 LDW k_s,adr
 ldx #row
 ldy #col
 jsr k_print
.endmacro
.global k_keep,k_recall,k_qr,k_qrs,k_token,k_putc,k_scrp,k_bmp,k_num,k_dec,k_players,ig_l
