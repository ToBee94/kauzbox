.segment "ZEROPAGE"
cp: .res 2                   ; Spaltenpuffer
f_n: .res 1
.segment "CODE"
; A Code, Y unterste Zeile, X Anzahl (>0)
fill: stx f_n
 pha
 txa
 and #7
 tax
 lda filo,x
 sta fij+1
 pla
fij: jmp fi8
fi8: sta (cp),y
 dey
fi7: sta (cp),y
 dey
fi6: sta (cp),y
 dey
fi5: sta (cp),y
 dey
fi4: sta (cp),y
 dey
fi3: sta (cp),y
 dey
fi2: sta (cp),y
 dey
fi1: sta (cp),y
 dey
 pha
 lda f_n
 sec
 sbc #8
 sta f_n
 beq fi9
 bcc fi9
 pla
 bcs fi8
fi9: pla
 rts
.assert >fi8 = >fi1, lderror, "fill ueber Seitengrenze"
filo: .byte <fi8,<fi1,<fi2,<fi3,<fi4,<fi5,<fi6,<fi7
