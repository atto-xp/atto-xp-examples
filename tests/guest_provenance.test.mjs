import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';

// volume, theme, slider and greeting were compiled by a newer axp, which writes schema /3.
const schemas={counter:1,navigation:1,volume:3,theme:3,slider:3,greeting:3};
// A legacy /1 manifest is an integrity assertion, not proof of an official
// compiler execution, UI-thread handling, or iOS/Android device validation.
for (const app of Object.keys(schemas)) {
  test(app+' committed LLVM IR matches its recorded integrity digest',()=>{
    const manifest=JSON.parse(readFileSync(new URL('../guest/'+app+'.provenance.json',import.meta.url),'utf8'));
    const ir=readFileSync(new URL('../guest/'+app+'.ll',import.meta.url));
    assert.equal(manifest.schema,'attolang.atto-xp.guest-provenance/'+schemas[app]);
    assert.equal(manifest.app,app);
    assert.equal(manifest.compilerBackend,'llvm');
    for(const key of ['compilerSourceCommit','compilerBinarySha256','sourceSha256','irSha256'])
      assert.match(manifest[key],/^[0-9a-f]{40}$|^[0-9a-f]{64}$/,key+' must be a complete digest');
    assert.match(manifest.compilerSourceCommit,/^[0-9a-f]{40}$/);
    for(const key of ['compilerBinarySha256','sourceSha256','irSha256'])
      assert.match(manifest[key],/^[0-9a-f]{64}$/);
    assert.equal(createHash('sha256').update(ir).digest('hex'),manifest.irSha256,
      'committed LLVM IR changed without updating compiler provenance');
  });
}
