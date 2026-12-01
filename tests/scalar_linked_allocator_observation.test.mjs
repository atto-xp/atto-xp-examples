import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

const source='pub fnc twice(int a): int { return a * 2; }\n'
 +'pub fnc main(): int { const x = twice(40); return (x + 4) / 2; }';
const harness=String.raw`#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <stdio.h>
extern int64_t atto_fn_main(void);
void *__real_malloc(size_t);
void *__real_calloc(size_t,size_t);
void *__real_realloc(void*,size_t);
void __real_free(void*);
static unsigned counts[4];
static int measuring;
void *__wrap_malloc(size_t n){if(measuring)++counts[0];return __real_malloc(n);}
void *__wrap_calloc(size_t n,size_t s){if(measuring)++counts[1];return __real_calloc(n,s);}
void *__wrap_realloc(void *p,size_t n){if(measuring)++counts[2];return __real_realloc(p,n);}
void __wrap_free(void *p){if(measuring)++counts[3];__real_free(p);}
extern int control(void);
int main(void){
 measuring=1;
 int64_t result=0;
 for(unsigned i=0;i<10000;i++)result=atto_fn_main();
 measuring=0;
 if(result!=42)return 1;
 for(unsigned i=0;i<4;i++)if(counts[i]!=0)return 2;
 measuring=1;
 int ok=control();
 measuring=0;
 if(!ok || counts[0]!=1 || counts[1]!=1 || counts[2]!=1 || counts[3]!=2)return 3;
 puts("LINKED_ALLOCATOR_OBSERVATION_OK");
 return 0;
}
`;
const control=String.raw`#include <stdlib.h>
int control(void){
 void *a=malloc(32);
 void *b=calloc(4,8);
 if(!a||!b){free(a);free(b);return 0;}
 void *c=realloc(a,64);
 if(!c){free(a);free(b);return 0;}
 free(c);free(b);return 1;
}
`;
function run(cmd,args,cwd){
 const r=spawnSync(cmd,args,{cwd,encoding:'utf8',timeout:30000});
 assert.ifError(r.error);assert.equal(r.status,0,r.stderr);return r.stdout;
}
test('observe linked allocator calls during generated scalar guest execution on Linux',{skip:process.platform!=='linux'},()=>{
 const dir=mkdtempSync(join(tmpdir(),'attoxp-allocator-observation-'));
 try{
  const ir=compileAttoScalar(source),entry='define i32 @main()';
  assert.equal(ir.split(entry).length,2);
  const ll=join(dir,'guest.ll'),c=join(dir,'host.c'),controlPath=join(dir,'control.c');
  writeFileSync(ll,ir.replace(entry,'define i32 @fixture_unused_main()'));
  writeFileSync(c,harness);writeFileSync(controlPath,control);
  for(const opt of ['-O0','-O2']){
   const exe=join(dir,'guest'+opt.slice(2));
   run('clang',['-Wno-override-module',opt,'-fno-builtin',ll,c,controlPath,
    ...['malloc','calloc','realloc','free'].map(x=>'-Wl,--wrap='+x),'-o',exe],dir);
   assert.equal(run(exe,[],dir),'LINKED_ALLOCATOR_OBSERVATION_OK\n');
  }
 }finally{rmSync(dir,{recursive:true,force:true});}
});
