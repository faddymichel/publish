import Instrument from '@shfaddy/band/instrument';

export default class Horn extends Instrument {

octave = 8;

#distance = 2;

left = this .#distance;
right = this .#distance;

attack = 2**-5;
decay = 2**-0;
sustain = 1-2**-4;

sweep = 2**-5;
bend = 2**-3;
shift = 8;

lowPass = 2;
highPass = 1;

get header () { return `

giHornTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

` .trim () };


get body () { return `

iTied tival

iPAttack *= iLength
iPDecay *= iLength
iPRelease init iPAttack

if iPAttack + iPDecay + iPRelease > iLength then

iXLength init iLength / ( iPAttack + iPDecay + iPRelease )

iPAttack *= iXLength
iPDecay *= iXLength
iPRelease *= iXLength

endif

if iTied == 0 then
; && p3 > 0 then

aAmplitude linsegr 0, iPAttack, 1, iPDecay, iPSustain, iPRelease, 0

endif

iSweep init iLength * iPSweep
iBend init iLength * iPBend

if iSweep + iBend >= iLength then

iXLength init iSweep + iBend

iSweep *= iLength / iXLength
iBend *= iLength / iXLength

endif

aFrequency expseg iFrequency * 2^( -( iPShift + iPTone - iPreviousTone ) / iPScale ), iSweep, iFrequency, iLength - ( iSweep + iBend ), iFrequency, iBend, iNextFrequency * 2^( -iPShift / iPScale )

aGain linseg 0, iPAttack, 1-iPSustain, iPDecay, 0

;aGain pluck kGain, k ( aFrequency ), iFrequency, 0, 6

aLowPass = iFrequency * 2^k( aGain + iPLowPass )
aHighPass = iFrequency / 2^k( aGain + iPHighPass )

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

aNote butterlp aNote, aLowPass
aNote butterhp aNote, aHighPass

aLeft = aNote
aRight = aNote

skip:

` .trim () };

};
