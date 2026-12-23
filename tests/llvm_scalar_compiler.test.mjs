import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {readFileSync,writeFileSync,mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

test('actual AttoLang subset -> LLVM IR -> Clang -> native guest runs 42 at O0/O2',()=>{
  const source=readFileSync(new URL('../src/llvm_counter.atto',import.meta.url),'utf8');
  const ir=compileAttoScalar(source);
  assert.match(ir,/define i64 @atto_fn_main/);
  assert.match(ir,/llvm\.sadd\.with\.overflow\.i64/);
  const dir=mkdtempSync(join(tmpdir(),'attoxp-llvm-'));
  try {
    const ll=join(dir,'counter.ll');
    writeFileSync(ll,ir);
    for(const optimization of ['-O0','-O2']){
      const exe=join(dir,'counter_'+optimization.slice(2));
      const cc=spawnSync('clang',['-Wno-override-module',optimization,
        '-x','ir',ll,'-o',exe],{encoding:'utf8',timeout:30000});
      assert.equal(cc.status,0,cc.stderr);
      const guest=spawnSync(exe,[],{encoding:'utf8',timeout:10000});
      assert.equal(guest.status,42,'compiled guest did not return 42');
      assert.equal(guest.stdout,'');
    }
  } finally {rmSync(dir,{recursive:true,force:true});}
});
test('int x and x: int declaration forms agree on positive scalar return',()=>{
  const canonical='pub fnc next(int x): int { return x + 1; } pub fnc main(): int { return next(41); }';
  const compatibility='pub fnc next(x: int): int { return x + 1; } pub fnc main(): int { return next(41); }';
  const c=compileAttoScalar(canonical),b=compileAttoScalar(compatibility);
  assert.equal(c,b);
});
test('unknown names, arity, recursion, unsupported operators and duplicates reject',()=>{
  for(const source of [
    'pub fnc main(): int { return unknown(42); }',
    'pub fnc inc(int x): int { return x + 1; } pub fnc main(): int { return inc(); }',
    'pub fnc main(): int { return main(); }',
    'pub fnc a(): int { return b(); } pub fnc b(): int { return a(); } pub fnc main(): int { return a(); }',
    'pub fnc main(): int { return 9223372036854775808; }',
    'pub fnc main(): int { return y; }',
    'pub fnc main(): int { return 42; } pub fnc main(): int { return 41; }',
    'pub fnc main(): int { return 42; } arbitrary',
    'pub fnc main(): int { return 42; } pub fnc f(bool x): int { return 0; }'
  ])assert.throws(()=>compileAttoScalar(source),/atto-llvm-scalar:/);
});
function nativeExit(source,opt='-O2'){
  const ir=compileAttoScalar(source);
  const dir=mkdtempSync(join(tmpdir(),'attoxp-scalar-ext-'));
  try{
    const ll=join(dir,'t.ll'),exe=join(dir,'t');
    writeFileSync(ll,ir);
    const cc=spawnSync('clang',['-Wno-override-module',opt,'-x','ir',ll,'-o',exe],
      {encoding:'utf8',timeout:30000});
    assert.equal(cc.status,0,cc.stderr);
    return spawnSync(exe,[],{encoding:'utf8',timeout:10000}).status;
  } finally {rmSync(dir,{recursive:true,force:true});}
}
test('modulo, comparisons, if/else, while and mut/set compile to native guests',()=>{
  assert.equal(nativeExit('pub fnc main(): int { return 42 % 3; }'),0);
  assert.equal(nativeExit('pub fnc main(): int { return (3 > 2) && (2 > 1); }'),1);
  assert.equal(nativeExit('pub fnc main(): int { return (3 > 2) || (2 > 3); }'),1);
  assert.equal(nativeExit('pub fnc main(): int { return 2 <= 1; }'),0);
  assert.equal(nativeExit('pub fnc main(): int { mut int x = 1; if x == 1 { set x = 42; } else { set x = 0; } return x; }'),42);
  assert.equal(nativeExit('pub fnc main(): int { mut int x = 1; if x == 2 { set x = 42; } return x; }'),1);
  assert.equal(nativeExit('pub fnc main(): int { mut int i = 0; mut int s = 0; while i < 5 { set s = s + i; set i = i + 1; } return s; }'),10);
  assert.equal(nativeExit('pub fnc main(): int { mut int x = 1; set x = 2; return x; }'),2);
  assert.equal(nativeExit('pub fnc main(): int { mut int i = 0; while i < 3 { set i = i + 1; } return i; }','-O0'),3);
});
test('modulo by zero traps; set of const/param and return inside if fail closed',()=>{
  assert.notEqual(nativeExit('pub fnc main(): int { return 10 % 0; }'),0);
  for(const source of [
    'pub fnc main(): int { const int x = 1; set x = 2; return x; }',
    'pub fnc f(int x): int { set x = 2; return x; } pub fnc main(): int { return f(1); }',
    'pub fnc main(): int { if 1 < 2 { return 42; } return 0; }',
    'pub fnc main(): int { while 1 { return 42; } return 0; }',
    'pub fnc main(): int { mut int x = 1; set y = 2; return x; }',
    'pub fnc main(): int { return 1 ! 2; }'
  ])assert.throws(()=>compileAttoScalar(source),/atto-llvm-scalar:/);
});
test('compiled checked signed-i64 overflow traps rather than wrapping',()=>{
  const ir=compileAttoScalar('pub fnc main(): int { return 9223372036854775807 + 1; }');
  const dir=mkdtempSync(join(tmpdir(),'attoxp-llvm-overflow-'));
  try{
    const ll=join(dir,'overflow.ll'),exe=join(dir,'overflow');
    writeFileSync(ll,ir);
    const cc=spawnSync('clang',['-Wno-override-module','-x','ir',ll,'-o',exe],
      {encoding:'utf8',timeout:30000});
    assert.equal(cc.status,0,cc.stderr);
    const process=spawnSync(exe,[],{encoding:'utf8',timeout:10000});
    assert.notEqual(process.status,0);
    assert.notEqual(process.status,42);
  } finally {rmSync(dir,{recursive:true,force:true});}
});
