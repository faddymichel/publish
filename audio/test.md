try {

return spawnSync ( 'git', [ 'rev-parse', '--is-inside-work-tree' ], {

cwd: process .cwd (),
stdio: 'ignore'

} ) .status === 0;

} catch {

return false;

}
