// Print the local Markdown Editor setting without changing VS Code settings.
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const file = path.join(os.homedir(), '.config', '.crossnote', 'vditor.css');
fs.accessSync(file, fs.constants.R_OK);
let pathname = file.split(path.sep).join('/');
if (process.platform === 'win32') {
  if (!/^[a-z]:\//i.test(pathname)) throw Error('请使用本地盘符路径');
  pathname = '/' + pathname[0].toLowerCase() + pathname.slice(1);
}
const url = pathname.split('/').map(encodeURIComponent).join('/').replaceAll("'", '%27');
console.log(`"markdown-editor.customCss": "@import url('${url}');"`);
