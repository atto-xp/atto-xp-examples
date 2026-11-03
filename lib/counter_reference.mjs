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
export function canDispatch(sceneAlive,generationCurrent,pending,quota) {
  return sceneAlive===true && generationCurrent===true &&
    Number.isSafeInteger(pending) && Number.isSafeInteger(quota) &&
    pending>=0 && quota>0 && pending<quota;
}
