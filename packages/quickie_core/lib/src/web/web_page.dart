/// The single page served to a browser during a browser transfer.
library;

import 'dart:convert';

import 'web_strings.dart';

/// The page in [lang] (see [pickWebLanguage]); English for anything unknown.
String webPageHtml({required String deviceName, required String token, String lang = 'en'}) {
  if (!kWebLanguages.contains(lang)) lang = 'en';
  final t = webStrings(lang);
  final name = const HtmlEscape().convert(deviceName);
  final dir = kWebRtl.contains(lang) ? 'rtl' : 'ltr';
  // Strings the script needs, as a JSON object; "<" is escaped so no value
  // can close the script element.
  final js = jsonEncode({
    for (final k in ['none', 'save', 'waiting', 'sent', 'failed']) k: t[k],
  }).replaceAll('<', r'<');
  final options = [
    for (final code in kWebLanguages)
      '<option value="$code"${code == lang ? ' selected' : ''}>${kWebLanguageNames[code]}</option>',
  ].join();
  return '''<!doctype html>
<html lang="$lang" dir="$dir"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Quickie · $name</title>
<style>
:root{--blue:#1F6BFF;--deep:#1552D8;--ink:#111827;--muted:#6B7280;--bg:#F3F5FA;--green:#22C55E;--line:#E5E7EB}
*{box-sizing:border-box}body{margin:0;font-family:"Plus Jakarta Sans",system-ui,-apple-system,Segoe UI,Roboto,"Noto Sans","Noto Sans Bengali","Noto Sans Devanagari","Noto Nastaliq Urdu",sans-serif;background:var(--bg);color:var(--ink)}
header{background:linear-gradient(135deg,var(--blue),var(--deep));color:#fff;padding:28px 20px 60px}
.wrap{max-width:720px;margin:0 auto}
.top{display:flex;align-items:center;justify-content:space-between;gap:12px}
.logo{display:flex;align-items:center;gap:10px;font-weight:800;font-size:20px}
.logo i{width:34px;height:34px;border-radius:10px;background:#fff;display:grid;place-items:center;color:var(--blue);font-style:normal;font-size:20px}
select{background:rgba(255,255,255,.18);color:#fff;border:1px solid rgba(255,255,255,.35);border-radius:999px;padding:6px 12px;font:inherit;font-size:13px;font-weight:700}
select option{color:var(--ink)}
h1{font-size:26px;margin:18px 0 6px;font-weight:800}header p{margin:0;opacity:.85}
main{margin-top:-40px;padding:0 16px 40px}
.card{background:#fff;border-radius:20px;padding:20px;margin-bottom:16px;box-shadow:0 6px 24px rgba(17,24,39,.06)}
h2{font-size:16px;margin:0 0 12px;font-weight:800}
.drop{display:block;border:2px dashed #C7D2FE;border-radius:16px;padding:28px;text-align:center;color:var(--muted);cursor:pointer;transition:.15s}
.drop.over{background:#EEF3FF;border-color:var(--blue);color:var(--blue)}
.btn{display:inline-block;background:var(--blue);color:#fff;border:0;border-radius:999px;padding:12px 22px;font-weight:700;font-size:15px;cursor:pointer;text-decoration:none}
.row{display:flex;align-items:center;gap:12px;padding:10px 0;border-top:1px solid var(--line)}.row:first-child{border-top:0}
.ico{width:40px;height:40px;border-radius:12px;background:#EEF3FF;display:grid;place-items:center;color:var(--blue);font-weight:800;font-size:12px;flex:none}
.grow{flex:1;min-width:0}.nm{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.sz{color:var(--muted);font-size:13px}
.bar{height:6px;background:#E5E7EB;border-radius:9px;overflow:hidden;margin-top:6px}.bar b{display:block;height:100%;background:var(--blue);width:0}
.ok{color:var(--green);font-weight:700;font-size:13px}.bad{color:#DC2626;font-weight:700;font-size:13px}
.empty{color:var(--muted);font-size:14px}
.get{display:flex;gap:12px;align-items:center;background:#EEF3FF;border-radius:16px;padding:14px;font-size:14px}
</style></head><body>
<header><div class="wrap"><div class="top"><div class="logo"><i>&#9889;</i>Quickie</div>
<select id="lang" aria-label="${t['language']}">$options</select></div>
<h1>${t['connectedTo']!.replaceAll('{name}', name)}</h1><p>${t['intro']}</p></div></header>
<main class="wrap">
<section class="card"><h2>${t['download']}</h2><div id="files" class="empty">${t['loading']}</div></section>
<section class="card"><h2>${t['send']}</h2>
<label class="drop" id="drop"><input id="pick" type="file" multiple hidden>
<div style="font-size:15px;font-weight:700">${t['drop']}</div><div style="margin:6px 0 14px">${t['or']}</div><span class="btn">${t['choose']}</span></label>
<div id="ups" style="margin-top:12px"></div></section>
<div class="get">&#9889; <span>${t['getQuickie']}</span></div>
</main>
<script>
const base='/$token';const T=$js;
document.getElementById('lang').addEventListener('change',e=>{location.search='?lang='+e.target.value});
function fmt(n){if(n<1024)return n+' B';const u=['KB','MB','GB','TB'];let i=-1;do{n/=1024;i++}while(n>=1024&&i<3);return n.toFixed(n<10?1:0)+' '+u[i]}
function ext(n){const d=n.lastIndexOf('.');return d<0?'FILE':n.slice(d+1,d+5).toUpperCase()}
function esc(s){const d=document.createElement('div');d.textContent=s;return d.innerHTML}
async function load(){try{const r=await fetch(base+'/files');const f=await r.json();const el=document.getElementById('files');
if(!f.length){el.className='empty';el.textContent=T.none;return}
el.className='';el.innerHTML=f.map(x=>'<div class="row"><div class="ico">'+esc(ext(x.name))+'</div><div class="grow"><div class="nm">'+esc(x.name.split('/').pop())+'</div><div class="sz">'+fmt(x.size)+'</div></div><a class="btn" href="'+base+'/file/'+x.i+'" download>'+esc(T.save)+'</a></div>').join('')}catch(e){}}
load();setInterval(load,4000);
const drop=document.getElementById('drop'),pick=document.getElementById('pick'),ups=document.getElementById('ups');
['dragenter','dragover'].forEach(e=>drop.addEventListener(e,ev=>{ev.preventDefault();drop.classList.add('over')}));
['dragleave','drop'].forEach(e=>drop.addEventListener(e,ev=>{ev.preventDefault();drop.classList.remove('over')}));
drop.addEventListener('drop',ev=>send([...ev.dataTransfer.files]));
pick.addEventListener('change',()=>{send([...pick.files]);pick.value=''});
let queue=Promise.resolve();
function send(files){files.forEach(f=>{const row=document.createElement('div');row.className='row';
row.innerHTML='<div class="ico">'+esc(ext(f.name))+'</div><div class="grow"><div class="nm">'+esc(f.name)+'</div><div class="sz">'+fmt(f.size)+' &middot; <span class="st">'+esc(T.waiting)+'</span></div><div class="bar"><b></b></div></div>';
ups.prepend(row);queue=queue.then(()=>up(f,row))})}
function up(f,row){return new Promise(res=>{const x=new XMLHttpRequest();const st=row.querySelector('.st'),b=row.querySelector('b');
x.open('PUT',base+'/upload?name='+encodeURIComponent(f.name));
x.upload.onprogress=e=>{if(e.lengthComputable){const p=Math.round(e.loaded/e.total*100);b.style.width=p+'%';st.textContent=p+'%'}};
x.onload=()=>{if(x.status==200){b.style.width='100%';st.outerHTML='<span class="ok">'+esc(T.sent)+'</span>'}else{st.outerHTML='<span class="bad">'+esc(T.failed)+'</span>'}res()};
x.onerror=()=>{st.outerHTML='<span class="bad">'+esc(T.failed)+'</span>';res()};x.send(f)})}
</script></body></html>''';
}
