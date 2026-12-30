'use strict';
function designEngine(kernel,recipes){
 const modes={work:[8,3,1],mobile:[5,5,3],start:[3,5,2],showcase:[3,9,5]};
 function decode(raw){
  if(!Array.isArray(raw))throw Error('Expected a list');
  return raw.slice(-160).filter(v=>v&&typeof v==='object'&&Number.isSafeInteger(v.at)&&v.at>=0&&v.at<8640000000000000&&
    ['work','mobile','start','showcase'].includes(v.context)&&['x','y','q','z','tie','a','b','u','v','p','r'].includes(v.winner)&&
    ['xy','zq','xz','yq','xq','yz','ab','uv','pr'].includes(v.pair)&&[...v.pair,'tie'].includes(v.winner)&&
    ['relay','tide','custom','fold','kiln'].includes(v.task)&&[0,1,2].includes(v.stage)&&
    ['clarity','craft','space','action','neutral'].includes(v.reason)&&
    Array.isArray(v.scores)&&v.scores.length===2&&v.scores.every(n=>Number.isInteger(n)&&n>=0&&n<=10))
   .map(v=>({at:v.at,task:v.task,pair:v.pair,stage:v.stage,context:v.context,winner:v.winner,reason:v.reason,scores:v.scores,strong:!!v.strong,revealed:!!v.revealed}));
 }
 // Only an explicit reason on a blind, non-tied choice is a preference.
 // A score never causes code, installation or editing of the skill.
 function weights(log,context){
  let w={clarity:10,craft:10,space:10,action:10};
  for(let v of decode(log)){
   if(v.context!==context||v.winner==='tie'||v.reason==='neutral'||v.revealed)continue;
   for(let key in w){
    w[key]=kernel.learn_weight(w[key],Number(key===v.reason),Number(v.strong));
   }
  }
  return w;
 }
 function choose(context,axes,log,focus=''){
  if(!Object.hasOwn(modes,context))throw Error('Unknown context');
  axes=axes||modes[context];
  if(axes.length!==3||!axes.every(x=>Number.isInteger(x)&&x>=0&&x<=10))throw Error('axes 0–10');
  const w=weights(log,context);
  const mode=Object.keys(modes).indexOf(context);
  const selected=r=>r.group===focus||('id'+r.id)===focus;
  const ranked=recipes.map(r=>{
    const preference=Object.keys(w)[kernel.preference_for(r.id)];
    const score=kernel.pick_score(r.id,mode,...axes,w[preference],Number(selected(r)));
    return {...r,score,stage:kernel.stage_for(r.id)};
  }).filter(r=>r.score>=0).sort((a,b)=>b.score-a.score||b.date.localeCompare(a.date)||a.id-b.id);
  const picks=[0,1,2,3].map(index=>ranked.find(r=>r.stage===index));
  if(context==='mobile')picks[1]=ranked.find(r=>r.group==='native');
  const requested=ranked.find(selected);
  if(requested)picks[requested.stage]=requested;
  if(!picks.every(Boolean))throw Error('Missing recipe or mismatched Love kernel');
  return {context,axes,weights:w,picks};
 }
 return {modes,choose,decode,weights};
}
if(typeof module!=='undefined')module.exports=designEngine;
