export default async Band => class Example extends Band {

title = 'theExampleBand';

tempo = 90;

async start () {

const { horn, dom, tak } = await this .kit ( 'horn', 'dom', 'tak' );

//dom .time = ( horn .attack + horn .decay ) - ( dom .attack + dom .decay );
tak .time = 1/4;

horn .ornaments = 2;

for ( let repeat = 0; repeat < 30; repeat++ ) {

horn .play (

{ tone: 0, length: -1/4 },
{ tone: 3, length: -2/4 }, { length: -1/4 },
{ tone: 8, length: -1/4 },
{ tone: 9 },
{ tone: 4 },
{ length: -1/8 },
{ tone: 3 }

);

/*
for ( let division = 0; division < 8; division++ ) {

dom .play ( { length: 1/2 } );

}
*/

}

};

};
