"""SIX THROATS: deutsche Laute als Formanttabellen und daraus Bildfolgen (50 je Sekunde, 8 Byte je Bild).
Bild: 0/1 Tonhoehe in 1/256 Halbton (MIDI; Highbyte 0 = kein Ton), 2 F1/4, 3 F2/12, 4 F3/16, 5 Pegel F2, 6 Pegel F3 (oder bei Rauschen: Filter/49 Hz), 7 Rauschen<<4 | Lautstaerke"""
#       F1   F2   F3    A2   A3   laut  Rauschen Filter Dauer stimmhaft
LAUT={
 'A':( 750,1250,2550, .60, .22, 15, 0,   0, 9,1),'E':( 400,2150,2750, .35, .30, 13, 0,   0, 9,1),'I':( 290,2250,3000, .30, .28, 12, 0,   0, 9,1),
 'O':( 420, 800,2550, .60, .08, 14, 0,   0, 9,1),'U':( 310, 720,2350, .45, .05, 13, 0,   0, 9,1),'&':( 560,1800,2550, .50, .30, 14, 0,   0, 6,1), # & = kurzes offenes E
 'Q':( 460,1500,2500, .45, .15, 11, 0,   0, 5,1), # Schwa
 'J':( 270,2300,3000, .30, .25, 10, 0,   0, 4,1),'w':( 450, 850,2400, .55, .06, 13, 0,   0, 7,1), # w = zweiter Teil von AU
 'i':( 380,2000,2700, .40, .25, 12, 0,   0, 7,1), # zweiter Teil von EI
 'r':( 480,1200,2300, .45, .10, 10, 0,   0, 4,1),
 'M':( 250,1000,2200, .12, .05,  8, 0,   0, 5,1),'N':( 260,1550,2500, .14, .07,  8, 0,   0, 5,1),'G':( 270,2050,2600, .12, .06,  8, 0,   0, 6,1),'L':( 340,1100,2700, .30, .10,  9, 0,   0, 4,1),
 'v':( 300,1000,2300, .20, .05,  8, 3,3800, 5,1),'z':( 280,1600,2500, .12, .05,  8, 5,5600, 6,1),
 's':( 300,1600,2500,   0,   0, 13,11,5800, 7,0),'S':( 300,1700,2500,   0,   0, 11,11,2700, 8,0),'C':( 300,2100,2800,   0,   0,  9, 9,3400, 6,0),'x':( 500,1100,2500,   0,   0,  9, 8,1300, 6,0),
 'f':( 300,1200,2300,   0,   0,  6, 7,4200, 6,0),'h':( 600,1300,2500,   0,   0,  8, 5,1500, 4,0),
 '-':( 400,1400,2500,   0,   0,  0, 0,   0, 3,0),                                      # Verschluss
 'k':( 300,1700,2400,   0,   0, 15,11,1900, 2,0),'t':( 300,1700,2600,   0,   0, 14,11,4600, 2,0),'p':( 300, 900,2300,   0,   0, 10, 9, 900, 2,0),
 'b':( 220, 850,2200,   0,   0,  6, 0,   0, 3,1),'d':( 220,1700,2600,   0,   0,  6, 0,   0, 3,1),'g':( 220,1900,2400,   0,   0,  6, 0,   0, 3,1)}
def folge(txt,ton=48.0,tempo=1.0):
    """txt: Laute, dahinter wahlweise :Bilder und @MIDI (gilt weiter); '_' = Pause. Beispiel 'k:2 A@55:8 w s b A w:12'"""
    B=[];T=ton;marks=[]
    for w in txt.split():
        l=w[0];n=None
        if l=='#':marks.append((len(B),w[1:]));continue
        for p in w[1:].replace('@',' @').replace(':',' :').split():
            if p[0]=='@':T=float(p[1:])
            else:n=int(p[1:])
        q=LAUT['-' if l=='_' else l];n=n or max(1,round(q[8]*tempo));B+=[(l,q,T,i,n) for i in range(n)]
    N=len(B);F=[[float(b[1][k]) for b in B] for k in range(5)];lev=[float(b[1][5]) for b in B];ton_=[b[2] for b in B]
    # Formanten: Nachbar-Laute ziehen (gleitend ueber 5 Bilder), Pegel ueber 3, Pausen und Knalle bleiben hart
    def gl(v,r,ok):
        o=[]
        for i in range(N):
            s=[v[j] for j in range(max(0,i-r),min(N,i+r+1)) if ok(i,j)];o.append(sum(s)/len(s) if s else v[i])
        return o
    F=[gl(v,2,lambda i,j:B[j][0] not in'-_') if any(b[0] not in'-_' for b in B) else v for v in F] if N else F
    hart='-_ktp';lev=gl(lev,1,lambda i,j:(B[i][0] in hart)==(B[j][0] in hart) and B[i][0] not in hart or i==j)
    ton_=gl(ton_,1,lambda i,j:True);o=[]
    for i,b in enumerate(B):
        q=b[1];stim=q[9] and lev[i]>=1;p=round(ton_[i]*256) if stim else 0;ns=q[6];a2,a3=(F[3][i],F[4][i]) if stim else (0,0)
        o.append((p&255,p>>8,min(255,round(F[0][i]/4)),min(255,round(F[1][i]/12)),min(255,round(F[2][i]/16)),min(255,round(a2*255)),min(255,round((q[7]-30)/48.85)) if ns else min(255,round(a3*255)),ns<<4|min(15,round(lev[i]))))
    return o,marks
AEIOU='_:3 #A A@45:26 _:5 #E E@47:26 _:5 #I I@48:26 _:5 #O O@50:26 _:5 #U U@52:28 _:12'
KAUZ='_:4 #KAUZ -:2 k:2 h:3 A@50:8 w@49:8 -:3 t:1 s:9 #BAU -:1 b:3 A@47:10 w@45:16 _:14'
# Wiegenlied in C: 110 Schlaege, Viertel 27 Bilder
LIED=('_:4 #SCHU S:7 U@55:20 #HU h:4 U@52:23 _:3 #SCHU S:7 U@55:20 #HU h:4 U@52:23 _:4 '
 '#DIE d I@52:10 #NACHT N A@53:7 x:5 t:2 #IST I@55:6 s:5 t:2 #BLAU b L A@57:13 w:14 _:4 '
 '#IM I@57:7 M #WALD v A@55:7 L t:2 _:1 #DA d A@53:12 #SINGT z I@52:6 G@50:5 t:2 #DER d E@50:8 r:3 #KAUZ - k:3 h:2 A@48:16 w:14 - t:1 s:9 _:6 '
 '#U U@52:22 #HU h:4 U@55:22 _:2 #U U@53:22 #HU h:4 U@48:34 _:14')
