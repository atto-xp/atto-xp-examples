import {types} from 'node:util';
/* Host-only reference reducer. Never interprets or compiles .atto. */
export function reduce(current,action) {
  if(!Number.isSafeInteger(current) || current < -1000000 || current > 1000000)
    return {ok:false,error:'count outside bounded state'};
  switch(action) {
    case 1: return current===1000000 ?
      {ok:false,error:'counter upper bound'} : {ok:true,value:current+1};
    case 2: return current===-1000000 ?
      {ok:false,error:'counter lower bound'} : {ok:true,value:current-1};
    case 3: return {ok:true,value:0};
    default: return {ok:false,error:'unknown action'};
  }
}
/** Atomic host-reference action sequence over ordinary local arrays. Invalid
 * suffixes return the original value. Reject proxies and decorated arrays before
 * interpreting actions. This has no native UI side effects and is not .atto execution. */
export function reduceBatch(current, actions) {
  if(types.isProxy(actions) || !Array.isArray(actions) || Object.getPrototypeOf(actions)!==Array.prototype ||
     actions.length===0 || actions.length>256)
    return {ok:false,error:'action quota',value:current};
  const ds=Object.getOwnPropertyDescriptors(actions);
  if(Reflect.ownKeys(ds).length!==actions.length+1)
    return {ok:false,error:'sparse or decorated actions',value:current};
  let value=current;
  for(let i=0;i<actions.length;i++) {
    if(!ds[i] || !Object.hasOwn(ds[i],'value'))
      return {ok:false,error:'action accessor',value:current};
    const result=reduce(value,ds[i].value);
    if(!result.ok)
      return {ok:false,error:result.error,index:i,value:current};
    value=result.value;
  }
  return {ok:true,value};
}
export function canDispatch(sceneAlive,generationCurrent,pending,quota) {
  return sceneAlive===true && generationCurrent===true &&
    Number.isSafeInteger(pending) && Number.isSafeInteger(quota) &&
    pending>=0 && quota>0 && pending<quota;
}
