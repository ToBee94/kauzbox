; erzeugt von gen.py
NOISE=251
NNOISE=4
TREES=208
PL_KNEIPE=16
PL_KIRCHE=28
PL_BAECK=4
PL_METZ=35
PL_KUECHE=17
nplace_l: .byte <nplace0,<nplace1,<nplace2,<nplace3,<nplace4,<nplace5,<nplace6,<nplace7,<nplace8,<nplace9,<nplace10,<nplace11,<nplace12,<nplace13,<nplace14,<nplace15,<nplace16,<nplace17,<nplace18,<nplace19,<nplace20,<nplace21,<nplace22,<nplace23,<nplace24,<nplace25,<nplace26,<nplace27,<nplace28,<nplace29,<nplace30,<nplace31,<nplace32,<nplace33,<nplace34,<nplace35,<nplace36,<nplace37,<nplace38,<nplace39,<nplace40,<nplace41,<nplace42,<nplace43,<nplace44,<nplace45,<nplace46,<nplace47,<nplace48,<nplace49,<nplace50,<nplace51,<nplace52,<nplace53,<nplace54,<nplace55,<nplace56
nplace_h: .byte >nplace0,>nplace1,>nplace2,>nplace3,>nplace4,>nplace5,>nplace6,>nplace7,>nplace8,>nplace9,>nplace10,>nplace11,>nplace12,>nplace13,>nplace14,>nplace15,>nplace16,>nplace17,>nplace18,>nplace19,>nplace20,>nplace21,>nplace22,>nplace23,>nplace24,>nplace25,>nplace26,>nplace27,>nplace28,>nplace29,>nplace30,>nplace31,>nplace32,>nplace33,>nplace34,>nplace35,>nplace36,>nplace37,>nplace38,>nplace39,>nplace40,>nplace41,>nplace42,>nplace43,>nplace44,>nplace45,>nplace46,>nplace47,>nplace48,>nplace49,>nplace50,>nplace51,>nplace52,>nplace53,>nplace54,>nplace55,>nplace56
nplace0: .byte "WOHNUNG 1",$ff
nplace1: .byte "WOHNUNG 2",$ff
nplace2: .byte "WOHNUNG 3",$ff
nplace3: .byte "WOHNUNG 4",$ff
nplace4: .byte "B[CKEREI",$ff
nplace5: .byte "BACKSTUBE",$ff
nplace6: .byte "BIBLIOTHEK",$ff
nplace7: .byte "SCHULARCHIV",$ff
nplace8: .byte "KLASSENZIMMER",$ff
nplace9: .byte "LEHRERZIMMER",$ff
nplace10: .byte "WOHNUNG 5",$ff
nplace11: .byte "POSTAMT",$ff
nplace12: .byte "WOHNUNG 6",$ff
nplace13: .byte "WOHNUNG 7",$ff
nplace14: .byte "HOTELZIMMER",$ff
nplace15: .byte "WOHNUNG 8",$ff
nplace16: .byte "KNEIPE",$ff
nplace17: .byte "K]CHE",$ff
nplace18: .byte "ARCHIV",$ff
nplace19: .byte "UHRWERK",$ff
nplace20: .byte "B]RGERMEISTER",$ff
nplace21: .byte "SITZUNGSSAAL",$ff
nplace22: .byte "POLIZEI",$ff
nplace23: .byte "MELDEAMT",$ff
nplace24: .byte "GLOCKENTURM",$ff
nplace25: .byte "WOHNUNG 9",$ff
nplace26: .byte "ORGELEMPORE",$ff
nplace27: .byte "SAKRISTEI",$ff
nplace28: .byte "KIRCHE",$ff
nplace29: .byte "PFARRHAUS",$ff
nplace30: .byte "LABOR",$ff
nplace31: .byte "WOHNUNG 10",$ff
nplace32: .byte "PRAXIS",$ff
nplace33: .byte "WOHNUNG 11",$ff
nplace34: .byte "APOTHEKE",$ff
nplace35: .byte "METZGEREI",$ff
nplace36: .byte "LAGER",$ff
nplace37: .byte "WOHNUNG 12",$ff
nplace38: .byte "B]RO",$ff
nplace39: .byte "WOHNUNG 13",$ff
nplace40: .byte "FABRIK",$ff
nplace41: .byte "WERKSTATT",$ff
nplace42: .byte "VORF]HRRAUM",$ff
nplace43: .byte "WOHNUNG 14",$ff
nplace44: .byte "FOTOSTUDIO",$ff
nplace45: .byte "WOHNUNG 15",$ff
nplace46: .byte "KINO",$ff
nplace47: .byte "WOHNUNG 16",$ff
nplace48: .byte "STRASSE 1",$ff
nplace49: .byte "STRASSE 2",$ff
nplace50: .byte "STRASSE 3",$ff
nplace51: .byte "STRASSE 4",$ff
nplace52: .byte "STRASSE 5",$ff
nplace53: .byte "STRASSE 6",$ff
nplace54: .byte "STRASSE 7",$ff
nplace55: .byte "STRASSE 8",$ff
nplace56: .byte "TREPPENHAUS",$ff
nname_l: .byte <nname0,<nname1,<nname2,<nname3,<nname4,<nname5,<nname6,<nname7,<nname8,<nname9,<nname10,<nname11,<nname12,<nname13,<nname14,<nname15,<nname16,<nname17,<nname18,<nname19,<nname20,<nname21,<nname22,<nname23,<nname24,<nname25,<nname26,<nname27,<nname28,<nname29,<nname30,<nname31,<nname32,<nname33,<nname34,<nname35,<nname36,<nname37,<nname38,<nname39,<nname40,<nname41,<nname42,<nname43,<nname44,<nname45,<nname46,<nname47,<nname48,<nname49,<nname50,<nname51,<nname52,<nname53,<nname54,<nname55,<nname56,<nname57,<nname58,<nname59,<nname60,<nname61,<nname62,<nname63
nname_h: .byte >nname0,>nname1,>nname2,>nname3,>nname4,>nname5,>nname6,>nname7,>nname8,>nname9,>nname10,>nname11,>nname12,>nname13,>nname14,>nname15,>nname16,>nname17,>nname18,>nname19,>nname20,>nname21,>nname22,>nname23,>nname24,>nname25,>nname26,>nname27,>nname28,>nname29,>nname30,>nname31,>nname32,>nname33,>nname34,>nname35,>nname36,>nname37,>nname38,>nname39,>nname40,>nname41,>nname42,>nname43,>nname44,>nname45,>nname46,>nname47,>nname48,>nname49,>nname50,>nname51,>nname52,>nname53,>nname54,>nname55,>nname56,>nname57,>nname58,>nname59,>nname60,>nname61,>nname62,>nname63
nname0: .byte "EMIL",$ff
nname1: .byte "HERTA",$ff
nname2: .byte "OTTO",$ff
nname3: .byte "LOTTE",$ff
nname4: .byte "KARL",$ff
nname5: .byte "ERNA",$ff
nname6: .byte "HANS",$ff
nname7: .byte "FRIEDA",$ff
nname8: .byte "KURT",$ff
nname9: .byte "ILSE",$ff
nname10: .byte "PAUL",$ff
nname11: .byte "GRETA",$ff
nname12: .byte "FRITZ",$ff
nname13: .byte "ANNA",$ff
nname14: .byte "HUGO",$ff
nname15: .byte "ELSE",$ff
nname16: .byte "ERWIN",$ff
nname17: .byte "MARTHA",$ff
nname18: .byte "GEORG",$ff
nname19: .byte "KLARA",$ff
nname20: .byte "BRUNO",$ff
nname21: .byte "EMMA",$ff
nname22: .byte "MAX",$ff
nname23: .byte "PAULA",$ff
nname24: .byte "ANTON",$ff
nname25: .byte "IDA",$ff
nname26: .byte "OSKAR",$ff
nname27: .byte "OLGA",$ff
nname28: .byte "WILLI",$ff
nname29: .byte "RUTH",$ff
nname30: .byte "RUDI",$ff
nname31: .byte "VERA",$ff
nname32: .byte "LUDWIG",$ff
nname33: .byte "THEA",$ff
nname34: .byte "VIKTOR",$ff
nname35: .byte "MINNA",$ff
nname36: .byte "ALFRED",$ff
nname37: .byte "AGNES",$ff
nname38: .byte "BERT",$ff
nname39: .byte "BERTA",$ff
nname40: .byte "KONRAD",$ff
nname41: .byte "DORA",$ff
nname42: .byte "THEO",$ff
nname43: .byte "EDITH",$ff
nname44: .byte "FELIX",$ff
nname45: .byte "GERDA",$ff
nname46: .byte "JAKOB",$ff
nname47: .byte "HILDE",$ff
nname48: .byte "ARNO",$ff
nname49: .byte "IRMA",$ff
nname50: .byte "GUSTAV",$ff
nname51: .byte "JOHANNA",$ff
nname52: .byte "HEINZ",$ff
nname53: .byte "KAETHE",$ff
nname54: .byte "LEO",$ff
nname55: .byte "LUISE",$ff
nname56: .byte "SIMON",$ff
nname57: .byte "META",$ff
nname58: .byte "ERICH",$ff
nname59: .byte "NORA",$ff
nname60: .byte "WALTER",$ff
nname61: .byte "RESI",$ff
nname62: .byte "ADAM",$ff
nname63: .byte "TILLY",$ff
njob_l: .byte <njob0,<njob1,<njob2,<njob3,<njob4,<njob5,<njob6,<njob7,<njob8,<njob9,<njob10,<njob11,<njob12,<njob13,<njob14,<njob15,<njob16,<njob17,<njob18,<njob19,<njob20,<njob21,<njob22,<njob23,<njob24,<njob25,<njob26,<njob27
njob_h: .byte >njob0,>njob1,>njob2,>njob3,>njob4,>njob5,>njob6,>njob7,>njob8,>njob9,>njob10,>njob11,>njob12,>njob13,>njob14,>njob15,>njob16,>njob17,>njob18,>njob19,>njob20,>njob21,>njob22,>njob23,>njob24,>njob25,>njob26,>njob27
njob0: .byte "B[CKER",$ff
njob1: .byte "VERK[UFER",$ff
njob2: .byte "LEHRER",$ff
njob3: .byte "ARCHIVAR",$ff
njob4: .byte "POSTLER",$ff
njob5: .byte "WIRT",$ff
njob6: .byte "KELLNER",$ff
njob7: .byte "KOCH",$ff
njob8: .byte "POLIZIST",$ff
njob9: .byte "BEAMTER",$ff
njob10: .byte "STADTRAT",$ff
njob11: .byte "PFARRER",$ff
njob12: .byte "ORGANIST",$ff
njob13: .byte "LABORANT",$ff
njob14: .byte "APOTHEKER",$ff
njob15: .byte "METZGER",$ff
njob16: .byte "ARBEITER",$ff
njob17: .byte "SCHLOSSER",$ff
njob18: .byte "LAGERIST",$ff
njob19: .byte "BUCHHALTER",$ff
njob20: .byte "FOTOGRAF",$ff
njob21: .byte "VORF]HRER",$ff
njob22: .byte "SCH]LER",$ff
njob23: .byte "UHRMACHER",$ff
njob24: .byte "RENTNER",$ff
njob25: .byte "MUSIKER",$ff
njob26: .byte "SCHREIBER",$ff
njob27: .byte "NICHTSTUER",$ff
nitem_l: .byte <nitem0,<nitem1,<nitem2,<nitem3,<nitem4,<nitem5,<nitem6,<nitem7,<nitem8,<nitem9,<nitem10,<nitem11,<nitem12,<nitem13,<nitem14,<nitem15
nitem_h: .byte >nitem0,>nitem1,>nitem2,>nitem3,>nitem4,>nitem5,>nitem6,>nitem7,>nitem8,>nitem9,>nitem10,>nitem11,>nitem12,>nitem13,>nitem14,>nitem15
nitem0: .byte "NICHTS",$ff
nitem1: .byte "MESSER",$ff
nitem2: .byte "HAMMER",$ff
nitem3: .byte "SEIL",$ff
nitem4: .byte "GIFT",$ff
nitem5: .byte "LEUCHTER",$ff
nitem6: .byte "PISTOLE",$ff
nitem7: .byte "BROT",$ff
nitem8: .byte "ZEITUNG",$ff
nitem9: .byte "BLUMEN",$ff
nitem10: .byte "BUCH",$ff
nitem11: .byte "BRIEF",$ff
nitem12: .byte "WURST",$ff
nitem13: .byte "FLASCHE",$ff
nitem14: .byte "SCHL]SSEL",$ff
nitem15: .byte "KATZE",$ff
nact_l: .byte <nact0,<nact1,<nact2,<nact3,<nact4,<nact5,<nact6,<nact7,<nact8,<nact9,<nact10,<nact11,<nact12,<nact13
nact_h: .byte >nact0,>nact1,>nact2,>nact3,>nact4,>nact5,>nact6,>nact7,>nact8,>nact9,>nact10,>nact11,>nact12,>nact13
nact0: .byte "STEHT HERUM",$ff
nact1: .byte "GEHT",$ff
nact2: .byte "ARBEITET",$ff
nact3: .byte "SCHL[FT",$ff
nact4: .byte "ISST",$ff
nact5: .byte "REDET MIT",$ff
nact6: .byte "STREITET MIT",$ff
nact7: .byte "LIEST",$ff
nact8: .byte "BETET",$ff
nact9: .byte "TRINKT",$ff
nact10: .byte "IST TOT",$ff
nact11: .byte "SCHREIT",$ff
nact12: .byte "WARTET",$ff
nact13: .byte "SIEHT SICH UM",$ff
nmot_l: .byte <nmot0,<nmot1,<nmot2,<nmot3,<nmot4,<nmot5
nmot_h: .byte >nmot0,>nmot1,>nmot2,>nmot3,>nmot4,>nmot5
nmot0: .byte "KEIN MOTIV BEKANNT",$ff
nmot1: .byte "SCHULDEN",$ff
nmot2: .byte "EIFERSUCHT",$ff
nmot3: .byte "ERPRESSUNG",$ff
nmot4: .byte "ENTLASSUNG",$ff
nmot5: .byte "ALTER STREIT",$ff
nwund_l: .byte <nwund0,<nwund1,<nwund2,<nwund3,<nwund4,<nwund5
nwund_h: .byte >nwund0,>nwund1,>nwund2,>nwund3,>nwund4,>nwund5
nwund0: .byte "EIN STICH. SAUBER, FAST H\FLICH.",$ff
nwund1: .byte "EIN SCHLAG. KEIN ZWEITER N\TIG.",$ff
nwund2: .byte "ERW]RGT. SPUREN VON HANF.",$ff
nwund3: .byte "BLAUE LIPPEN. RIECHT NACH MANDEL.",$ff
nwund4: .byte "WACHS IM HAAR, BEULE AM KOPF.",$ff
nwund5: .byte "EIN SCHUSS. NIEMAND H\RTE HIN.",$ff
jobpl: .byte 5,4,8,18,11,16,16,17,22,23,21,28,26,30,34,35,40,41,36,38,44,42,8,19,6,16,6,16
jobs0: .byte 4,7,8,9,8,11,15,10,8,8,9,7,10,9,9,6,6,8,7,9,10,14,8,9,10,18,11,13
jobs1: .byte 12,17,15,17,16,22,22,20,18,16,14,17,16,17,18,14,15,17,15,17,18,22,13,16,12,22,17,16
jobseq: .byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,0,1,2,3,4,5,6,7
homes: .byte 0,1,2,3,10,12,13,15,25,31,33,37,39,43,45,47
wpl: .byte 0,17,41,36,34,28,22
lonely: .byte 6,7,18,19,24,26,30,36,42,44,14,27,21,38,9,41
leis: .byte 16,16,28,46,46,6,4,29,44,11,35,16,21,28,46,14
plact: .byte 0,0,0,0,4,0,7,0,0,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,0,0,0,0,8,7,0,0,0,0,0,4,0,0,0,0,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
plcol: .byte 5,2,6,3,7,2,2,5,5,3,5,7,4,2,4,4,2,3,2,4,7,6,6,5,6,5,2,4,6,5,3,2,7,6,5,2,4,3,5,5,2,7,4,4,3,2,2,4
plsnd: .byte 0,0,0,0,0,3,4,4,4,4,0,4,0,0,0,0,1,1,4,3,4,4,4,4,2,0,2,2,2,2,5,0,5,0,5,0,3,0,4,0,3,3,6,0,6,0,6,0,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
wkact: .byte 2,2,2,2,2,2,2,2,2,2,2,8,2,2,2,2,2,2,2,2,2,2,7,2,7,2,7,9
xbld: .byte 0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,3,3,3,4,4,4,4,4,4,4,4,4,4,5,5,5,5,5,5,5,5,5,5,6,6,6,6,6,6,6,6,6,6,7,7,7,7,7,7,7,7,7,7
xsid: .byte 0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1,0,0,0,0,2,1,1,1,1,1
bxl: .byte 0,64,128,192,0,64,128,192
bxh: .byte 0,1,2,3,5,6,7,8
maprl: .byte 0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0
maprh: .byte 0,1,2,3,5,6,7,8,10,11,12,13,15,16,17,18,20,21,22,23,25
xslot: .byte 4,26,48,70,92,114
ovy: .byte 93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,93,94,94,95,96,96,97,97,98,99,99,100,100,101,102,102,103,103,104,105,105,106,106,107,108,108,109,109,110,111,111,112,112,113,114,114,115,115,116,117,117,118,118,119,120,120,121,121,122,123,123,124,124,125,126,126,127,127,128,129,129,130,130,131,132,132,133,133,134,135,135,136,136,137,138,138,139,139,140,141,141,142,143,143,144,145,145,146,147,147,148,149,149,150,151,151,152,153,153,154,155,155,156,157,158,158,159,160,160,161,162,162,163,164,164,165,166,166,167,168,168,169,170,170,171,172,172,173,174,175,175,176,177,177,178,179,179,180,181,181,182,183,183,184,185,185,186,187,187
itab: .byte 0,254,252,250,0,254,252,250,0,254,253,251,0,254,253,252,0,255,254,253,0,255,254,253,0,255,255,254,0,255,255,255,0,0,0,0,0,0,0,0,0,0,1,1,0,0,1,2,0,1,2,3,0,1,2,3,0,1,3,4,0,1,3,5,0,2,4,6
plb: .byte 0,0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2,3,3,3,3,3,3,4,4,4,4,4,4,5,5,5,5,5,5,6,6,6,6,6,6,7,7,7,7,7,7,0,1,2,3,4,5,6,7,0,0,0,0,0,0,0,0
ply: .byte 106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,106,106,146,146,186,186,211,211,211,211,211,211,211,211,211,211,211,211,211,211,211,211
plo: .byte 0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,168,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
sky: .byte 0,0,0,0,0,6,4,14,14,3,3,3,3,3,3,3,14,14,10,4,6,0,0,0
frql: .byte 0,78,113,150,190,231,20,66,116,169,224,27,90,156,226,44,123,207,39,133,232,81,192,55,180,56,196,89,247,157,78,10,208,162,129,109,103,112,137,178,237,59,156,19,160,68,2,218,206,224,17,100,218,118,57,38,64,137,4,180,156,192,34,200,180,235,114,76,128,18,8,104
frqh: .byte 0,2,2,2,2,2,3,3,3,3,3,4,4,4,4,5,5,5,6,6,6,7,7,8,8,9,9,10,10,11,12,13,13,14,15,16,17,18,19,20,21,23,24,26,27,29,31,32,34,36,39,41,43,46,49,52,55,58,62,65,69,73,78,82,87,92,98,104,110,117,124,131
