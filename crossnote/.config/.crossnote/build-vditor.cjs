// Compile the current MPE body and palette for zaaack.markdown-editor.
const fs = require('node:fs');
const path = require('node:path');
const ext = path.join(require('node:os').homedir(), '.vscode', 'extensions');
const easy = fs.readdirSync(ext).filter(x => x.startsWith('mrcrowl.easy-less-')).sort((a,b)=>a.localeCompare(b,'en',{numeric:true})).pop();
const less = require(easy ? path.join(ext,easy,'node_modules','less') : 'less');
const mpe = fs.readFileSync(path.join(__dirname,'style.less'),'utf8');
const marker = '.markdown-preview.markdown-preview {';
const start = mpe.indexOf(marker);
const end = mpe.indexOf('\n}',start);
if(start<0 || end<0) throw Error('MPE body rules not found');
const body = mpe.slice(start+marker.length,end)
  .replace(/^\s*\.token\.[^\n]+/gm,'')
  .replace(/(\bfont-family:[^;]+);/g,'$1 !important;');
const source = mpe.slice(0,start) + '#app .vditor-reset {\n'+ body + '\n.vditor-overrides();\n}\n' +
  fs.readFileSync(path.join(__dirname,'vditor.less'),'utf8');
less.render(source,{paths:[__dirname]}).then(({css})=>{
  for(const rule of ['#app .vditor-reset h1','font-family: "宋体"','--toolbar-background-color','.hljs-keyword','vditor-sv'])
    if(!css.includes(rule)) throw Error('Missing: '+rule);
  if(/@import|\.markdown-preview|<\/style/i.test(css)) throw Error('Unexpected CSS');
  const target = path.join(__dirname,'vditor.css');
  fs.writeFileSync(target,css);
  console.log(target,css.length);
});
