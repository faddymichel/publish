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

giHornTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

instr 1, Horn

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

iPOrnaments init p46
iPreviousOrnaments init p47
iNextOrnaments init p48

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

instr 2, Dom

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

instr 3, Tak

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

i 1 0 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 0.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 0.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 1 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 1.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 1.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 1.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 1.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 2 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 2.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 2.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 3 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 3.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 3.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 3.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 3.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 4 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 4.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 4.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 5.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 5.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 5.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 5.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 6 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 6.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 6.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 7 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 7.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 7.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 7.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 7.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 8 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 8.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 8.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 9 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 9.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 9.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 9.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 9.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 10 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 10.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 10.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 11 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 11.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 11.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 11.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 11.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 12 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 12.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 12.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 13 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 13.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 13.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 13.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 13.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 14 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 14.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 14.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 15 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 15.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 15.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 15.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 15.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 16 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 16.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 16.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 17 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 17.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 17.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 17.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 17.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 18 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 18.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 18.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 19 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 19.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 19.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 19.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 19.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 20 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 20.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 20.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 21 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 21.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 21.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 21.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 21.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 22 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 22.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 22.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 23 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 23.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 23.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 23.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 23.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 24 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 24.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 24.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 25.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 25.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 25.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 25.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 26 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 26.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 26.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 27 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 27.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 27.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 27.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 27.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 28 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 28.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 28.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 29 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 29.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 29.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 29.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 29.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 30 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 30.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 30.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 31 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 31.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 31.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 31.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 31.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 32 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 32.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 32.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 33 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 33.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 33.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 33.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 33.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 34 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 34.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 34.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 35 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 35.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 35.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 35.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 35.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 36 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 36.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 36.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 37 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 37.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 37.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 37.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 37.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 38 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 38.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 38.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 39 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 39.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 39.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 39.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 39.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 40 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 40.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 40.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 41 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 41.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 41.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 41.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 41.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 42 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 42.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 42.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 43 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 43.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 43.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 43.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 43.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 44 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 44.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 44.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 45 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 45.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 45.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 45.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 45.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 46 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 46.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 46.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 47 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 47.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 47.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 47.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 47.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 48 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 48.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 48.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 49 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 49.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 49.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 49.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 49.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 50 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 50.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 50.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 51 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 51.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 51.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 51.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 51.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 52 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 52.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 52.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 53 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 53.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 53.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 53.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 53.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 54 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 54.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 54.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 55 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 55.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 55.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 55.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 55.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 56 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 56.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 56.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 57 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 57.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 57.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 57.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 57.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 58 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 0 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 58.25 -0.5 -0.5 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 58.75 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 59 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 8 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 59.25 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 9 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 59.5 -0.25 -0.25 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 59.75 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 4 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46
i 1 59.875 -0.125 -0.125 pp4 np4 1 pp7 np7 1 pp10 np10 16 pp13 np13 8 pp16 np16 3 pp19 np19 0.25 pp22 np22 0.25 pp25 np25 0.99609375 pp28 np28 0.125 pp31 np31 0.125 pp34 np34 1 pp37 np37 2 pp40 np40 1 pp43 np43 2 pp46 np46





</CsScore>

</CsoundSynthesizer>