import Instrument from '@shfaddy/band/instrument';

export default class Oud extends Instrument {

octave = 8;

#distance = 5;

left = this .#distance;
right = this .#distance;

attack = 2**-6;
sustain = 1-2**-4;

sweep = 2**-4;
shift = 16;

lowPass = 2;
highPass = 0;

get header () { return `

giOudSine ftgen 0, 0, 16384, 10, 1
giOudTransfer ftgen 0, 0, 4097, -7, -0.5, 1024, -0.5, 2048, 0.5, 1024, 0.5

` .trim () };

get body () { return `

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

` .trim () };

};
