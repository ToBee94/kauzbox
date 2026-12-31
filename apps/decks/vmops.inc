; erzeugt von vmops.py
.segment "CODE"
o01: jsr e_inx
 LOADP
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o03: jsr e_inx
 jmp i_slo
o04: FETCH
 jmp next
o05: FETCH
 tax
 lda gzp,x
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o06: FETCH
 tax
 lda gzp,x
 asl
 rol gc
 sta gzp,x
 sta gn
 sta gz
 jmp next
o07: jsr e_zp
 jmp i_slo
o09: FETCH
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o0A: lda ga
 asl
 rol gc
 sta ga
 sta gn
 sta gz
 jmp next
o0B: FETCH
 and ga
 sta ga
 sta gn
 sta gz
 asl
 rol gc
 jmp next
o0C: FETCH
 FETCH
 jmp next
o0D: FETCH
 sta eal
 FETCH
 tax
 LOADP
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o0E: jsr r_abs
 asl
 rol gc
 jmp wnz
o0F: jsr e_abs
 jmp i_slo
o10: FETCH
 sta tA
 ldx gn
 bpl :+
 jmp next
: jmp brt
o11: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o13: jsr e_iny
 jmp i_slo
o15: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o16: jsr r_zpx
 asl
 rol gc
 jmp wnz
o17: jsr e_zpx
 jmp i_slo
o18: lda #0
 sta gc
 jmp next
o19: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o1B: jsr e_aby
 jmp i_slo
o1D: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 ora ga
 sta ga
 sta gn
 sta gz
 jmp next
o1E: jsr r_abx
 asl
 rol gc
 jmp wnz
o1F: jsr e_abx
 jmp i_slo
o21: jsr e_inx
 LOADP
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o23: jsr e_inx
 jmp i_rla
o24: FETCH
 tax
 lda gzp,x
 jmp dobit
o25: FETCH
 tax
 lda gzp,x
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o26: FETCH
 tax
 lda gzp,x
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 sta gzp,x
 sta gn
 sta gz
 jmp next
o27: jsr e_zp
 jmp i_rla
o29: FETCH
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o2A: lda ga
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 sta ga
 sta gn
 sta gz
 jmp next
o2C: FETCH
 sta eal
 FETCH
 tax
 LOADP
 jmp dobit
o2D: FETCH
 sta eal
 FETCH
 tax
 LOADP
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o2E: jsr r_abs
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 jmp wnz
o2F: jsr e_abs
 jmp i_rla
o30: FETCH
 sta tA
 ldx gn
 bmi :+
 jmp next
: jmp brt
o31: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o33: jsr e_iny
 jmp i_rla
o35: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o36: jsr r_zpx
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 jmp wnz
o37: jsr e_zpx
 jmp i_rla
o38: lda #1
 sta gc
 jmp next
o39: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o3B: jsr e_aby
 jmp i_rla
o3D: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 and ga
 sta ga
 sta gn
 sta gz
 jmp next
o3E: jsr r_abx
 tay
 lda gc
 lsr
 tya
 rol
 rol gc
 jmp wnz
o3F: jsr e_abx
 jmp i_rla
o41: jsr e_inx
 LOADP
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o43: jsr e_inx
 jmp i_sre
o45: FETCH
 tax
 lda gzp,x
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o46: FETCH
 tax
 lda gzp,x
 lsr
 rol gc
 sta gzp,x
 sta gn
 sta gz
 jmp next
o47: jsr e_zp
 jmp i_sre
o48: ldx gsp
 lda ga
 sta gst,x
 dec gsp
 jmp next
o49: FETCH
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o4A: lda ga
 lsr
 rol gc
 sta ga
 sta gn
 sta gz
 jmp next
o4B: FETCH
 and ga
 lsr
 rol gc
 sta ga
 sta gn
 sta gz
 jmp next
o4D: FETCH
 sta eal
 FETCH
 tax
 LOADP
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o4E: jsr r_abs
 lsr
 rol gc
 jmp wnz
o4F: jsr e_abs
 jmp i_sre
o50: FETCH
 sta tA
 ldx gv
 beq :+
 jmp next
: jmp brt
o51: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o53: jsr e_iny
 jmp i_sre
o55: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o56: jsr r_zpx
 lsr
 rol gc
 jmp wnz
o57: jsr e_zpx
 jmp i_sre
o58: lda #0
 sta gi
 jmp next
o59: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o5B: jsr e_aby
 jmp i_sre
o5D: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 eor ga
 sta ga
 sta gn
 sta gz
 jmp next
o5E: jsr r_abx
 lsr
 rol gc
 jmp wnz
o5F: jsr e_abx
 jmp i_sre
o61: jsr e_inx
 LOADP
 jmp doadc
o63: jsr e_inx
 jmp i_rra
o65: FETCH
 tax
 lda gzp,x
 jmp doadc
o66: FETCH
 tax
 lda gzp,x
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 sta gzp,x
 sta gn
 sta gz
 jmp next
o67: jsr e_zp
 jmp i_rra
o68: inc gsp
 ldx gsp
 lda gst,x
 sta ga
 sta gn
 sta gz
 jmp next
o69: FETCH
 jmp doadc
o6A: lda ga
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 sta ga
 sta gn
 sta gz
 jmp next
o6D: FETCH
 sta eal
 FETCH
 tax
 LOADP
 jmp doadc
o6E: jsr r_abs
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 jmp wnz
o6F: jsr e_abs
 jmp i_rra
o70: FETCH
 sta tA
 ldx gv
 bne :+
 jmp next
: jmp brt
o71: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 jmp doadc
o73: jsr e_iny
 jmp i_rra
o75: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 jmp doadc
o76: jsr r_zpx
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 jmp wnz
o77: jsr e_zpx
 jmp i_rra
o78: lda #4
 sta gi
 jmp next
o79: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 jmp doadc
o7B: jsr e_aby
 jmp i_rra
o7D: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 jmp doadc
o7E: jsr r_abx
 tay
 lda gc
 lsr
 tya
 ror
 rol gc
 jmp wnz
o7F: jsr e_abx
 jmp i_rra
o81: jsr e_inx
 STORE ga
o83: jsr e_inx
 jmp i_sax
o84: FETCH
 tax
 lda gy
 sta gzp,x
 jmp next
o85: FETCH
 tax
 lda ga
 sta gzp,x
 jmp next
o86: FETCH
 tax
 lda gx
 sta gzp,x
 jmp next
o87: jsr e_zp
 jmp i_sax
o88: dec gy
 lda gy
 sta gn
 sta gz
 jmp next
o8A: lda gx
 sta ga
 sta gn
 sta gz
 jmp next
o8C: FETCH
 sta eal
 FETCH
 tax
 STORE gy
o8D: FETCH
 sta eal
 FETCH
 tax
 STORE ga
o8E: FETCH
 sta eal
 FETCH
 tax
 STORE gx
o8F: jsr e_abs
 jmp i_sax
o90: FETCH
 sta tA
 lda gc
 lsr
 bcc :+
 jmp next
: jmp brt
o91: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 STORE ga
o94: FETCH
 clc
 adc gx
 tax
 lda gy
 sta gzp,x
 jmp next
o95: FETCH
 clc
 adc gx
 tax
 lda ga
 sta gzp,x
 jmp next
o96: FETCH
 clc
 adc gy
 tax
 lda gx
 sta gzp,x
 jmp next
o97: jsr e_zpy
 jmp i_sax
o98: lda gy
 sta ga
 sta gn
 sta gz
 jmp next
o99: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 STORE ga
o9A: lda gx
 sta gsp
 jmp next
o9D: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 STORE ga
oA0: FETCH
 sta gy
 sta gn
 sta gz
 jmp next
oA1: jsr e_inx
 LOADP
 sta ga
 sta gn
 sta gz
 jmp next
oA2: FETCH
 sta gx
 sta gn
 sta gz
 jmp next
oA3: jsr e_inx
 jmp i_lax
oA4: FETCH
 tax
 lda gzp,x
 sta gy
 sta gn
 sta gz
 jmp next
oA5: FETCH
 tax
 lda gzp,x
 sta ga
 sta gn
 sta gz
 jmp next
oA6: FETCH
 tax
 lda gzp,x
 sta gx
 sta gn
 sta gz
 jmp next
oA7: jsr e_zp
 jmp i_lax
oA8: lda ga
 sta gy
 sta gn
 sta gz
 jmp next
oA9: FETCH
 sta ga
 sta gn
 sta gz
 jmp next
oAA: lda ga
 sta gx
 sta gn
 sta gz
 jmp next
oAC: FETCH
 sta eal
 FETCH
 tax
 LOADP
 sta gy
 sta gn
 sta gz
 jmp next
oAD: FETCH
 sta eal
 FETCH
 tax
 LOADP
 sta ga
 sta gn
 sta gz
 jmp next
oAE: FETCH
 sta eal
 FETCH
 tax
 LOADP
 sta gx
 sta gn
 sta gz
 jmp next
oAF: jsr e_abs
 jmp i_lax
oB0: FETCH
 sta tA
 lda gc
 lsr
 bcs :+
 jmp next
: jmp brt
oB1: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 sta ga
 sta gn
 sta gz
 jmp next
oB3: jsr e_iny
 jmp i_lax
oB4: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 sta gy
 sta gn
 sta gz
 jmp next
oB5: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 sta ga
 sta gn
 sta gz
 jmp next
oB6: FETCH
 clc
 adc gy
 tax
 lda gzp,x
 sta gx
 sta gn
 sta gz
 jmp next
oB7: jsr e_zpy
 jmp i_lax
oB8: lda #0
 sta gv
 jmp next
oB9: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 sta ga
 sta gn
 sta gz
 jmp next
oBA: lda gsp
 sta gx
 sta gn
 sta gz
 jmp next
oBC: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 sta gy
 sta gn
 sta gz
 jmp next
oBD: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 sta ga
 sta gn
 sta gz
 jmp next
oBE: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 sta gx
 sta gn
 sta gz
 jmp next
oBF: jsr e_aby
 jmp i_lax
oC0: FETCH
 ldy gy
 jmp docmp
oC1: jsr e_inx
 LOADP
 ldy ga
 jmp docmp
oC3: jsr e_inx
 jmp i_dcp
oC4: FETCH
 tax
 lda gzp,x
 ldy gy
 jmp docmp
oC5: FETCH
 tax
 lda gzp,x
 ldy ga
 jmp docmp
oC6: FETCH
 tax
 lda gzp,x
 sec
 sbc #1
 sta gzp,x
 sta gn
 sta gz
 jmp next
oC7: jsr e_zp
 jmp i_dcp
oC8: inc gy
 lda gy
 sta gn
 sta gz
 jmp next
oC9: FETCH
 ldy ga
 jmp docmp
oCA: dec gx
 lda gx
 sta gn
 sta gz
 jmp next
oCB: FETCH
 jmp i_sbx
oCC: FETCH
 sta eal
 FETCH
 tax
 LOADP
 ldy gy
 jmp docmp
oCD: FETCH
 sta eal
 FETCH
 tax
 LOADP
 ldy ga
 jmp docmp
oCE: jsr r_abs
 sec
 sbc #1
 jmp wnz
oCF: jsr e_abs
 jmp i_dcp
oD0: FETCH
 sta tA
 ldx gz
 bne :+
 jmp next
: jmp brt
oD1: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 ldy ga
 jmp docmp
oD3: jsr e_iny
 jmp i_dcp
oD5: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 ldy ga
 jmp docmp
oD6: jsr r_zpx
 sec
 sbc #1
 jmp wnz
oD7: jsr e_zpx
 jmp i_dcp
oD8: lda #0
 sta gd
 jmp next
oD9: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 ldy ga
 jmp docmp
oDB: jsr e_aby
 jmp i_dcp
oDD: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 ldy ga
 jmp docmp
oDE: jsr r_abx
 sec
 sbc #1
 jmp wnz
oDF: jsr e_abx
 jmp i_dcp
oE0: FETCH
 ldy gx
 jmp docmp
oE1: jsr e_inx
 LOADP
 jmp dosbc
oE3: jsr e_inx
 jmp i_isc
oE4: FETCH
 tax
 lda gzp,x
 ldy gx
 jmp docmp
oE5: FETCH
 tax
 lda gzp,x
 jmp dosbc
oE6: FETCH
 tax
 lda gzp,x
 clc
 adc #1
 sta gzp,x
 sta gn
 sta gz
 jmp next
oE7: jsr e_zp
 jmp i_isc
oE8: inc gx
 lda gx
 sta gn
 sta gz
 jmp next
oE9: FETCH
 jmp dosbc
oEC: FETCH
 sta eal
 FETCH
 tax
 LOADP
 ldy gx
 jmp docmp
oED: FETCH
 sta eal
 FETCH
 tax
 LOADP
 jmp dosbc
oEE: jsr r_abs
 clc
 adc #1
 jmp wnz
oEF: jsr e_abs
 jmp i_isc
oF0: FETCH
 sta tA
 ldx gz
 beq :+
 jmp next
: jmp brt
oF1: FETCH
 tax
 lda gzp,x
 clc
 adc gy
 sta eal
 inx
 lda gzp,x
 adc #0
 tax
 LOADP
 jmp dosbc
oF3: jsr e_iny
 jmp i_isc
oF5: FETCH
 clc
 adc gx
 tax
 lda gzp,x
 jmp dosbc
oF6: jsr r_zpx
 clc
 adc #1
 jmp wnz
oF7: jsr e_zpx
 jmp i_isc
oF8: lda #8
 sta gd
 jmp next
oF9: FETCH
 clc
 adc gy
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 jmp dosbc
oFB: jsr e_aby
 jmp i_isc
oFD: FETCH
 clc
 adc gx
 sta eal
 FETCH
 adc #0
 tax
 LOADP
 jmp dosbc
oFE: jsr r_abx
 clc
 adc #1
 jmp wnz
oFF: jsr e_abx
 jmp i_isc
