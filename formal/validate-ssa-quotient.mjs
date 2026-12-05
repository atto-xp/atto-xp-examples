import assert from 'node:assert/strict';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';
const ir=compileAttoScalar('pub fnc quotient(int a,int b): int { return a / b; } pub fnc main(): int { return 42; }');
const body=ir.match(/define i64 @atto_fn_quotient\(i64 %arg0, i64 %arg1\) \{\nentry:\n([\s\S]*?)\n\}/)?.[1];
assert.ok(body);
// Exact narrow IR shape, independently check signed constants, boolean
// composition, branch placement and the actual operands of the quotient.
const lines=body.split('\n');
assert.deepEqual(lines,[
 '  %div1_zero = icmp eq i64 %arg1, 0',
 '  %div1_min = icmp eq i64 %arg0, -9223372036854775808',
 '  %div1_negone = icmp eq i64 %arg1, -1',
 '  %div1_overflow = and i1 %div1_min, %div1_negone',
 '  %div1_bad = or i1 %div1_zero, %div1_overflow',
 '  br i1 %div1_bad, label %div1_trap, label %div1_ok',
 'div1_trap:', '  call void @llvm.trap()', '  unreachable', 'div1_ok:',
 '  %div1_v = sdiv i64 %arg0, %arg1', '  ret i64 %div1_v'
]);
const mode=process.argv[2]??'normal';
assert.ok(['normal','zero-only-model'].includes(mode));
// Only test the mathematical guard variant; do not execute unguarded IR.
const guard=mode==='normal'?'(or zero overflow)':'zero';
console.log('(set-logic QF_BV)\n(declare-const a (_ BitVec 64))\n(declare-const b (_ BitVec 64))');
console.log('(define-fun zero () Bool (= b (_ bv0 64)))');
console.log('(define-fun overflow () Bool (and (= a #x8000000000000000) (= b #xffffffffffffffff)))');
console.log('(define-fun rejected () Bool '+guard+')');
console.log('(define-fun reference () Bool (and (not (= b (_ bv0 64))) (not (and (= a #x8000000000000000) (= b #xffffffffffffffff)))))');
console.log('(push)\n(assert (not (= (not rejected) reference)))\n(check-sat)\n(pop)');
console.log('(push)\n(assert (and (not rejected) overflow))\n(check-sat)\n(pop)');
console.log('(push)\n(assert (= a #xfffffffffffffffd))\n(assert (= b (_ bv2 64)))\n(assert (not rejected))\n(assert (= (bvsdiv a b) #xffffffffffffffff))\n(check-sat)\n(pop)');
