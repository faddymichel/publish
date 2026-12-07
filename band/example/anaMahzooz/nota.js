export default async Band => class Example extends Band {

title = 'theExampleBand';

tempo = 90;

async start () {

const kit = await this .kit ( 'oud', 'horn', 'dom', 'tak' );
const { oud, horn, dom, tak } = kit;

tak .time = 1/4;

horn .ornaments = { max: 2, min: 1 };
oud .ornaments = { max: 3, min: 1 };

horn .octave = 9;
oud .octave = 8;

for ( let repeat = 0; repeat < 30; repeat++ ) {

[ 'horn' ] .forEach ( instrument => kit [ instrument ] .play (

{ tone: 0, length: -1/4 },
{ tone: 3, length: -2/4 }, { length: -1/4 },
{ tone: 8, length: -1/4 },
{ tone: 9 },
{ tone: 4 },
{ length: -1/8 },
{ tone: 3 }

) );

for ( let division = 0; division < 8; division++ ) {

dom .play ( { length: 1/2 } );
tak .play ( { length: 1/2 } );

}

}

};

};
