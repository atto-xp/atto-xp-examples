import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

test('immutable AttoLang val locals compile into checked SSA at O0 and O2',()=>{
  const source=`
pub fnc add_two(int n): int {
  val increment: int = 2;
  val result = n + increment;
  return result;
}
pub fnc main(): int {
  val initial = 40;
  val answer: int = add_two(initial);
  return answer;
}`;
  const ir=compileAttoScalar(source);
  assert.match(ir,/define i64 @atto_fn_add_two/);
  assert.match(ir,/llvm\\.sadd\\.with\\.overflow\\.i64/);
  const dir=mkdtempSync(join(tmpdir(),'attoxp-scalar-val-'));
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

test('val binding scope, immutability, quotas and type annotations fail closed',()=>{
  const invalid=[
    'pub fnc main(): int { val x = y; val y = 42; return x; }',
    'pub fnc main(): int { val x = x; return x; }',
    'pub fnc main(): int { val x = 42; val x = 7; return x; }',
    'pub fnc same(int x): int { val x = 2; return x; } pub fnc main(): int { return same(42); }',
    'pub fnc main(): int { val x: bool = 42; return x; }',
    'pub fnc main(): int { val x = 42; x = 7; return x; }',
    'pub fnc main(): int { let x = 42; return x; }',
    'pub fnc main(): int { val mut x = 42; return x; }',
    'pub fnc main(): int { val x = 42; return missing; }',
    'pub fnc main(): int { val x = unknown(); return x; }',
    'pub fnc main(): int { val x = 9223372036854775808; return x; }',
    'pub fnc main(): int { '+Array.from({length:17},(_,i)=>`val x${i} = ${i};`).join(' ')+' return 42; }'
  ];
  for(const source of invalid)assert.throws(()=>compileAttoScalar(source),/atto-llvm-scalar:/,source);
});

test('local SSA does not change deterministic lowering or checked overflow',()=>{
  const a=compileAttoScalar('pub fnc main(): int { val x = 41; return x + 1; }');
  const b=compileAttoScalar('pub fnc main(): int { val x: int = 41; return x + 1; }');
  assert.equal(a,b);
  assert.match(a,/llvm\\.sadd\\.with\\.overflow\\.i64/);
});
