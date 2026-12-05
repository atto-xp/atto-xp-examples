import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

const min=-(1n<<63n), max=(1n<<63n)-1n;
const cases=[
  [40n,2n], [min,0n], [max,0n], [max,-1n],
  [min,1n], [max,min], [-1n,1n], [0n,0n],
  [max,1n], [min,-1n], [max,max], [min,min]
];
const input=`pub fnc add_values(int a, int b): int { return a + b; }
pub fnc main(): int { return 42; }`;
const driver=`#include <stdint.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
extern int64_t atto_fn_add_values(int64_t, int64_t);
int main(int argc, char **argv) {
  if (argc != 3) return 2;
  int64_t a = (int64_t)strtoimax(argv[1], NULL, 10);
  int64_t b = (int64_t)strtoimax(argv[2], NULL, 10);
  int64_t value = atto_fn_add_values(a, b);
  printf("%" PRId64 "\\n", value);
  return 0;
}`;
test('generated i64 addition agrees with mathematical integer oracle at O0 and O2',()=>{
  const dir=mkdtempSync(join(tmpdir(),'attoxp-add-oracle-'));
  try {
    const ir=compileAttoScalar(input);
    // Only rename the fixture's C entry wrapper, not the function under test.
    const entry='define i32 @main()';
    assert.equal(ir.split(entry).length,2);
    const ll=join(dir,'guest.ll'), c=join(dir,'driver.c');
    writeFileSync(ll,ir.replace(entry,'define i32 @fixture_unused_main()'));
    writeFileSync(c,driver);
    for(const opt of ['-O0','-O2']) {
      const exe=join(dir,'guest'+opt.slice(2));
      const cc=spawnSync('clang',['-Wno-override-module',opt,ll,c,'-o',exe],
        {encoding:'utf8',timeout:30000,cwd:dir});
      assert.ifError(cc.error);
      assert.equal(cc.status,0,cc.stderr);
      for(const [a,b] of cases) {
        const exact=a+b;
        const r=spawnSync(exe,[String(a),String(b)],{encoding:'utf8',timeout:10000,cwd:dir});
        assert.ifError(r.error);
        if(exact>=min && exact<=max) {
          assert.equal(r.status,0,`${opt} ${a}+${b}: ${r.stderr}`);
          assert.equal(r.stdout,String(exact)+'\n');
        } else {
          assert.equal(r.status,null,`${opt} ${a}+${b} should trap`);
          assert.ok(['SIGILL','SIGTRAP','SIGABRT'].includes(r.signal),String(r.signal));
          assert.equal(r.stdout,'');
        }
      }
    }
  } finally {rmSync(dir,{recursive:true,force:true});}
});
