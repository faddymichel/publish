import Instrument from '@shfaddy/band/instrument';

export default class Lead extends Instrument {

octave = 8;

#distance = 2;

left = this .#distance;
right = this .#distance;

attack = 2**-2;
decay = 2**-2;
sustain = 2**-11;

sweep = 2**-3;
bend = 2**-3;
shift = 2;

lowPass = 2;
highPass = 1;

get header () { return `

giLeadTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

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

aFrequency expseg iFrequency * 2^( -( iPShift + iPTone - iPreviousTone ) / iPScale ), iSweep, iFrequency, iBend, iNextFrequency * 2^( -( iNextShift + iNextTone - iPTone ) / iPScale )

else

aFrequency expseg iFrequency * 2^( -( iPShift + iPTone - iPreviousTone ) / iPScale ), iSweep, iFrequency, iLength - ( iSweep + iBend ), iFrequency, iBend, iNextFrequency * 2^( -( iNextShift + iNextTone - iPTone ) / iPScale )

endif

aGain linseg 0, iPAttack, 1-iPSustain, iPDecay, 1-iPSustain, iLength - iPAttack - iPDecay - iPRelease, 1-iPSustain, iPRelease, 0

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
aWave tablei    aWaveIndex, giLeadTransfer, 1

aNote *= aWave

aNote butterlp aNote, aLowPass
aNote butterhp aNote, aHighPass

aLeft = aNote
aRight = aNote

skip:

` .trim () };

};
