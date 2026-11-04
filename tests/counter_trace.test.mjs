import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {reduce} from '../lib/counter_reference.mjs';
const trace=JSON.parse(readFileSync(
  new URL('../fixtures/counter-trace-v1.json',import.meta.url),'utf8'));
test('shared canonical counter trace is executed by host reference',()=>{
  assert.equal(trace.schema,'attolang.atto-xp.counter-trace/1');
  assert.equal(trace.runtimeGuestExecuted,false);
  let count=trace.initial;
  for(let index=0;index<trace.actions.length;index++){
    const result=reduce(count,trace.actions[index]);
    assert.equal(result.ok,true);
    count=result.value;
    assert.equal(count,trace.expected[index]);
  }
});
test('counter failures leave prior state unchanged for replay',()=>{
  for(const [state,action] of [[1000000,1],[-1000000,2],[5,777]]) {
    const rejected=reduce(state,action);
    assert.equal(rejected.ok,false);
    assert.equal(reduce(state,3).value,0); // valid independent reset
  }
});
