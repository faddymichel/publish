export default class App {

constructor ( manifest, details = {} ) {

Object .defineProperty ( this .manifest = manifest, 'shell', {

value: this .shell = Object .defineProperty ( this .constructor .main .bind ( this ), 'name', {

value: 'shell',
configurable: true

} )

} );

this .cache = new Map;
this .details = details;

if ( ! ( manifest .memory instanceof this .constructor .Memory ) )
Object .defineProperty ( manifest, 'memory', { value: new this .constructor .Memory } );

if ( details .owner instanceof this .constructor )
Object .defineProperty ( manifest, 'owner', { value: ( this .owner = details .owner ) .shell } );

if ( typeof details ?.environment === 'object' )
this .environment = details .environment;

else if ( this .owner instanceof this .constructor && typeof this .owner .environment === 'object' )
this .environment = this .owner .environment;

}; // this .constructor

async start () {

if ( typeof this .manifest ?.$_setup !== 'undefined' )
await this .shell ( Symbol .for ( 'setup' ) );

if ( this .environment [ Symbol .for ( 'started' ) ] === undefined && typeof this .environment .$_start !== 'undefined' )
( this .environment [ Symbol .for ( 'started' ) ] = true ) && await this .shell ( Symbol .for ( 'start' ) );

return this .shell;

}; // this .start

static Process = class Process { argv = [] }; // this .constructor .Process

static Memory = class Memory extends Map {

set ( key, value ) {

switch ( typeof value ) {

case 'boolean': case 'number': case 'string':
return super .set ( key, value );

default:
throw TypeError ( `App memory could not record a value whose type is ${ typeof value }. Only booleans, numbers and strings can be recorded.` );

};

};

};

static async main ( ... argv ) {

let process = argv [ 0 ] instanceof this .constructor .Process ? Object .create ( argv .shift () ) : new this .constructor .Process;

process .shell = this .shell;
process .argv = argv;
process .handle = this .constructor .handle ( process .service = argv .shift () );

if ( this ?.owner ?.shell )
process .owner = this .owner .shell;

if ( ( typeof process .service === 'symbol' || this .manifest .priority !== true ) && this .environment ?.[ process .handle ] )
process .provider = await ( process .scope = this .environment ) [ process .handle ];

else
process .provider = await ( process .scope = this .manifest ) [ process .handle ];

if ( process .provider === undefined ) {

if ( process .service !== undefined )
process .argv .unshift ( process .service );

if ( typeof process .scope .$_main !== 'undefined' )
return await process .shell ( process, Symbol .for ( 'main' ), ... process .argv );

else if ( process .service === undefined )
return;

else
throw ReferenceError ( "Unknown service: " + process .service .toString () );

}

await this [ typeof process .provider ] ( process );

return process .output;

}; // this .constructor .main

get boolean () { return this .primitive };
get number () { return this .primitive };
get string () { return this .primitive };

primitive ( process ) { process .output = process .provider };

async object ( process ) {

if ( ! this .cache .has ( process .provider ) ) {

const subshell = new this .constructor ( process .provider, Object .assign ( Object .create ( this .details || {} ), { process, owner: this } ) );

this .cache .set ( process .provider, subshell );

await subshell .start ();

}

process .output = await this .cache .get ( process .provider ) .shell ( process, ... process .argv );

};

async function ( process ) {

if ( process .provider === process .provider ?.prototype ?.constructor ) {

if ( ! process .argv .length )
throw ReferenceError ( `service for the new ${ process .provider .name } App is missing` );

process .handle = this .constructor .handle ( process .service = process .argv .shift () );

if ( process .scope [ process .handle ] !== undefined )
throw ReferenceError ( `Service ${ process .service } already exists` );

process .scope [ process .handle ] = new process .provider ( process .environment !== undefined ? process .environment : this .environment );

process .output = await this .shell ( process, process .service, ... process .argv );

}

else
process .output = await process .provider .call ( process .scope, process, ... process .argv );

};

static handle ( service ) {

switch ( typeof service ) {

case 'string':
return '$' + service;

case 'symbol':

service = Symbol .keyFor ( service );

if ( typeof service === 'string' && service .length )
return '$_' + service;

default:
throw TypeError ();

}

}; // this .constructor .handle

};
