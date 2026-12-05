import test from 'node:test';
import assert from 'node:assert/strict';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

test('both supported parameter spellings use the same identifier checks',()=>{
  const program=p=>'pub fnc f('+p+'): int { return 42; } pub fnc main(): int { return f(1); }';
  for(const word of ['pub','fnc','int','return','define','module','end','val','let','mut','const','set']){
    assert.throws(()=>compileAttoScalar(program('int '+word)),/atto-llvm-scalar:/,word);
    assert.throws(()=>compileAttoScalar(program(word+': int')),/atto-llvm-scalar:/,word);
  }
  assert.equal(compileAttoScalar(program('int n')),compileAttoScalar(program('n: int')));
  assert.throws(()=>compileAttoScalar('pub fnc f(int n,n: int): int { return n; } pub fnc main(): int { return 42; }'),/duplicate parameter/);
});
