export default class Instrument {

constructor ( band ) { this .band = band };

static number = 0;

number = ++Instrument .number;
time = 0;
length = 1/4;
left = 0;
right = 0;
scale = 16;
octave = 8;
tone = 0;

get parameters () {

const { number, time, ... parameters } = this;

return new Map ( Object .entries ( parameters )
.filter ( ( [ _, value ] ) => typeof value === 'number' || typeof value === 'string' ) );

};

get variables () {

return [ ... this .parameters ] .map ( ( [ parameter, value ], index ) => {

const type = typeof value === 'number' ? 'i' : 'S';
const name = parameter [ 0 ] .toUpperCase () + parameter .slice ( 1 );
const number = 4 + index * 3;

return [

`${ type }P${ name } init p${ number }`,
`${ type }Previous${ name } init p${ number + 1 }`,
`${ type }Next${ name } init p${ number + 2 }`

] .join ( '\n' );

} ) .join ( '\n\n' );

};

get document () {

const document = [];

if ( this .header )
document .push ( this .header .trim () );

document .push ( `instr ${ parseInt ( this .number ) }, ${ this .constructor .name }` );

document .push ( this .variables .trim () );

document .push ( `

iLength init abs ( p3 )
iFrequency init 2^( iPOctave + ( ( giKey + iPTone ) / iPScale ) )
iNextFrequency init 2^( iNextOctave + ( ( giKey + iNextTone ) / iNextScale ) )

` .trim () );

if ( this .body )
document .push ( this .body .trim () );

document .push ( `

chnmix aLeft / ( iPLeft + 1 ), "left"
chnmix aRight / ( iPRight + 1 ), "right"

` .trim () );

document .push ( 'endin' );

return document .join ( '\n\n' );

};

#score = [];

get score () { return this .#score .join ( '\n' ) };

play ( note, ... notes ) {

if ( note === undefined )
return this;

if ( typeof note === 'number' || note instanceof Array )
note = { tone: note };

if ( typeof note !== 'object' )
throw TypeError ( "A `note` may only be an object or number" );

if ( this .ornaments ?.max > 0 && note [ Symbol .for ( 'ornaments' ) ] === undefined ) {

const ornaments = note [ Symbol .for ( 'ornaments' ) ] = {};
const length = note .length || this .length;
const min = this .ornaments .min || 0;
const level = this .ornaments .max - min;

ornaments .count = 2**parseInt ( ( min || 0 ) + Math .random () * level );
ornaments .length = -Math .abs ( length / ornaments .count );

for ( let ornament = 1; ornament < ornaments .count; ornament++ )
notes .unshift ( Object .assign ( {}, note ) );

if ( length > 0 ) {

ornaments .length = Math .abs ( ornaments .length );

}

}

if ( typeof note .time === 'string' ) {

const { clock } = this .band;

if ( ! clock .has ( note .time ) )
clock .set ( note .time, this .time );

this .time = clock .get ( note .time );

}

Object .assign ( this, note );

const { time, length, tone } = this;
const chord = [ tone, ... this [ Symbol .for ( 'chord' ) ] instanceof Array ? this [ Symbol .for ( 'chord' ) ] .map (

pitch => tone + pitch

) : [] ];

this .length = note [ Symbol .for ( 'ornaments' ) ] ? note [ Symbol .for ( 'ornaments' ) ] .length : this .length;

chord .forEach ( ( tone, index ) => {

this .time = time + index * ( ( this [ Symbol .for ( 'chord/rhythm' ) ] || 0 ) );
this .tone = tone;
this .number = parseInt ( this .number ) + index / 1000;

this .#score .push ( [

'i', this .number, this .time, this .length,
... [ ... this .parameters .values () ] .map ( ( value, index ) => {

const number = 4 + index * 3;

return [

typeof value === 'number' ? value : `"${ value }"`,
`pp${ number }`,
`np${ number }`

] .join ( ' ' );

} )

] .join ( ' ' ) );

} );

this .time = time + Math .abs ( this .length );
this .length = length;
this .tone = tone;

return this .play ( ... notes );

};

};
