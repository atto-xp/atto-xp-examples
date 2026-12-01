import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

test('immutable AttoLang const locals compile into checked SSA at O0 and O2',()=>{
  const source=`
pub fnc add_two(int n): int {
  const int increment = 2;
  const result = n + increment;
  return result;
}
pub fnc main(): int {
  int initial = 40;
  const int answer = add_two(initial);
  return answer;
}`;
  const ir=compileAttoScalar(source);
  assert.match(ir,/define i64 @atto_fn_add_two/);
  assert.match(ir,/llvm\.sadd\.with\.overflow\.i64/);
  const dir=mkdtempSync(join(tmpdir(),'attoxp-scalar-const-'));
  try {
    const ll=join(dir,'locals.ll');
    writeFileSync(ll,ir);
    for(const opt of ['-O0','-O2']){
      const exe=join(dir,'locals'+opt.slice(2));
      const cc=spawnSync('clang',['-Wno-override-module',opt,'-x','ir',ll,'-o',exe],
        {encoding:'utf8',timeout:30000});
      assert.equal(cc.status,0,cc.stderr);
      const guest=spawnSync(exe,[],{encoding:'utf8',timeout:10000});
      assert.equal(guest.status,42,guest.stderr);
    }
  } finally {rmSync(dir,{recursive:true,force:true});}
});

test('const binding scope, immutability, quotas and type annotations fail closed',()=>{
  const invalid=[
    'pub fnc main(): int { const x = y; const y = 42; return x; }',
    'pub fnc main(): int { const x = x; return x; }',
    'pub fnc main(): int { const x = 42; const x = 7; return x; }',
    'pub fnc same(int x): int { const x = 2; return x; } pub fnc main(): int { return same(42); }',
    'pub fnc main(): int { const bool x = 42; return x; }',
    'pub fnc main(): int { const x = 42; x = 7; return x; }',
    'pub fnc main(): int { let x = 42; return x; }',
    'pub fnc main(): int { val x = 42; return x; }',
    'pub fnc main(): int { const x = 42; set x = 7; return x; }',
    'pub fnc main(): int { const mut x = 42; return x; }',
    'pub fnc main(): int { const x = 42; return missing; }',
    'pub fnc main(): int { const x = unknown(); return x; }',
    'pub fnc main(): int { const x = 9223372036854775808; return x; }',
    'pub fnc main(): int { '+Array.from({length:17},(_,i)=>`const x${i} = ${i};`).join(' ')+' return 42; }'
  ];
  for(const source of invalid)assert.throws(()=>compileAttoScalar(source),/atto-llvm-scalar:/,source);
});

test('local SSA does not change deterministic lowering or checked overflow',()=>{
  const a=compileAttoScalar('pub fnc main(): int { const x = 41; return x + 1; }');
  const b=compileAttoScalar('pub fnc main(): int { const int x = 41; return x + 1; }');
  assert.equal(a,b);
  assert.match(a,/llvm\.sadd\.with\.overflow\.i64/);
});

test('type-first locals equal explicit const locals in the restricted scalar subset',()=>{
  const source = spelling => 'pub fnc main(): int { '+spelling+' x = 42; return x; }';
  assert.equal(compileAttoScalar(source('int')),compileAttoScalar(source('const int')));
  assert.equal(compileAttoScalar(source('int')),compileAttoScalar(source('const')));
});
