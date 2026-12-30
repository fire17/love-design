"""Emit bounded numerical Love decisions from the local recipe catalog. No text interpolation from prompts."""
from pathlib import Path as P
import json
here=P(__file__).resolve().parent
cards=json.loads((here.parent/'skill/love-design/references/recipes.json').read_text())
stage=[['story'],['native','contract','components','canvas','loop'],['craft','icon','motion','surface','depth'],['review','inspect']]
preference=[['story','contract'],['craft','icon','motion','surface','depth'],['components','canvas'],['native','review','inspect','loop']]
def family(arr,g):return next(i for i,row in enumerate(arr) if g in row)
s='namespace taste\n'
for f,t in [('stage_for',stage),('preference_for',preference)]:
 s+=f'\n@export("{f}")\npub fn {f}(key: i32) -> i32 {{\n'
 for i,c in enumerate(cards):s+='    if key == %d { return %d }\n'%(i,family(t,c['group']))
 s+='    -1\n}\n'
s+='''
@export("pick_score")
pub fn pick_score(key: i32, mode: i32, den: i32, nov: i32, mov: i32, pref: i32, requested: i32) -> i32 {
    if mode < 0 || mode > 3 || den < 0 || den > 10 || nov < 0 || nov > 10 || mov < 0 || mov > 10 { return -1 }
    let extra = if requested == 1 { 7 } else { 0 }
'''
for i,c in enumerate(cards):
 if i!=c['id'] or len(c['axes'])!=3 or not all(type(x)==int and 0<=x<=10 for x in c['axes']):raise ValueError(i)
 g=c['group']
 cond=' || '.join('mode == '+str(j) for j,m in enumerate(['work','mobile','start','showcase']) if m in c['contexts'])
 s+='    if key == %d {\n'%i
 if g=='motion':s+='        if mov < 3 { return -1 }\n'
 if g=='depth':s+='        if mov < 5 || mode != 3 { return -1 }\n'
 s+='        let match_points = if '+cond+' { 13 } else { 0 }\n'
 s+='        return fit_score(%d,delta(den,%d),delta(nov,%d),delta(mov,%d),match_points + extra,pref)\n    }\n'%({'S':76,'A':70,'B':66,'C':54}[c['tier']],*c['axes'])
s+='    -1\n}\n'
(here/'taste/catalog.blood').write_text(s)
