import test,{after} from 'node:test';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {spawnSync} from 'node:child_process';
import {cpSync,mkdirSync,mkdtempSync,readFileSync,readdirSync,rmSync,writeFileSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';

const script=fileURLToPath(new URL('../scripts/regen-guests.sh',import.meta.url));
const ID='a'.repeat(64),OLD='b'.repeat(64);

const sha=text=>createHash('sha256').update(text).digest('hex');

// A stand-in axp: writes an old and a new generation the way the real one does.
// All tests share one file, because macOS scans each new executable it runs.
const tools=mkdtempSync(join(tmpdir(),'regen-axp-'));
after(()=>rmSync(tools,{recursive:true,force:true}));
const axp=join(tools,'axp');
writeFileSync(axp,`#!/usr/bin/env bash
set -eu
[ "$1 $3" = "compile --out" ]; app="$(basename "$2")"; out="$4"
[ "$app" != "$FAKE_FAIL_ON" ] || { echo "axp: error: no" >&2; exit 1; }
for id in ${OLD} ${ID}; do
  mkdir -p "$out/generations/$app/$id"
  printf 'old %s' "$app" > "$out/generations/$app/$id/$app.ll"
done
printf 'new %s' "$app" > "$out/generations/$app/${ID}/$app.ll"
printf '{\\n  "irSha256": "%s"\\n}\\n' "$FAKE_SUM" > "$out/generations/$app/${ID}/$app.provenance.json"
printf '%s' "$FAKE_CURRENT" > "$out/$app.current"
`,{mode:0o755});

function regen({current=`atto-xp-generation-v1\n${ID}\n`,sum=sha('new one'),failOn=''},apps){
  const root=mkdtempSync(join(tmpdir(),'regen guests '));
  try{
    mkdirSync(join(root,'scripts'));mkdirSync(join(root,'guest'));
    cpSync(script,join(root,'scripts/regen-guests.sh'));
    for(const app of ['one','two']){
      mkdirSync(join(root,'apps',app),{recursive:true});
      writeFileSync(join(root,'apps',app,'main.atto'),'');
      writeFileSync(join(root,'guest',app+'.ll'),'committed');
    }
    const run=spawnSync('bash',[join(root,'scripts/regen-guests.sh'),...apps],
      {env:{...process.env,AXP:axp,FAKE_CURRENT:current,FAKE_SUM:sum,FAKE_FAIL_ON:failOn},encoding:'utf8'});
    const guest=Object.fromEntries(readdirSync(join(root,'guest')).sort()
      .map(name=>[name,readFileSync(join(root,'guest',name),'utf8')]));
    let left=[];try{left=readdirSync(join(root,'.build'));}catch{}
    assert.deepEqual(left,[],'temporary build output must be removed');
    return {status:run.status,stderr:run.stderr,guest};
  }finally{rmSync(root,{recursive:true,force:true});}
}
const untouched={'one.ll':'committed','two.ll':'committed'};

test('regen installs the recorded generation as flat files, for the named app only',()=>{
  const {status,stderr,guest}=regen({},['one']);
  assert.equal(status,0,stderr);
  assert.deepEqual(Object.keys(guest),['one.ll','one.provenance.json','two.ll']);
  assert.equal(guest['one.ll'],'new one');
  assert.equal(guest['two.ll'],'committed');
});
for(const [name,options,apps,message] of [
  ['a later app fails to compile',{failOn:'two'},['one','two'],/axp: error/],
  ['the IR does not match its provenance',{sum:'c'.repeat(64)},['one'],/does not match/],
  ['the selector format is unknown',{current:`other-v2\n${ID}\n`},['one'],/unexpected one\.current/],
  ['the selector is not a digest',{current:'atto-xp-generation-v1\n../../x\n'},['one'],/unexpected one\.current/],
  ['the selector is cut short',{current:'atto-xp-generation-v1'},['one'],/unreadable one\.current/],
  ['the app does not exist',{},['three'],/no such app/],
  ['no app is named',{},[],/at least one app/],
]) test('regen leaves guest/ alone when '+name,()=>{
  const {status,stderr,guest}=regen(options,apps);
  assert.notEqual(status,0);
  assert.match(stderr,message);
  assert.deepEqual(guest,untouched);
});
