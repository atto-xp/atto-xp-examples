import test from 'node:test';
import assert from 'node:assert/strict';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

// Only the restricted frontend's generated direct-call IR, not arbitrary LLVM.
function rankCertificate(ir) {
  const bodies=new Map();
  for(const m of ir.matchAll(/^define i64 @atto_fn_([A-Za-z_][A-Za-z_0-9]*)\([^\n]*\) \{\n([\s\S]*?)^\}/gm)){
    assert.ok(!bodies.has(m[1]));
    bodies.set(m[1],m[2]);
  }
  assert.ok(bodies.has('main'));
  const edges=new Map();
  for(const [name,body] of bodies){
    const calls=[];
    for(const line of body.split('\n')){
      if(!line.includes('call '))continue;
      const m=line.match(/^  %[A-Za-z0-9_]+ = call i64 @atto_fn_([A-Za-z_][A-Za-z_0-9]*)\(/);
      if(m){
        assert.ok(bodies.has(m[1]),'unresolved direct call');
        calls.push(m[1]);
      }else{
        assert.match(line,/^  (?:%[A-Za-z0-9_]+ = call \{ i64, i1 \} @llvm\.s(?:add|sub|mul)\.with\.overflow\.i64\(|call void @llvm\.trap\(\)$)/);
      }
    }
    edges.set(name,calls);
  }
  const rank=new Map(),active=new Set();
  function visit(name){
    assert.ok(!active.has(name),'cycle');
    if(rank.has(name))return rank.get(name);
    active.add(name);
    const value=Math.max(0,...edges.get(name).map(c=>1+visit(c)));
    active.delete(name);rank.set(name,value);return value;
  }
  for(const name of bodies.keys())visit(name);
  for(const [name,children] of edges){
    assert.ok(rank.get(name)>=0&&rank.get(name)<bodies.size);
    for(const child of children)assert.ok(rank.get(child)<rank.get(name));
  }
  return {rank,edges};
}
test('actual generated direct calls admit a descending rank certificate',()=>{
  const source='pub fnc leaf(int x): int { return x; }\n'
    +'pub fnc middle(int x): int { return leaf(x); }\n'
    +'pub fnc top(int x): int { const y = middle(x); return leaf(y); }\n'
    +'pub fnc main(): int { return top(42); }';
  const ir=compileAttoScalar(source);
  const {rank,edges}=rankCertificate(ir);
  assert.deepEqual(Object.fromEntries(rank),{leaf:0,middle:1,top:2,main:3});
  assert.deepEqual(edges.get('top'),['middle','leaf']);
  assert.equal(rank.get('main')+1,4);
});
test('restricted frontend rejects recursive and unresolved source calls',()=>{
  for(const source of [
    'pub fnc f(): int { return f(); } pub fnc main(): int { return f(); }',
    'pub fnc f(): int { return g(); } pub fnc g(): int { return f(); } pub fnc main(): int { return f(); }',
    'pub fnc main(): int { return absent(); }'
  ])assert.throws(()=>compileAttoScalar(source),/recursive or cyclic|unknown function/);
});
