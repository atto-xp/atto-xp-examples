import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {copyFileSync,mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {runCounter} from '../bin/counter.mjs';
const cli=fileURLToPath(new URL('../bin/counter.mjs',import.meta.url));
test('real Node CLI process computes 42 and prints exactly one line',()=>{
  const p=spawnSync(process.execPath,[cli,'add:40','add:2'],
    {encoding:'utf8'});
  assert.equal(p.status,0,p.stderr);
  assert.equal(p.stdout,'42\n');
});
test('JSON mode produces a stable versioned machine-readable result',()=>{
  const p=spawnSync(process.execPath,[cli,'--json','set:41','add:1'],
    {encoding:'utf8'});
  assert.equal(p.status,0,p.stderr);
  assert.equal(p.stdout,'{"schema":"attoxp.counter-result/1","state":42,"operationCount":2}\n');
  assert.equal(p.stderr,'');
});
test('JSON flag is CLI-only and does not conceal malformed inputs',()=>{
  for(const args of [['--json'],['--json','eval:1'],['add:1','--json'],
                     ['--json','add:1000000','add:1']]){
    const p=spawnSync(process.execPath,[cli,...args],{encoding:'utf8'});
    assert.equal(p.status,2);
    assert.equal(p.stdout,'');
    assert.match(p.stderr,/attoxp-counter:/);
  }
  assert.throws(()=>runCounter(['--json','add:42']),/invalid operation/);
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
    const p=spawnSync(process.execPath,[cli,...tokens],{encoding:'utf8'});
    assert.notEqual(p.status,0);
    assert.equal(p.stdout,'');
  }
});

test('exported reducer denies accessor/sparse arrays without executing getters',()=>{
  const entries=['add:40','add:2'];
  let invoked=0;
  Object.defineProperty(entries,0,{enumerable:true,configurable:true,
    get(){invoked++;return 'add:40';}});
  assert.throws(()=>runCounter(entries),/accessor/);
  assert.equal(invoked,0);
  const sparse=new Array(1);
  assert.throws(()=>runCounter(sparse),/accessor|missing|noncanonical/);
  const extra=['add:1'];extra.secret='sneaky';
  assert.throws(()=>runCounter(extra),/noncanonical/);
});
test('enormous numeric tokens reject before conversion and normal ceiling works',()=>{
  assert.throws(()=>runCounter(['add:'+('9'.repeat(100000))]),/invalid/);
  assert.equal(runCounter(Array.from({length:256},()=> 'add:1')),256);
});

test('CLI runs from paths containing spaces, hash and percent characters',()=>{
  const directory=mkdtempSync(join(tmpdir(),'atto xp # percent % '));
  try {
    const entry=join(directory,'counter # %.mjs');
    copyFileSync(cli,entry);
    for(const [args,stdout] of [
      [['add:40','add:2'],'42\n'],
      [['--json','add:42'],'{"schema":"attoxp.counter-result/1","state":42,"operationCount":1}\n']
    ]){
      const p=spawnSync(process.execPath,[entry,...args],{encoding:'utf8'});
      assert.equal(p.status,0,p.stderr);
      assert.equal(p.stdout,stdout);
      assert.equal(p.stderr,'');
    }
  } finally {rmSync(directory,{recursive:true,force:true});}
});
