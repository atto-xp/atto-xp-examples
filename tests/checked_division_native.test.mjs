import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';
const min=-(1n<<63n),max=(1n<<63n)-1n;
const pairs=[[84n,2n],[-3n,2n],[3n,-2n],[-3n,-2n],[min,1n],[min,-1n],[min,2n],[max,1n],[max,-1n],[max,2n],[0n,0n],[1n,0n],[min,0n],[0n,min],[min,min],[max,min]];
const source='pub fnc quotient(int a,int b): int { return a / b; }\npub fnc main(): int { return 42; }';
const driver='#include <stdint.h>\n#include <inttypes.h>\n#include <stdio.h>\n#include <stdlib.h>\nextern int64_t atto_fn_quotient(int64_t,int64_t);\nint main(int argc,char **argv){if(argc!=3)return 2; int64_t a=strtoimax(argv[1],NULL,10),b=strtoimax(argv[2],NULL,10); printf("%" PRId64 "\\n",atto_fn_quotient(a,b));return 0;}\n';
test('checked signed division agrees with BigInt at O0/O2',()=>{
 const dir=mkdtempSync(join(tmpdir(),'attoxp-div-'));
 try{
  const ir=compileAttoScalar(source);
  assert.match(ir,/br i1 %div1_bad, label %div1_trap, label %div1_ok/);
  assert.match(ir,/div1_ok:\n  %div1_v = sdiv i64 %arg0, %arg1/);
  const entry='define i32 @main()';assert.equal(ir.split(entry).length,2);
  const ll=join(dir,'guest.ll'),c=join(dir,'driver.c');
  writeFileSync(ll,ir.replace(entry,'define i32 @fixture_unused_main()'));writeFileSync(c,driver);
  for(const opt of ['-O0','-O2']){
   const exe=join(dir,'guest'+opt.slice(2));
   const cc=spawnSync('clang',['-Wno-override-module',opt,ll,c,'-o',exe],{cwd:dir,encoding:'utf8',timeout:30000});
   assert.ifError(cc.error);assert.equal(cc.status,0,cc.stderr);
   for(const [a,b] of pairs){
    const r=spawnSync(exe,[String(a),String(b)],{cwd:dir,encoding:'utf8',timeout:10000});
    assert.ifError(r.error);const msg=opt+' '+a+'/'+b;
    if(b===0n||(a===min&&b===-1n)){assert.equal(r.status,null,msg);assert.ok(['SIGILL','SIGTRAP','SIGABRT'].includes(r.signal),msg);assert.equal(r.stdout,'');}
    else {assert.equal(r.status,0,msg);assert.equal(r.stdout,String(a/b)+'\n',msg);}
   }
  }
 }finally{rmSync(dir,{recursive:true,force:true});}
});
test('division shares multiplicative precedence and associates left',()=>{
 const ir=compileAttoScalar('pub fnc main(): int { return 84 / 2 * 3 / 3; }');
 assert.match(ir,/sdiv i64 84, 2/);
 assert.match(ir,/llvm\.smul\.with\.overflow\.i64\(i64 %div1_v, i64 3\)/);
 assert.match(ir,/sdiv i64 %checked2_v, 3/);
});
