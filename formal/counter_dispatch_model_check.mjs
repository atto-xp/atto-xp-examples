// Finite host-source refinement, not a compiler-backed AttoLang guest proof.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {reduce,canDispatch} from '../lib/counter_reference.mjs';
const source=readFileSync(new URL('../lib/counter_reference.mjs',import.meta.url),'utf8');
const starts=[-1000001,-1000000,-999999,-1,0,1,999999,1000000,
  1000001,Number.MAX_SAFE_INTEGER,1.5,Number.NaN];
const actions=[1,2,3,4];
function independentReduce(value,action) {
  if(!Number.isSafeInteger(value)||value < -1000000||value>1000000)
    return {ok:false,error:'count outside bounded state'};
  if(action===1)return value===1000000?
    {ok:false,error:'counter upper bound'}:{ok:true,value:value+1};
  if(action===2)return value===-1000000?
    {ok:false,error:'counter lower bound'}:{ok:true,value:value-1};
  if(action===3)return {ok:true,value:0};
  return {ok:false,error:'unknown action'};
}
function independentDispatch(alive,current,pending,quota) {
  return alive===true&&current===true&&
    Number.isSafeInteger(pending)&&Number.isSafeInteger(quota)&&
    pending>=0&&quota>0&&pending<quota;
}
function run(R,D,depth=4) {
  let examined=0;
  for(const start of starts) {
    const testPath=path=>{
      let real=start,reference=start;
      for(const action of path) {
        const observed=R(real,action);
        const expected=independentReduce(reference,action);
        assert.deepEqual(observed,expected,'MODEL_MISMATCH reducer '+start+'/'+path);
        if(observed.ok)real=observed.value;
        if(expected.ok)reference=expected.value;
        assert.equal(real,reference,'MODEL_MISMATCH state');
      }
      examined++;
      if(path.length===depth)return;
      for(const action of actions)testPath([...path,action]);
    };
    testPath([]);
  }
  for(const alive of [false,true,0,1])
  for(const generation of [false,true,0,1])
  for(const pending of [-1,0,1,2,3,NaN,1.5])
  for(const quota of [-1,0,1,2,3,NaN,1.5]) {
    assert.equal(D(alive,generation,pending,quota),
      independentDispatch(alive,generation,pending,quota),
      'MODEL_MISMATCH dispatch '+[alive,generation,pending,quota]);
    examined++;
  }
  return examined;
}
const checks=run(reduce,canDispatch);
assert.ok(checks>4800,'finite-state exercise incomplete');
async function killed(name,oldText,newText) {
  assert.equal(source.split(oldText).length,2,'reviewed source guard drift '+name);
  const mutated=source.replace(oldText,newText);
  const {reduce:R,canDispatch:D}=await import('data:text/javascript;base64,'+
    Buffer.from(mutated).toString('base64'));
  let detected=false;
  try{run(R,D,1);}
  catch(error) {
    if(error instanceof assert.AssertionError &&
       error.message.includes('MODEL_MISMATCH'))detected=true;
    else throw error;
  }
  assert.ok(detected,'ESCAPED_MUTANT '+name);
}
await killed('upper-bound-wrap','current===1000000 ?','false ?');
await killed('closed-scene-dispatch','sceneAlive===true &&','true &&');
await killed('queue-capacity-off-by-one','pending<quota;','pending<=quota;');
console.log(JSON.stringify({classification:'HOST_REFERENCE_FINITE_REFINEMENT',
  checks,productionMutantsKilled:3,
  llvmIrProbe:'SEPARATE_CI',attoSourceGuest:'NOT_EXECUTED'}));
