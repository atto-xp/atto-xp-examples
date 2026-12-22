#!/usr/bin/env node
/* Executable host CLI for the AttoXP counter protocol.
 * It is NOT an AttoLang compiler, UI renderer or native ABI client. */
import {realpathSync} from 'node:fs';
import {fileURLToPath,pathToFileURL} from 'node:url';
const LIM=1000000;
function reject(msg){throw new Error(msg);}
export function runCounter(tokens){
  if(!Array.isArray(tokens) || Object.getPrototypeOf(tokens)!==Array.prototype ||
     tokens.length===0 || tokens.length>256)
    reject('operation quota 1..256');
  // The exported API must not invoke an untrusted array getter or accept
  // sparse arrays; the CLI itself receives ordinary argv strings.
  const descriptors=Object.getOwnPropertyDescriptors(tokens);
  if(Object.keys(descriptors).length!==tokens.length+1)
    reject('noncanonical operation array');
  let state=0;
  for(let i=0;i<tokens.length;i++){
    const cell=descriptors[i];
    if(!cell || !Object.hasOwn(cell,'value'))
      reject('accessor or missing operation');
    const token=cell.value;
    if(typeof token!=='string' || token.length>32 ||
       !/^(add|set|reset):(-?(0|[1-9][0-9]*))$/.test(token))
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
function isEntrypoint(){
  if(!process.argv[1]) return false;
  try {
    return pathToFileURL(realpathSync(process.argv[1])).href ===
      pathToFileURL(realpathSync(fileURLToPath(import.meta.url))).href;
  } catch { return false; }
}
if(isEntrypoint()){
  try {
    const args=process.argv.slice(2);
    const asJson=args[0]==='--json';
    const tokens=asJson?args.slice(1):args;
    const result=runCounter(tokens);
    if(asJson){
      /* Fixed schema and field order for reproducible machine consumption. */
      process.stdout.write(JSON.stringify({schema:'attoxp.counter-result/1',
        state:result,operationCount:tokens.length})+'\n');
    }else{
      process.stdout.write(String(result)+'\n');
    }
  }catch(error){
    process.stderr.write('attoxp-counter: '+error.message+'\n');
    process.exitCode=2;
  }
}
