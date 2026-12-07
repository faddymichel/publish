import Anthropic from '@anthropic-ai/sdk';
import { GoogleGenAI } from '@google/genai';
import OpenAI from 'openai';
import systemInstruction from './instruction.js';

const $ = Symbol .for;
const system = systemInstruction;
const instructions = systemInstruction;

export default class Manifest {

async $_setup ( { app } ) {

return app ( $ ( 'make' ), this .directory = '.shfaddy.engineer' );

// await app ( $ ( 'execute' ), "git init" );

};

async $_main ( process, ... argv ) {

if ( ! argv .length )
throw "Usage: shfaddy.engineer < ... FILEs >";

const { app } = process;

await app ( $ ( 'edit' ), ... argv );

const input = await app ( $ ( 'read' ), ... argv );
const output = { text: await this .gemini ( JSON .stringify ( input ) ) };

app ( $ ( 'write' ), { file: `${ this .directory }/edition.${ Date .now () }.json`, text: output .text } );

await app ( process, $ ( 'write' ), ... ( output .files = JSON .parse ( output .text ) ) instanceof Array ? output .files : [ output .files ] );

};

#claude = new Anthropic ( { apiKey: process .env [ 'ANTHROPIC_API_KEY' ] } );

claude ( content ) {

return this .#claude .messages .create({

max_tokens: 1024,
system,
messages: [ {

role: 'user',
content

} ],
model: "claude-opus-5"

} ) .then ( ( { content } ) => {

const text = [];

for ( const block of content )
if ( block .type === 'text' )
text .push ( block .text );

return text .join ( '\n' );

} );

};

#gemini = new GoogleGenAI ( {} );

gemini ( contents ) {

return this .#gemini .models .generateContent ( {

model: 'gemini-3-flash-preview',
config: { systemInstruction },
contents

} ) .then ( ( { text } ) => text );

};

#openAI = new OpenAI;

openAI ( input ) {

return this .#openAI .responses .create ( {

model: 'gpt-5.2',
instructions,
input

} ) .then ( ( { output_text } ) => output_text );

};

};
