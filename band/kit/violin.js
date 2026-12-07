import Instrument from '@shfaddy/band/instrument';

export default class Violin extends Instrument {

octave = 8;

#distance = 3;

left = this .#distance;
right = this .#distance;

attack = 2**-3;
decay = 2**-5;
sustain = 2**0;

sweep = 2**-5;
shift = 0;

lowPass = 2;

get body () { return `

iPRelease init iPAttack

aAmplitude linsegr 0, iPAttack, 1, iPDecay, iPSustain, iPRelease, 0

aModulator poscil aAmplitude * 2, iFrequency * 1.5

aFrequency linsegr iFrequency * 2^( ( iPShift + iPTone - iPreviousTone ) / iPScale ), iPSweep, iFrequency, iPSweep, iFrequency * 2^( ( iNextTone - iPTone - iPShift ) / iPScale )

aPluck pluck k ( aAmplitude ), k ( aFrequency ), iFrequency, 0, 2, 4 + p3

aNote poscil aAmplitude, aFrequency * aModulator

aNote *= aAmplitude * aPluck * aModulator

aNote clip aNote, 1, 0dbfs

aNote butterlp aNote, aAmplitude * aFrequency * 2^iPLowPass

aLeft = aNote
aRight = aNote

` .trim () };

};
