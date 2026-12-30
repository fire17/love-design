import json,hashlib,re,base64
from pathlib import Path as P
w=P(__file__).resolve().parent;D=w.parent;s=D/'skill/love-design'
def data(p):return json.dumps(json.loads(p.read_text()),ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c').replace('\u2028',r'\u2028').replace('\u2029',r'\u2029')
js="'use strict';\n"
for n,p in [('samples',D/'bench/cases.json'),('kiln',D/'bench/native.json'),('cards',s/'references/recipes.json'),('index',D/'research/index.json'),('bench',D/'bench/measurements.json')]:
 js+='const '+n+'='+data(p)+';\n'
js+="const wasm='"+base64.b64encode((s/'scripts/taste.wasm').read_bytes()).decode()+"';\n"+(s/'scripts/engine.js').read_text()+'\n'+(w/'studio.js').read_text()
def tag(code):
 return "'sha256-"+base64.b64encode(hashlib.sha256(code.encode()).digest()).decode()+"'"
hashes=[tag(js)]
for case in json.loads((D/'bench/cases.json').read_text()).values():
 for script in re.findall(r'<script>(.*?)</script>',case,re.S):
  hashes.append(tag(script))
assert len(hashes)==27 and '</script' not in js
(D/'docs/index.html').write_text((w/'studio.html').read_text().replace('HASHES',' '.join(hashes)).replace('LOGIC',js))
