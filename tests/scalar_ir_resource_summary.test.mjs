import assert from 'node:assert/strict';
import test from 'node:test';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

// Classify only the generated scalar fixture grammar, never arbitrary LLVM.
function summarize(ir) {
 const blocks=ir.trim().split('\n\n');
 assert.equal(blocks.shift(),'; Generated from AttoLang restricted scalar syntax, NOT official oreslang-llvmc.');
 assert.deepEqual(blocks.splice(0,4),[
  'declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64)',
  'declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64)',
  'declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64)',
  'declare void @llvm.trap()'
 ]);
 assert.equal(blocks.pop(),'define i32 @main() {\nentry:\n  %result = call i64 @atto_fn_main()\n  %exit = trunc i64 %result to i32\n  ret i32 %exit\n}');
 const graph=new Map();
 const operand='(?:%[A-Za-z_0-9]+|-?[0-9]+)';
 const direct=new RegExp('^  %call[0-9]+ = call i64 @atto_fn_([A-Za-z_][A-Za-z_0-9]*)\\((?:i64 '+operand+'(?:, i64 '+operand+')*)?\\)$');
 const scalar=[
 /^entry:$/,
 /^(?:checked|div)[0-9]+_(?:trap|ok):$/,
 /^  %checked[0-9]+ = call \{ i64, i1 \} @llvm\.s(?:add|sub|mul)\.with\.overflow\.i64\(i64 (?:%\w+|-?\d+), i64 (?:%\w+|-?\d+)\)$/,
 /^  %checked[0-9]+_[vo] = extractvalue \{ i64, i1 \} %checked[0-9]+, [01]$/,
 /^  %div[0-9]+_(?:zero|min|negone) = icmp eq i64 (?:%\w+|-?\d+), (?:0|-1|-9223372036854775808)$/,
 /^  %div[0-9]+_(?:overflow|bad) = (?:and|or) i1 %\w+, %\w+$/,
 /^  %div[0-9]+_v = sdiv i64 (?:%\w+|-?\d+), (?:%\w+|-?\d+)$/,
 /^  br i1 %\w+, label %\w+, label %\w+$/,
 /^  call void @llvm\.trap\(\)$/,
 /^  unreachable$/,
 /^  ret i64 (?:%\w+|-?\d+)$/
 ];
 for(const block of blocks){
  const m=block.match(/^define i64 @atto_fn_([A-Za-z_][A-Za-z_0-9]*)\((?:i64 %arg\d+(?:, i64 %arg\d+)*)?\) \{\n([\s\S]+)\n\}$/);
  assert.ok(m,'unsupported function shape');
  assert.ok(!graph.has(m[1]));
  const children=[];
  let instructions=0;
  for(const line of m[2].split('\n')){
   const call=direct.exec(line);
   if(call)children.push(call[1]);
   else assert.ok(scalar.some(rx=>rx.test(line)),'unclassified instruction: '+line);
   if(line.startsWith('  '))instructions++;
  }
  graph.set(m[1],{children,instructions});
 }
 assert.ok(graph.has('main'));
 const summaries=new Map(),active=new Set();
 function visit(name){
  assert.ok(graph.has(name),'unresolved callee');
  assert.ok(!active.has(name),'cycle');
  if(summaries.has(name))return summaries.get(name);
  active.add(name);
  const node=graph.get(name);
  const children=node.children.map(visit);
  const summary={rank:Math.max(0,...children.map(c=>c.rank+1)),invocations:1n+children.reduce((n,c)=>n+c.invocations,0n),classifiedInstructions:BigInt(node.instructions)+children.reduce((n,c)=>n+c.classifiedInstructions,0n),explicitAllocationOps:0};
  summaries.set(name,summary);active.delete(name);return summary;
 }
 for(const name of graph.keys())visit(name);
 return {graph,summaries};
}
const source='pub fnc leaf(int x): int { return x + 2; }\n'
 +'pub fnc top(int x): int { const y = leaf(x); return leaf(y) / 2; }\n'
 +'pub fnc main(): int { return top(80); }';
test('classify generated scalar IR and count repeated direct call occurrences',()=>{
 const {graph,summaries}=summarize(compileAttoScalar(source));
 assert.deepEqual(graph.get('top').children,['leaf','leaf']);
 assert.equal(summaries.get('main').rank,2);
 assert.equal(summaries.get('main').invocations,4n);
 assert.equal(summaries.get('main').explicitAllocationOps,0);
 assert.ok(summaries.get('main').classifiedInstructions>0n);
});
test('unclassified scalar fixture instructions do not receive a summary',()=>{
 const ir=compileAttoScalar(source);
 const changed=ir.replace('entry:\n','entry:\n  %extra = add i64 1, 2\n');
 assert.notEqual(ir,changed);
 assert.throws(()=>summarize(changed),/unclassified instruction/);
});
