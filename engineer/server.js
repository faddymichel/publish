#!/usr/bin/env node

import Manifest from '@shfaddy/engineer/manifest';
import System from '@shfaddy/engineer/system';

export default await new class Server {

constructor ( manifest = new Manifest, details = { system: new System } ) {

Object .defineProperty ( this .manifest = manifest, 'app', {

value: this .app = Object .defineProperty ( this .constructor .main .bind ( this ), 'name', {

value: 'app',
configurable: true

} )

} );

this .cache = new Map;
this .details = details;

if ( ! ( manifest .domain instanceof this .constructor .Domain ) )
Object .defineProperty ( manifest, 'domain', { value: new Set } );

if ( ! ( manifest .memory instanceof this .constructor .Memory ) )
Object .defineProperty ( manifest, 'memory', { value: new this .constructor .Memory } );

if ( details .process ?.service )
manifest .domain .add ( details .process .service );

if ( details .owner instanceof this .constructor )
Object .defineProperty ( manifest, 'owner', { value: ( this .owner = details .owner ) .app } );

if ( typeof details ?.system === 'object' )
this .system = details .system;

else if ( this .owner instanceof this .constructor && typeof this .owner .system === 'object' )
this .system = this .owner .system;

}; // this .constructor

async start () {

if ( typeof this .manifest ?.$_setup !== 'undefined' )
await this .app ( Symbol .for ( 'setup' ) );

if ( this .system [ Symbol .for ( 'started' ) ] === undefined && typeof this .system .$_start !== 'undefined' )
( this .system [ Symbol .for ( 'started' ) ] = true ) && await this .app ( Symbol .for ( 'start' ) );

return this .app;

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

static Domain = class Domain extends Set {};

static async main ( ... argv ) {

let process = argv [ 0 ] instanceof this .constructor .Process ? Object .create ( argv .shift () ) : new this .constructor .Process;

process .app = this .app;
process .argv = argv;
process .handle = this .constructor .handle ( process .service = argv .shift () );

if ( this ?.owner ?.app )
process .owner = this .owner .app;

if ( ( typeof process .service === 'symbol' || this .manifest .priority !== true ) && this .system [ process .handle ] )
process .provider = await ( process .scope = this .system ) [ process .handle ];

else
process .provider = await ( process .scope = this .manifest ) [ process .handle ];

if ( process .provider === undefined ) {

if ( process .service !== undefined )
process .argv .unshift ( process .service );

if ( typeof process .scope .$_main !== 'undefined' )
return await process .app ( process, Symbol .for ( 'main' ), ... process .argv );

else if ( process .service === undefined )
return;

else
throw ReferenceError ( "Unknown service: " + process .service .toString () );

}

try {

await this [ typeof process .provider ] ( process );

} catch ( error ) {

throw error;

}

return process .output;

}; // this .constructor .main

get boolean () { return this .primitive };
get number () { return this .primitive };
get string () { return this .primitive };

primitive ( process ) {

process .output = process .provider;

};

async object ( process ) {

if ( ! this .cache .has ( process .provider ) ) {

const subapp = new this .constructor ( process .provider, Object .assign ( Object .create ( this .details || {} ), {

process,
owner: this

} ) );

this .cache .set ( process .provider, subapp );

await subapp .start ();

}

process .output = await this .cache .get ( process .provider ) .app ( process, ... process .argv );

};

async function ( process ) {

if ( process .provider === process .provider ?.prototype ?.constructor ) {

if ( ! process .argv .length )
throw ReferenceError ( `service for the new ${ process .provider .name } App is missing` );

process .handle = this .constructor .handle ( process .service = process .argv .shift () );

if ( process .scope [ process .handle ] !== undefined )
throw ReferenceError ( `Service ${ process .service } already exists` );

process .scope [ process .handle ] = new process .provider ( process .system !== undefined ? process .system : this .system );

process .output = await this .app ( process, process .service, ... process .argv );

}

else
process .output = await process .provider .call ( process .scope, process, ... process .argv );

};

static handle ( service ) {

return typeof service === 'symbol' ? '$_' + Symbol .keyFor ( service ) : '$' + service;

}; // this .constructor .handle

} ()
.start ()
.catch ( error => console .error ( error ) );
