import assert from 'node:assert/strict';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

// A deliberately small translation validator for a fixed pure scalar fixture.
// It parses actual emitted IR, not the frontend's AST.
const source='pub fnc value(int a,int b): int { const x = a + b; const y = x - b; return y; }\npub fnc main(): int { return 42; }';
const original=compileAttoScalar(source);
const mode=process.argv[2]??'normal';
assert.ok(['normal','return-mutant','operator-mutant'].includes(mode));
let ir=original;
if(mode==='return-mutant') ir=ir.replace('ret i64 %checked2_v','ret i64 %arg1');
if(mode==='operator-mutant') ir=ir.replace('call { i64, i1 } @llvm.ssub.with.overflow.i64','call { i64, i1 } @llvm.sadd.with.overflow.i64');
if(mode!=='normal') assert.notEqual(ir,original);

const match=ir.match(/define i64 @atto_fn_value\(i64 %arg0, i64 %arg1\) \{\nentry:\n([\s\S]*?)\n\}/);
assert.ok(match);
const lines=match[1].split('\n');
const values=new Map([['%arg0','a'],['%arg1','b']]);
const pairs=new Set();
const conditions=[];
let i=0;
let result=null;
while(i<lines.length) {
  const line=lines[i++];
  if(line.startsWith('  ret i64 ')){
    assert.equal(i,lines.length);
    result=values.get(line.slice(10));
    assert.ok(result); break;
  }
  const m=line.match(/^  (%checked[0-9]+) = call \{ i64, i1 \} @llvm\.(sadd|ssub)\.with\.overflow\.i64\((i64 %[A-Za-z0-9_]+), (i64 %[A-Za-z0-9_]+)\)$/);
  assert.ok(m,line);
  const [,pair,op,left,right]=m;
  assert.ok(!pairs.has(pair));pairs.add(pair);
  const x=values.get(left.slice(4)),y=values.get(right.slice(4));
  assert.ok(x&&y);
  const tag=pair.slice(1),v=pair+'_v',o=pair+'_o';
  assert.equal(lines[i++],'  '+v+' = extractvalue { i64, i1 } '+pair+', 0');
  assert.equal(lines[i++],'  '+o+' = extractvalue { i64, i1 } '+pair+', 1');
  assert.equal(lines[i++],'  br i1 '+o+', label %'+tag+'_trap, label %'+tag+'_ok');
  assert.equal(lines[i++],tag+'_trap:');
  assert.equal(lines[i++],'  call void @llvm.trap()');
  assert.equal(lines[i++],'  unreachable');
  assert.equal(lines[i++],tag+'_ok:');
  const bv=op==='sadd'?'bvadd':'bvsub';
  const value='('+bv+' '+x+' '+y+')';
  assert.ok(!values.has(v));
  values.set(v,value);
  conditions.push('(= ('+bv+' (wide '+x+') (wide '+y+')) (wide '+value+'))');
}
assert.equal(pairs.size,2);assert.ok(result);
const ok='(and '+conditions.join(' ')+')';
const pre='(set-logic QF_BV)\n(define-fun wide ((x (_ BitVec 64))) (_ BitVec 65) ((_ sign_extend 1) x))\n(declare-const a (_ BitVec 64))\n(declare-const b (_ BitVec 64))\n';
const ref='(= (bvadd (wide a) (wide b)) (wide (bvadd a b)))';
console.log(pre);
console.log('(push)\n(assert (not (= '+ok+' '+ref+')))\n(check-sat)\n(pop)');
console.log('(push)\n(assert '+ok+')\n(assert (not (= '+result+' a)))\n(check-sat)\n(pop)');
console.log('(push)\n(assert '+ok+')\n(assert (= a (_ bv40 64)))\n(assert (= b (_ bv2 64)))\n(check-sat)\n(pop)');
console.log('(push)\n(assert (not '+ok+'))\n(assert (= a #x7fffffffffffffff))\n(assert (= b (_ bv1 64)))\n(check-sat)\n(pop)');
