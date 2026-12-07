<CsoundSynthesizer>

<CsOptions>

-o dac

</CsOptions>

<CsInstruments>

sr = 48000
ksmps = 64
nchnls = 2
0dbfs = 1

giKey init 0

#define band #/home/faddy/publish/band#

alwayson "output"

instr output

aLeft chnget "left"
aRight chnget "right"

denorm aLeft
denorm aRight

aLeft clip aLeft, 1, 0dbfs
aRight clip aRight, 1, 0dbfs

outs aLeft, aRight

chnclear "left"
chnclear "right"

endin

giOudSine ftgen 0, 0, 16384, 10, 1
giOudTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

instr 1, Oud

iPLength init p4
iPreviousLength init p5
iNextLength init p6

iPLeft init p7
iPreviousLeft init p8
iNextLeft init p9

iPRight init p10
iPreviousRight init p11
iNextRight init p12

iPScale init p13
iPreviousScale init p14
iNextScale init p15

iPOctave init p16
iPreviousOctave init p17
iNextOctave init p18

iPTone init p19
iPreviousTone init p20
iNextTone init p21

iPAttack init p22
iPreviousAttack init p23
iNextAttack init p24

iPSustain init p25
iPreviousSustain init p26
iNextSustain init p27

iPSweep init p28
iPreviousSweep init p29
iNextSweep init p30

iPShift init p31
iPreviousShift init p32
iNextShift init p33

iPLowPass init p34
iPreviousLowPass init p35
iNextLowPass init p36

iPHighPass init p37
iPreviousHighPass init p38
iNextHighPass init p39

iLength init abs ( p3 )
iFrequency init 2^( iPOctave + ( ( giKey + iPTone ) / iPScale ) )
iNextFrequency init 2^( iNextOctave + ( ( giKey + iNextTone ) / iNextScale ) )

; p1 init int ( p1 ) + rnd ( .999 )

if iPAttack > iLength/2 then

iPAttack init iLength/2

endif

iPRelease init iPAttack/4
iPDecay init iLength - iPAttack - iPRelease

aAmplitude linseg 0, iPAttack, 1, iPDecay, iPSustain

aRelease linseg 1, iLength - iPRelease, 1, iPRelease, 0

aAmplitude *= aRelease

iPSweep init iLength * iPSweep
iPBend init iLength - iPSweep

aFrequency expseg iFrequency * 2^( -( iPShift + iPTone - iPreviousTone ) / iPScale ), iPSweep, iFrequency, iPBend, iNextFrequency * 2^( -( iNextTone - iPTone ) / iPScale )

aLowPass = aFrequency * 2^iPLowPass
aHighPass = aFrequency / 2^iPHighPass

aNote = 0

a1 pluck k ( aAmplitude ), k ( aFrequency ), iFrequency, 0, 1

aNote += a1

a2 pluck k ( aAmplitude ), k ( aFrequency / 1 ), iFrequency, 0, 6

aNote += a2

aClip rspline 0, 1, 1/iLength, 2/iLength
aSkew rspline -1, 1, 1/iLength, 2/iLength

a3 squinewave aFrequency / 1, aClip, aSkew

aNote *= a3 * ( aAmplitude ) / 2^-1

a4 foscil k ( aAmplitude ), k ( aFrequency ), 1.5 + rnd ( .001 ), 1.5, .5 + k ( aClip * 3 ), giOudSine

;aNote += a4 / 2^2

a5 foscil k ( aAmplitude ), k ( aFrequency ), 1, 1.5, .5 + k ( aClip * 3 ), giOudSine

aNote += a5 / 2^-1

a6 foscil k ( aAmplitude ), k ( aFrequency ), 1.5, 2.5, .5 + k ( aClip * 3 ), giOudSine

aNote *= a6 / 2^-1

aWaveAmplitude poscil aAmplitude, aFrequency
aWaveIndex = ( aWaveAmplitude + 1 ) / 2
aWave tablei    aWaveIndex, giOudTransfer, 1

aNote *= aWave

tigoto skip

;aNote clip aNote, 1, 1

aNote butterlp aNote, aLowPass
aNote butterhp aNote, aHighPass

denorm aNote

aReverbLeft, aReverbRight freeverb aNote, aNote, .5, .5

aLeft = aNote + aReverbLeft
aRight = aNote + aReverbRight

skip:

chnmix aLeft / ( iPLeft + 1 ), "left"
chnmix aRight / ( iPRight + 1 ), "right"

endin

giHornTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

instr 2, Horn

iPLength init p4
iPreviousLength init p5
iNextLength init p6

iPLeft init p7
iPreviousLeft init p8
iNextLeft init p9

iPRight init p10
iPreviousRight init p11
iNextRight init p12

iPScale init p13
iPreviousScale init p14
iNextScale init p15

iPOctave init p16
iPreviousOctave init p17
iNextOctave init p18

iPTone init p19
iPreviousTone init p20
iNextTone init p21

iPAttack init p22
iPreviousAttack init p23
iNextAttack init p24

iPDecay init p25
iPreviousDecay init p26
iNextDecay init p27

iPSustain init p28
iPreviousSustain init p29
iNextSustain init p30

iPSweep init p31
iPreviousSweep init p32
iNextSweep init p33

iPBend init p34
iPreviousBend init p35
iNextBend init p36

iPShift init p37
iPreviousShift init p38
iNextShift init p39

iPLowPass init p40
iPreviousLowPass init p41
iNextLowPass init p42

iPHighPass init p43
iPreviousHighPass init p44
iNextHighPass init p45

iLength init abs ( p3 )
iFrequency init 2^( iPOctave + ( ( giKey + iPTone ) / iPScale ) )
iNextFrequency init 2^( iNextOctave + ( ( giKey + iNextTone ) / iNextScale ) )

iTied tival

iPAttack *= iLength
iPDecay *= iLength
iPRelease init iPAttack

if iPAttack + iPDecay + iPRelease > iLength/8 then

iPAttack init iLength/4
iPRelease init iPAttack
iPDecay init iLength - iPAttack - iPRelease

;iPDecay *= iXLength
;iPRelease *= iXLength

endif

if iTied == 0 then
; && p3 > 0 then

aAmplitude linsegr 0, iPAttack, 1, iPDecay, iPSustain, iPRelease, 0

endif

iSweep init iLength * iPSweep
iBend init iLength * iPBend

if iSweep + iBend >= iLength/2 then

iSweep init iLength / iLength/4
iBend init iLength/4

endif

aFrequency expseg iFrequency * 2^( -( iPShift + iPTone - iPreviousTone ) / iPScale ), iSweep, iFrequency, iLength - ( iSweep + iBend ), iFrequency, iBend, iNextFrequency * 2^( -( iNextShift + iNextTone - iPTone ) / iPScale )

aGain linseg 0, iPAttack, 1-iPSustain, iPDecay, 0

aLowPass = aFrequency * 2^k( aGain + iPLowPass )
aHighPass = aFrequency / 2^k( aGain + iPHighPass )

tigoto skip

aModulator poscil ( 1.5+aGain ) * aFrequency, aFrequency * 2

aNote poscil aAmplitude + aGain, aFrequency + aModulator

aNote *= aModulator / aFrequency

aClip rspline .5, .5, 1, 2/iLength
aSkew rspline -1, 0, 1, 2/iLength

aBody squinewave aFrequency, aClip, aSkew

aNote *= aBody

aWaveAmplitude poscil aAmplitude + aGain, aFrequency + aModulator
aWaveIndex = ( aWaveAmplitude + 1 ) / 2
aWave tablei    aWaveIndex, giHornTransfer, 1

aNote *= aWave

denorm aNote

aNote butterlp aNote, aLowPass
aNote butterhp aNote, aHighPass

denorm aNote

aReverbLeft, aReverbRight freeverb aNote, aNote, .5, .5

aLeft = aNote + aReverbLeft
aRight = aNote + aReverbRight

skip:

chnmix aLeft / ( iPLeft + 1 ), "left"
chnmix aRight / ( iPRight + 1 ), "right"

endin

giStrike ftgen 0, 0, 256, 1, "$band/prerequisites/marmstk1.wav", 0, 0, 0
giVibrato ftgen 0, 0, 128, 10, 1

instr 3, Dom

iPLength init p4
iPreviousLength init p5
iNextLength init p6

iPLeft init p7
iPreviousLeft init p8
iNextLeft init p9

iPRight init p10
iPreviousRight init p11
iNextRight init p12

iPScale init p13
iPreviousScale init p14
iNextScale init p15

iPOctave init p16
iPreviousOctave init p17
iNextOctave init p18

iPTone init p19
iPreviousTone init p20
iNextTone init p21

iPAttack init p22
iPreviousAttack init p23
iNextAttack init p24

iPDecay init p25
iPreviousDecay init p26
iNextDecay init p27

iPSustain init p28
iPreviousSustain init p29
iNextSustain init p30

iPRelease init p31
iPreviousRelease init p32
iNextRelease init p33

iPSweep init p34
iPreviousSweep init p35
iNextSweep init p36

iPShift init p37
iPreviousShift init p38
iNextShift init p39

iLength init abs ( p3 )
iFrequency init 2^( iPOctave + ( ( giKey + iPTone ) / iPScale ) )
iNextFrequency init 2^( iNextOctave + ( ( giKey + iNextTone ) / iNextScale ) )

p3 init iPAttack + iPDecay + iPRelease

aNote = 0

aAmplitude linseg 0, iPAttack, 1, iPDecay, iPSustain, iPRelease, 0

aFrequency linseg iFrequency * iPShift, iPSweep, iFrequency

aModulator poscil 4 * aAmplitude, iFrequency / 1

aSub = 0

aSub1 poscil aAmplitude, aFrequency * aModulator

aSub += aSub1

aSub2 poscil aAmplitude, aFrequency * aModulator * 2^-1

aSub += aSub2

aSub3 poscil aAmplitude, aFrequency * aModulator * 2^1

aSub += aSub3 / 4

aNote += aSub / 2

aAmplitude linseg 0, iPAttack, 1, iPDecay / 2^2, 0

aSnatch noise aAmplitude, 0
aSnatch butterlp aSnatch, aFrequency * 2^4

aGogobell gogobel 1, iFrequency, .5, .5, giStrike, 6.0, 0.3, giVibrato

aSnatch *= aGogobell * 2

aNote += aSnatch

aLeft = aNote
aRight = aNote

chnmix aLeft / ( iPLeft + 1 ), "left"
chnmix aRight / ( iPRight + 1 ), "right"

endin

giStrike ftgen 0, 0, 256, 1, "$band/prerequisites/marmstk1.wav", 0, 0, 0
giVibrato ftgen 0, 0, 128, 10, 1

instr 4, Tak

iPLength init p4
iPreviousLength init p5
iNextLength init p6

iPLeft init p7
iPreviousLeft init p8
iNextLeft init p9

iPRight init p10
iPreviousRight init p11
iNextRight init p12

iPScale init p13
iPreviousScale init p14
iNextScale init p15

iPOctave init p16
iPreviousOctave init p17
iNextOctave init p18

iPTone init p19
iPreviousTone init p20
iNextTone init p21

iPAttack init p22
iPreviousAttack init p23
iNextAttack init p24

iPDecay init p25
iPreviousDecay init p26
iNextDecay init p27

iPSustain init p28
iPreviousSustain init p29
iNextSustain init p30

iPRelease init p31
iPreviousRelease init p32
iNextRelease init p33

iPSweep init p34
iPreviousSweep init p35
iNextSweep init p36

iPShift init p37
iPreviousShift init p38
iNextShift init p39

iLength init abs ( p3 )
iFrequency init 2^( iPOctave + ( ( giKey + iPTone ) / iPScale ) )
iNextFrequency init 2^( iNextOctave + ( ( giKey + iNextTone ) / iNextScale ) )

p3 init iPAttack + iPDecay + iPRelease

aNote = 0

aAmplitude linseg 0, iPAttack, 1, iPDecay, iPSustain, iPRelease, 0

aFrequency linseg iFrequency * iPShift, iPSweep, iFrequency

aModulator poscil 4 * aAmplitude, iFrequency / 1

aSub = 0

aSub1 poscil aAmplitude, aFrequency * aModulator

aSub += aSub1

aSub2 poscil aAmplitude, aFrequency * aModulator * 2^-1

aSub += aSub2

aSub3 poscil aAmplitude, aFrequency * aModulator * 2^1

aSub += aSub3 / 4

aNote += aSub / 2

aAmplitude linseg 0, iPAttack, 1, iPDecay / 2^2, 0

aSnatch noise aAmplitude, 0
aSnatch butterlp aSnatch, aFrequency * 2^4

aGogobell gogobel 1, iFrequency, .5, .5, giStrike, 6.0, 0.3, giVibrato

aSnatch *= aGogobell * 2

aNote += aSnatch

aLeft = aNote
aRight = aNote

chnmix aLeft / ( iPLeft + 1 ), "left"
chnmix aRight / ( iPRight + 1 ), "right"

endin

</CsInstruments>

<CsScore>

t 0 90

v 4



i 2 0 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 0.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 0.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 0.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 0.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 0.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 1.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 2.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 3.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 4.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 5.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 6.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 7.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 8.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 9.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 10.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 11.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 12.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 13.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 14.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 15.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 16.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 17.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 18.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 19.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 20.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 21.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 22.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 23.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 24.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 25.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 26.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 27.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 28.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 29.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 30.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 31.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 32.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 33.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 34.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 35.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 36.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 37.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 38.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 39.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 40.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 41.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 42.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 43.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 44.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 45.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 46.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 47.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 48.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 49.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 50.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 51.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 52.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 53.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 54.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 55.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 56.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 57.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 58.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.125 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.25 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.375 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.5 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.625 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.75 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.8125 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.875 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43
i 2 59.9375 -0.0625 -0.0625 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 9 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43

i 3 0 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 0.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 1 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 1.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 2 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 2.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 3 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 3.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 4 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 4.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 5.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 6 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 6.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 7 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 7.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 8 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 8.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 9 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 9.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 10 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 10.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 11 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 11.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 12 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 12.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 13 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 13.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 14 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 14.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 15 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 15.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 16 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 16.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 17 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 17.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 18 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 18.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 19 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 19.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 20 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 20.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 21 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 21.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 22 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 22.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 23 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 23.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 24 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 24.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 25 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 25.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 26 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 26.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 27 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 27.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 28 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 28.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 29 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 29.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 30 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 30.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 31 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 31.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 32 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 32.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 33 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 33.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 34 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 34.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 35 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 35.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 36 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 36.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 37 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 37.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 38 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 38.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 39 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 39.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 40 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 40.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 41 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 41.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 42 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 42.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 43 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 43.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 44 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 44.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 45 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 45.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 46 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 46.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 47 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 47.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 48 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 48.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 49 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 49.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 50 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 50.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 51 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 51.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 52 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 52.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 53 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 53.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 54 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 54.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 55 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 55.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 56 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 56.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 57 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 57.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 58 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 58.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 59 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 59.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 60 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 60.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 61 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 61.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 62 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 62.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 63 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 63.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 64 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 64.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 65 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 65.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 66 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 66.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 67 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 67.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 68 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 68.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 69 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 69.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 70 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 70.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 71 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 71.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 72 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 72.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 73 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 73.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 74 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 74.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 75 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 75.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 76 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 76.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 77 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 77.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 78 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 78.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 79 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 79.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 80 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 80.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 81 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 81.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 82 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 82.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 83 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 83.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 84 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 84.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 85 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 85.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 86 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 86.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 87 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 87.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 88 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 88.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 89 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 89.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 90 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 90.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 91 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 91.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 92 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 92.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 93 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 93.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 94 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 94.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 95 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 95.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 96 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 96.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 97 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 97.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 98 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 98.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 99 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 99.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 100 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 100.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 101 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 101.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 102 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 102.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 103 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 103.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 104 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 104.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 105 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 105.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 106 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 106.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 107 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 107.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 108 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 108.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 109 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 109.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 110 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 110.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 111 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 111.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 112 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 112.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 113 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 113.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 114 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 114.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 115 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 115.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 116 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 116.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 117 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 117.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 118 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 118.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 119 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37
i 3 119.5 0.5 0.5 pp4 np4 0 pp7 np7 0 pp10 np10 16 pp13 np13 5 pp16 np16 0 pp19 np19 0.03125 pp22 np22 0.5 pp25 np25 0.125 pp28 np28 1 pp31 np31 0.03125 pp34 np34 16 pp37 np37

i 4 0.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 0.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 0.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 0.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 0.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 0.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 1.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 1.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 1.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 1.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 1.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 1.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 2.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 2.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 2.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 2.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 2.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 2.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 3.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 3.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 3.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 3.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 3.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 3.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 4.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 4.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 4.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 4.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 4.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 4.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 5.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 5.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 5.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 5.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 5.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 5.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 6.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 6.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 6.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 6.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 6.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 6.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 7.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 7.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 7.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 7.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 7.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 7.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 8.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 8.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 8.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 8.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 8.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 8.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 9.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 9.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 9.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 9.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 9.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 9.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 10.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 10.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 10.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 10.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 10.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 10.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 11.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 11.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 11.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 11.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 11.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 11.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 12.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 12.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 12.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 12.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 12.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 12.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 13.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 13.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 13.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 13.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 13.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 13.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 14.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 14.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 14.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 14.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 14.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 14.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 15.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 15.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 15.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 15.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 15.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 15.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 16.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 16.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 16.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 16.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 16.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 16.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 17.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 17.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 17.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 17.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 17.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 17.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 18.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 18.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 18.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 18.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 18.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 18.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 19.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 19.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 19.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 19.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 19.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 19.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 20.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 20.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 20.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 20.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 20.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 20.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 21.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 21.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 21.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 21.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 21.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 21.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 22.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 22.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 22.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 22.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 22.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 22.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 23.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 23.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 23.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 23.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 23.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 23.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 24.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 24.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 24.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 24.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 24.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 24.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 25.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 25.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 25.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 25.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 25.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 25.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 26.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 26.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 26.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 26.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 26.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 26.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 27.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 27.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 27.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 27.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 27.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 27.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 28.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 28.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 28.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 28.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 28.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 28.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 29.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 29.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 29.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 29.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 29.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 29.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 30.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 30.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 30.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 30.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 30.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 30.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 31.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 31.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 31.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 31.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 31.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 31.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 32.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 32.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 32.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 32.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 32.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 32.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 33.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 33.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 33.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 33.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 33.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 33.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 34.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 34.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 34.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 34.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 34.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 34.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 35.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 35.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 35.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 35.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 35.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 35.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 36.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 36.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 36.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 36.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 36.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 36.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 37.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 37.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 37.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 37.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 37.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 37.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 38.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 38.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 38.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 38.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 38.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 38.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 39.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 39.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 39.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 39.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 39.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 39.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 40.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 40.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 40.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 40.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 40.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 40.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 41.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 41.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 41.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 41.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 41.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 41.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 42.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 42.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 42.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 42.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 42.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 42.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 43.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 43.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 43.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 43.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 43.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 43.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 44.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 44.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 44.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 44.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 44.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 44.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 45.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 45.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 45.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 45.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 45.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 45.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 46.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 46.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 46.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 46.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 46.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 46.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 47.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 47.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 47.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 47.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 47.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 47.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 48.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 48.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 48.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 48.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 48.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 48.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 49.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 49.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 49.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 49.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 49.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 49.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 50.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 50.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 50.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 50.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 50.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 50.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 51.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 51.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 51.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 51.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 51.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 51.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 52.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 52.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 52.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 52.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 52.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 52.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 53.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 53.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 53.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 53.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 53.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 53.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 54.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 54.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 54.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 54.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 54.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 54.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 55.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 55.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 55.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 55.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 55.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 55.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 56.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 56.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 56.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 56.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 56.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 56.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 57.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 57.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 57.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 57.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 57.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 57.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 58.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 58.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 58.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 58.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 58.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 58.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 59.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 59.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 59.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 59.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 59.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 59.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 60.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 60.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 60.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 60.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 60.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 60.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 61.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 61.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 61.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 61.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 61.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 61.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 62.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 62.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 62.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 62.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 62.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 62.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 63.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 63.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 63.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 63.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 63.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 63.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 64.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 64.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 64.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 64.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 64.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 64.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 65.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 65.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 65.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 65.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 65.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 65.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 66.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 66.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 66.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 66.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 66.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 66.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 67.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 67.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 67.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 67.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 67.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 67.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 68.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 68.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 68.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 68.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 68.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 68.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 69.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 69.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 69.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 69.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 69.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 69.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 70.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 70.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 70.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 70.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 70.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 70.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 71.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 71.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 71.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 71.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 71.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 71.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 72.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 72.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 72.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 72.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 72.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 72.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 73.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 73.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 73.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 73.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 73.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 73.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 74.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 74.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 74.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 74.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 74.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 74.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 75.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 75.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 75.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 75.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 75.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 75.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 76.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 76.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 76.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 76.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 76.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 76.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 77.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 77.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 77.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 77.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 77.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 77.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 78.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 78.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 78.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 78.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 78.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 78.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 79.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 79.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 79.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 79.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 79.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 79.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 80.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 80.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 80.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 80.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 80.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 80.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 81.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 81.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 81.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 81.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 81.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 81.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 82.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 82.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 82.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 82.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 82.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 82.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 83.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 83.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 83.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 83.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 83.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 83.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 84.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 84.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 84.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 84.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 84.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 84.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 85.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 85.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 85.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 85.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 85.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 85.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 86.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 86.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 86.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 86.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 86.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 86.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 87.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 87.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 87.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 87.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 87.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 87.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 88.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 88.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 88.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 88.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 88.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 88.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 89.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 89.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 89.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 89.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 89.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 89.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 90.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 90.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 90.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 90.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 90.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 90.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 91.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 91.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 91.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 91.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 91.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 91.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 92.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 92.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 92.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 92.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 92.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 92.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 93.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 93.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 93.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 93.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 93.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 93.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 94.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 94.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 94.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 94.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 94.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 94.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 95.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 95.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 95.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 95.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 95.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 95.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 96.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 96.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 96.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 96.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 96.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 96.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 97.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 97.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 97.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 97.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 97.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 97.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 98.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 98.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 98.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 98.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 98.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 98.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 99.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 99.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 99.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 99.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 99.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 99.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 100.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 100.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 100.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 100.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 100.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 100.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 101.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 101.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 101.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 101.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 101.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 101.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 102.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 102.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 102.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 102.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 102.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 102.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 103.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 103.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 103.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 103.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 103.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 103.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 104.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 104.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 104.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 104.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 104.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 104.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 105.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 105.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 105.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 105.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 105.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 105.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 106.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 106.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 106.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 106.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 106.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 106.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 107.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 107.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 107.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 107.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 107.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 107.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 108.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 108.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 108.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 108.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 108.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 108.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 109.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 109.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 109.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 109.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 109.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 109.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 110.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 110.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 110.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 110.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 110.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 110.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 111.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 111.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 111.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 111.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 111.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 111.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 112.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 112.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 112.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 112.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 112.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 112.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 113.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 113.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 113.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 113.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 113.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 113.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 114.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 114.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 114.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 114.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 114.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 114.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 115.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 115.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 115.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 115.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 115.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 115.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 116.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 116.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 116.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 116.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 116.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 116.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 117.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 117.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 117.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 117.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 117.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 117.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 118.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 118.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 118.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 118.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 118.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 118.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 119.25 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 119.251953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 119.25390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4 119.75 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.001 119.751953125 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 7 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37
i 4.002 119.75390625 0.5 0.5 pp4 np4 4 pp7 np7 4 pp10 np10 16 pp13 np13 8 pp16 np16 10 pp19 np19 0.015625 pp22 np22 0.0625 pp25 np25 0.125 pp28 np28 0.125 pp31 np31 0.0078125 pp34 np34 4 pp37 np37

</CsScore>

</CsoundSynthesizer>