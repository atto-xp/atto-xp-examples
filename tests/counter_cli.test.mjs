import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {runCounter} from '../bin/counter.mjs';
const cli=new URL('../bin/counter.mjs',import.meta.url);
test('real Node CLI process computes 42 and prints exactly one line',()=>{
  const p=spawnSync(process.execPath,[cli.pathname,'add:40','add:2'],
    {encoding:'utf8'});
  assert.equal(p.status,0,p.stderr);
  assert.equal(p.stdout,'42\n');
});
test('bounded sequence and signed operations are deterministic',()=>{
  assert.equal(runCounter(['set:41','add:1']),42);
  assert.equal(runCounter(['add:-5','reset:0','add:42']),42);
});
test('malformed, extra, oversized or overflowed operations exit nonzero',()=>{
  const bad=[
    [],['add:1000001'],['add:1000000','add:1'],['reset:1'],
    ['set:1.5'],['eval:1'],['add:+1'],['add:01'],
    Array.from({length:257},()=> 'add:1')
  ];
  for(const tokens of bad) {
    assert.throws(()=>runCounter(tokens));
    const p=spawnSync(process.execPath,[cli.pathname,...tokens],{encoding:'utf8'});
    assert.notEqual(p.status,0);
    assert.equal(p.stdout,'');
  }
});
