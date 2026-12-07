import { parse } from 'node:path';

export default class Band {

constructor ( details = {} ) { Object .assign ( this, details ) };

options = '-o dac';
rate = { sample: 48000, control: 64 };
key = 0;

#title;

get title () {

return this .#title || this .constructor .name;

};

set title ( value ) { this .#title = value };

#kit = new Map;

async kit ( instrument, ... instruments ) {

if ( instrument === undefined )
return {};

if ( ! this .#kit .has ( instrument ) )
this .#kit .set ( instrument, new ( await import ( '@shfaddy/band/' + instrument ) ) .default ( this ) );

return {

[ instrument ]: this .#kit .get ( instrument ),
... await this .kit ( ... instruments )

};

};

get document () {

return `<CsoundSynthesizer>

<CsOptions>

${ this .options }

</CsOptions>

<CsInstruments>

sr = ${ this .rate .sample }
ksmps = ${ this .rate .control }
nchnls = 2
0dbfs = 1

giKey init ${ this .key }

#define band #${ parse ( new URL ( import .meta .url ) .pathname ) .dir }#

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

${ [ ... this .#kit .values () ] .map (

instrument => instrument .document

) .join ( '\n\n' ) }

</CsInstruments>

<CsScore>

t 0 ${ this .tempo }

v 4

${ [ ... this .#kit .values () ] .map (

instrument => instrument .score

) .join ( '\n\n' ) }

</CsScore>

</CsoundSynthesizer>`;

};

};
