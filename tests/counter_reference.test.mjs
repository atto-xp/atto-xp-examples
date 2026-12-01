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
