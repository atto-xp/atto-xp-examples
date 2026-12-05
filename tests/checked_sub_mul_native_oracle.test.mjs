import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

const min=-(1n<<63n), max=(1n<<63n)-1n;
const cases=[
  [40n,2n], [min,0n], [max,0n], [min,min], [max,max],
  [min,1n], [min,-1n], [max,1n], [max,-1n], [max,min],
  [-1n,1n], [0n,0n], [3037000499n,3037000499n],
  [3037000500n,3037000500n], [-2n,-3n], [2n,-3n]
];
const source='pub fnc sub_values(int a,int b): int { return a - b; }\n'
  +'pub fnc mul_values(int a,int b): int { return a * b; }\n'
  +'pub fnc neg_value(int a): int { return -a; }\n'
  +'pub fnc main(): int { return 42; }';
const driver='#include <stdint.h>\n#include <inttypes.h>\n#include <stdio.h>\n#include <stdlib.h>\n'
  +'extern int64_t atto_fn_sub_values(int64_t,int64_t);\n'
  +'extern int64_t atto_fn_mul_values(int64_t,int64_t);\n'
  +'extern int64_t atto_fn_neg_value(int64_t);\n'
  +'int main(int argc,char **argv) { if(argc!=4) return 2;\n'
  +'int64_t a=strtoimax(argv[2],NULL,10), b=strtoimax(argv[3],NULL,10), v;\n'
  +"switch(argv[1][0]) {case 's': v=atto_fn_sub_values(a,b); break; case 'm': v=atto_fn_mul_values(a,b); break; case 'n': v=atto_fn_neg_value(a); break; default:return 2;}\n"
  +'printf("%" PRId64 "\\n",v); return 0; }\n';

test('checked subtraction, multiplication and negation match a BigInt oracle at O0/O2',()=>{
  const dir=mkdtempSync(join(tmpdir(),'attoxp-arithmetic-oracle-'));
  try {
    const ir=compileAttoScalar(source);
    const entry='define i32 @main()';
    assert.equal(ir.split(entry).length,2);
    const ll=join(dir,'guest.ll'), c=join(dir,'driver.c');
    writeFileSync(ll,ir.replace(entry,'define i32 @fixture_unused_main()'));
    writeFileSync(c,driver);
    const rows=[...cases.flatMap(([a,b])=>[['s',a,b,a-b],['m',a,b,a*b]]),
      ...[min,max,0n,1n,-1n].map(a=>['n',a,0n,-a])];
    assert.equal(rows.length,37);
    for(const opt of ['-O0','-O2']) {
      const exe=join(dir,'guest'+opt.slice(2));
      const cc=spawnSync('clang',['-Wno-override-module',opt,ll,c,'-o',exe],
        {encoding:'utf8',timeout:30000,cwd:dir});
      assert.ifError(cc.error);
      assert.equal(cc.status,0,cc.stderr);
      for(const [op,a,b,expected] of rows) {
        const r=spawnSync(exe,[op,String(a),String(b)],{encoding:'utf8',timeout:10000,cwd:dir});
        assert.ifError(r.error);
        const message=opt+' '+op+' '+a+' '+b;
        if(expected>=min&&expected<=max) {
          assert.equal(r.status,0,message+': '+r.stderr);
          assert.equal(r.stdout,String(expected)+'\n',message);
        } else {
          assert.equal(r.status,null,message);
          assert.ok(['SIGILL','SIGTRAP','SIGABRT'].includes(r.signal),message+': '+r.signal);
          assert.equal(r.stdout,'',message);
        }
      }
    }
  } finally {rmSync(dir,{recursive:true,force:true});}
});
