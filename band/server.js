#!/usr/bin/env node

import Band from '@shfaddy/band';
import { resolve } from 'node:path';
import { writeFile } from 'node:fs/promises';
import { spawn } from 'node:child_process';

try {

const argv = process .argv .slice ( 2 );

if ( ! argv .length )
argv .push ( 'nota.js' );

const path = { nota: resolve ( process .cwd (), argv .shift () ) };
const performance = await import ( path .nota )
.then ( ( { default: nota } ) => nota ( Band ) )
.then ( Performance => new Performance );

await performance .start ();

path .document = resolve ( process .cwd (), performance .title + '.csd' )

await writeFile ( path .document, performance .document, 'utf8' );

spawn ( 'csound', [ path .document ], { stdio: 'ignore' } );

} catch ( error ) {

console .error ( "Shaikh Faddy's Band has failed!" );
console .error ( error );

}
