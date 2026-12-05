import test from 'node:test';
import assert from 'node:assert/strict';
import {reduce,reduceBatch,canDispatch} from '../lib/counter_reference.mjs';
import {readFileSync} from 'node:fs';
test('headless fixture is a return value, not a native UI claim',()=>{
  const fixture=JSON.parse(readFileSync(new URL('../fixtures/counter-42.json',import.meta.url),'utf8'));
  assert.equal(fixture.expectedReturn,42);
  assert.equal(fixture.nativeUIImplemented,false);
  assert.equal(fixture.compilerGuestExecuted,false);
});
test('pure counter reference handles forward, reverse, reset and bounds',()=>{
  assert.deepEqual(reduce(41,1),{ok:true,value:42});
  assert.deepEqual(reduce(42,2),{ok:true,value:41});
  assert.deepEqual(reduce(42,3),{ok:true,value:0});
  assert.equal(reduce(1000000,1).ok,false);
  assert.equal(reduce(-1000000,2).ok,false);
  assert.equal(reduce(0,99).ok,false);
  assert.equal(reduce(1.5,1).ok,false);
});
test('atomic action batches commit only after every action succeeds',()=>{
  assert.deepEqual(reduceBatch(40,[1,1]),{ok:true,value:42});
  assert.deepEqual(reduceBatch(1000000,[2,1,1]),{
    ok:false,error:'counter upper bound',index:2,value:1000000
  });
  assert.deepEqual(reduceBatch(41,[1,99]),{
    ok:false,error:'unknown action',index:1,value:41
  });
  assert.equal(reduceBatch(0,[]).ok,false);
  assert.equal(reduceBatch(0,Array(1)).ok,false);
  assert.equal(reduceBatch(0,Array.from({length:257},()=>1)).ok,false);
  const actions=[1];let calls=0;
  Object.defineProperty(actions,0,{get(){calls++;return 1;},enumerable:true});
  assert.equal(reduceBatch(0,actions).ok,false);
  assert.equal(calls,0);
});
test('bounded event admission fails closed after disposal and saturation',()=>{
  assert.equal(canDispatch(true,true,0,64),true);
  assert.equal(canDispatch(false,true,0,64),false);
  assert.equal(canDispatch(true,false,0,64),false);
  assert.equal(canDispatch(true,true,64,64),false);
  assert.equal(canDispatch(true,true,-1,64),false);
});

test('ordinary batch preserves action order, input and lower bound rollback',()=>{
  const actions=Object.freeze([1,3,1,1]);
  assert.deepEqual(reduceBatch(40,actions),{ok:true,value:2});
  assert.deepEqual(actions,[1,3,1,1]);
  assert.deepEqual(reduceBatch(-1000000,[1,2,2]),{
    ok:false,error:'counter lower bound',index:2,value:-1000000
  });
  assert.deepEqual(reduceBatch(0,Array.from({length:256},()=>1)),{ok:true,value:256});
});

test('batch refuses proxy traps, symbols and decorated arrays without side effects',()=>{
 let invoked=0;
 const trap=()=>{invoked++;throw Error('unexpected reflection');};
 assert.equal(reduceBatch(40,new Proxy([1,1],{get:trap,getPrototypeOf:trap,ownKeys:trap,getOwnPropertyDescriptor:trap})).ok,false);
 assert.equal(invoked,0);
 const hidden=[1,1]; Object.defineProperty(hidden,Symbol('extra'),{value:1});
 assert.equal(reduceBatch(40,hidden).ok,false);
 const decorated=[1,1];decorated.extra=2;
 assert.equal(reduceBatch(40,decorated).ok,false);
});

test('exhaustive four-action bounded batch oracle preserves original state on denial',()=>{
 const alphabet=[0,1,2,3,4];
 const starts=[-1000001,-1000000,-999999,0,999999,1000000,1000001];
 let checked=0,accepted=0,rejected=0;
 for(const initial of starts)for(const a of alphabet)for(const b of alphabet)for(const c of alphabet)for(const d of alphabet){
   const actions=[a,b,c,d];let value=initial;let allowed=true;
   for(const action of actions){
     if(value< -1000000||value>1000000||action<1||action>3){allowed=false;break;}
     const next=action===3?0:value+(action===1?1:-1);
     if(next< -1000000||next>1000000){allowed=false;break;}
     value=next;
   }
   const actual=reduceBatch(initial,actions);
   assert.equal(actual.ok,allowed,JSON.stringify([initial,actions]));
   assert.equal(actual.value,allowed?value:initial);
   checked++;if(allowed)accepted++;else rejected++;
 }
 assert.equal(checked,4375);assert(accepted>0&&rejected>0);
 console.log('COUNTER_BATCH_ORACLE_PASS cases='+checked+' accepted='+accepted+' rejected='+rejected);
});
