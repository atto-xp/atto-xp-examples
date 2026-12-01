import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

const max=(1n<<63n)-1n,min=-(1n<<63n);
const source=[
 'pub fnc cancel_add(int a,int b): int { return (a + b) - b; }',
 'pub fnc cancel_sub(int a,int b): int { return (a - b) + b; }',
 'pub fnc zero_after(int a): int { return (a * 2) * 0; }',
 'pub fnc zero_before(int a): int { return a * (2 * 0); }',
 'pub fnc left_assoc(int a,int b,int c): int { return (a + b) + c; }',
 'pub fnc right_assoc(int a,int b,int c): int { return a + (b + c); }',
 'pub fnc main(): int { return 42; }'
].join('\n');
const funcs=['cancel_add','cancel_sub','zero_after','zero_before','left_assoc','right_assoc'];
const checked=x=>x<min||x>max?null:x;
const op=(x,y,fn)=>x===null||y===null?null:checked(fn(x,y));
const plus=(a,b)=>op(a,b,(x,y)=>x+y);
const minus=(a,b)=>op(a,b,(x,y)=>x-y);
const times=(a,b)=>op(a,b,(x,y)=>x*y);
const cases=[
 ['cancel_add',max,1n,0n],['cancel_add',min,-1n,0n],
 ['cancel_add',40n,2n,0n],['cancel_add',min,0n,0n],
 ['cancel_sub',min,1n,0n],['cancel_sub',max,-1n,0n],
 ['cancel_sub',40n,2n,0n],['cancel_sub',max,0n,0n],
 ['zero_after',max,0n,0n],['zero_after',min,0n,0n],['zero_after',21n,0n,0n],
 ['zero_before',max,0n,0n],['zero_before',min,0n,0n],
 ['left_assoc',max,1n,-1n],['right_assoc',max,1n,-1n],
 ['left_assoc',min,-1n,1n],['right_assoc',min,-1n,1n]
];
function oracle(name,a,b,c) {
 switch(name){
 case 'cancel_add': return minus(plus(a,b),b);
 case 'cancel_sub': return plus(minus(a,b),b);
 case 'zero_after': return times(times(a,2n),0n);
 case 'zero_before': return times(a,times(2n,0n));
 case 'left_assoc': return plus(plus(a,b),c);
 case 'right_assoc': return plus(a,plus(b,c));
 default: assert.fail(name);
 }
}
const arities=[2,2,1,1,3,3];
const driver=['#include <stdint.h>','#include <inttypes.h>','#include <stdio.h>','#include <stdlib.h>','#include <string.h>',
 ...funcs.map((name,i)=>'extern int64_t atto_fn_'+name+'('+Array(arities[i]).fill('int64_t').join(',')+');'),
 'int main(int argc,char **argv) { if(argc!=5) return 2;',
 'int64_t a=strtoimax(argv[2],NULL,10), b=strtoimax(argv[3],NULL,10), c=strtoimax(argv[4],NULL,10), v;',
 ...funcs.map((name,i)=>(i?'else ':'')+'if(strcmp(argv[1],"'+name+'")==0) v=atto_fn_'+name+'('+['a','b','c'].slice(0,arities[i]).join(',')+');'),
 'else return 2; printf("%" PRId64 "\\n",v); return 0; }'].join('\n');
test('native optimizer preserves checked intermediate traps and evaluation grouping',()=>{
 const dir=mkdtempSync(join(tmpdir(),'attoxp-trap-order-'));
 try {
  const ir=compileAttoScalar(source), entry='define i32 @main()';
  assert.equal(ir.split(entry).length,2);
  const ll=join(dir,'guest.ll'),c=join(dir,'driver.c');
  writeFileSync(ll,ir.replace(entry,'define i32 @fixture_unused_main()'));
  writeFileSync(c,driver);
  assert.equal(cases.length,17);
  for(const opt of ['-O0','-O2']){
   const exe=join(dir,'guest'+opt.slice(2));
   const cc=spawnSync('clang',['-Wno-override-module',opt,ll,c,'-o',exe],{encoding:'utf8',timeout:30000,cwd:dir});
   assert.ifError(cc.error);assert.equal(cc.status,0,cc.stderr);
   for(const [name,a,b,z] of cases){
    const expected=oracle(name,a,b,z);
    const r=spawnSync(exe,[name,String(a),String(b),String(z)],{encoding:'utf8',timeout:10000,cwd:dir});
    assert.ifError(r.error);
    const msg=opt+' '+name+' '+a+' '+b+' '+z;
    if(expected===null){assert.equal(r.status,null,msg);assert.ok(['SIGILL','SIGTRAP','SIGABRT'].includes(r.signal),msg);assert.equal(r.stdout,'',msg);}
    else {assert.equal(r.status,0,msg+': '+r.stderr);assert.equal(r.stdout,String(expected)+'\n',msg);}
   }
  }
 }finally{rmSync(dir,{recursive:true,force:true});}
});
