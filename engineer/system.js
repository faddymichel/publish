import { mkdir as make, readFile as read, writeFile as write, appendFile as append } from 'node:fs/promises';
import { exec as execCallback, spawn, spawnSync } from 'node:child_process';
import { promisify } from 'node:util';

const exec = promisify ( execCallback );

export default class System {

async $_start ( { app } ) {

return app ( ... process .argv .slice ( 2 ) );

};

$_execute ( _, ... argv ) {

return exec ( argv .join ( ' ' ) );

};

$_edit ( _, ... argv ) {

return new Promise (

resolve => spawn ( 'nano', argv, { stdio: _ .stdio || 'inherit' } )
.on ( 'exit', code => resolve ( code ) )

);

};

$_make ( _, directory = '.shfaddy.engineer' ) {

return make ( directory, { recursive: true } );

};

async $_read ( _, ... argv ) {

const files = Promise .all ( argv .map (

async file => ( { file, text: await read ( file, 'utf8' ) } )

) );

return argv .length === 1 ? ( await files ) .pop () : files;

};

$_write ( { app }, ... argv ) {

return Promise .all ( argv .map (

( { file, text } ) => write ( file, text, 'utf8' )

) );

};

$_append ( { app }, ... argv ) {

return Promise .all ( argv .map (

( { file, text } ) => append ( file, text, 'utf8' )

) );

};

$_git () {

try {

return spawnSync ( 'git', [ 'rev-parse', '--is-inside-work-tree' ], {

cwd: process .cwd (),
stdio: 'ignore'

} ) .status === 0;

} catch {

return false;

}

};

};
