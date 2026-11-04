#!/usr/bin/env node
/* Executable host CLI for the AttoXP counter protocol.
 * It is NOT an AttoLang compiler, UI renderer or native ABI client. */
const LIM=1000000;
function reject(msg){throw new Error(msg);}
export function runCounter(tokens){
  if(!Array.isArray(tokens) || tokens.length===0 || tokens.length>256)
    reject('operation quota 1..256');
  let state=0;
  for(const token of tokens){
    if(typeof token!=='string' || !/^(add|set|reset):(-?(0|[1-9][0-9]*))$/.test(token))
      reject('invalid operation syntax');
    const [verb,raw]=token.split(':');
    const number=Number(raw);
    if(!Number.isSafeInteger(number) || number < -LIM || number > LIM)
      reject('operand out of range');
    if(verb==='reset' && number!==0) reject('reset must use zero');
    const next=verb==='add'?state+number:verb==='set'?number:0;
    if(next<-LIM || next>LIM)reject('counter bounds');
    state=next;
  }
  return state;
}
if(process.argv[1] && import.meta.url===new URL('file://'+process.argv[1]).href){
  try {
    const result=runCounter(process.argv.slice(2));
    process.stdout.write(String(result)+'\n');
  }catch(error){
    process.stderr.write('attoxp-counter: '+error.message+'\n');
    process.exitCode=2;
  }
}
