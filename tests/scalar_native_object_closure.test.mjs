import test from 'node:test';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {compileAttoScalar} from '../tools/llvm_scalar_compiler.mjs';

function command(program,args,cwd){
 const r=spawnSync(program,args,{cwd,encoding:'utf8',timeout:30000});
 assert.ifError(r.error);assert.equal(r.status,0,r.stderr);
 return r.stdout;
}
test('generated closed scalar guest object has no unresolved imports and links natively',()=>{
 const dir=mkdtempSync(join(tmpdir(),'attoxp-scalar-closure-'));
 try{
  const source='pub fnc leaf(int x): int { return x + 2; }\n'
    +'pub fnc half(int x): int { return x / 2; }\n'
    +'pub fnc top(int x): int { const y = leaf(x); return half(y); }\n'
    +'pub fnc main(): int { return top(82); }';
  const ll=join(dir,'guest.ll'),control=join(dir,'control.c'),controlObj=join(dir,'control.o');
  writeFileSync(ll,compileAttoScalar(source));
  // Nonvacuity of the symbol inspection: ordinary separately compiled
  // C code calling an external host function must expose an import.
  writeFileSync(control,'extern void fixture_external(void); void control(void){fixture_external();}\n');
  command('clang',['-O0','-c',control,'-o',controlObj],dir);
  assert.match(command('nm',['-u',controlObj],dir),/fixture_external/);
  for(const opt of ['-O0','-O2']){
   const object=join(dir,'guest'+opt.slice(2)+'.o'),exe=join(dir,'guest'+opt.slice(2));
   command('clang',['-Wno-override-module',opt,'-x','ir','-c',ll,'-o',object],dir);
   const symbols=command('nm',['-u',object],dir);
   assert.equal(symbols.trim(),'','unexpected unresolved guest object imports: '+symbols);
   command('clang',[object,'-o',exe],dir);
   const r=spawnSync(exe,[],{cwd:dir,encoding:'utf8',timeout:10000});
   assert.ifError(r.error);assert.equal(r.status,42,r.stderr);
   assert.equal(r.signal,null);assert.equal(r.stdout,'');
  }
 }finally{rmSync(dir,{recursive:true,force:true});}
});
