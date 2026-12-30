// Optional Markdown Editor Webview enhancement. No changes to Markdown or settings.
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const { createHash } = require('node:crypto');

// Resolve the language at Vditor's render call, including repeated renders
// where the code element already has the "hljs" class.
function dotfilesCodeLanguage(hljs, code) {
  const lang = code.className.split(/\s+/).find(c => c.startsWith('language-'))?.slice(9).toLowerCase() || '';
  const ps = /^(powershell|ps1|pwsh|ps|powershell-core)$/.test(lang);
  // Keep Shell Session's prompt/output distinction for terminal transcripts.
  if (lang === 'shell' && /^\s*[\w@~./-]*[$%>] /m.test(code.textContent)) return lang;
  if (!ps && !/^(bash|sh|zsh|shell|shellscript)$/.test(lang)) return lang;
  const base = ps ? 'powershell' : 'bash';
  const name = 'dotfiles-' + base;
  if (hljs.getLanguage(name)) return name;
  const native = hljs.getLanguage(base);
  if (!native?.rawDefinition) return lang;
  const grammar = native.rawDefinition();
  grammar.aliases = [];

  // Match the command position, not a list of executable names. Never consume
  // quoted text or comments here: the original grammar handles those modes.
  const start = /(?:^|&&?|\|\|?|;|\{(?=[ \t]))[ \t]*/;
  const prefix = ps ? /(?:\.[ \t]+)?/ :
    /(?:(?:sudo|env|exec|command|nohup|time)[ \t]+|[A-Za-z_]\w*=[\w./:+-]+[ \t]+)*/;
  const end = /(?=$|[\s;|&<>)}])/;
  const word = /[a-zA-Z][\w-]*/;
  const space = /[ \t]+/;
  const command = ps
    ? /(?:[a-z]:[\\/]|\\\\|~?[\\/]|\.\.?[\\/])?[\w.][\w./\\-]*/
    : /(?:~?\/|\.\.?\/)?[\w.][\w./-]*/;
  const keywords = (...lists) => new Set(lists.flat().filter(Boolean)
    .flatMap(s => s.split(/\s+/)).map(s => s.split('|')[0].toLowerCase()));
  const reserved = keywords(grammar.keywords.keyword, grammar.keywords.literal);
  const builtins = keywords(grammar.keywords.built_in);
  for (const key of ps ? ['function', 'class', 'enum', 'using', 'configuration', 'workflow'] :
    ['function', 'select', 'until', 'coproc']) reserved.add(key);
  if (!ps) {
    // Bash's default list includes Zsh words such as "clone" and "log".
    // Only apply those colors at command positions, never to plain arguments.
    grammar.keywords.built_in = [];
  }
  const skipReserved = (m, response) => {
    const key = ps ? m[3].toLowerCase() : m[3];
    if (reserved.has(key) || /^\d+$/.test(key)) {
      response.ignoreMatch();
    }
  };
  // Only CLIs with a verb syntax get subcommand colors. Plain arguments to
  // commands such as echo, cat and cd remain plain, even if they look like verbs.
  const cli = /(?:git|gh|scoop|winget|choco|npm|pnpm|yarn|bun|pip3?|pipx|uv|poetry|conda|mamba|cargo|rustup|go|docker|podman|kubectl|helm|systemctl|brew|apt(?:-get)?|dnf|yum|snap|flatpak|dotnet|dotbot|ya|rclone|tmux)/;
  const group = /(?=(?:ya[ \t]+pkg|git[ \t]+(?:remote|submodule|worktree|stash)|scoop[ \t]+bucket|docker[ \t]+(?:compose|image|container|volume|network)|gh[ \t]+(?:pr|repo|issue)|conda[ \t]+env|uv[ \t]+(?:pip|tool))[ \t])/;
  const rules = [
    { match: [start, prefix, group, word, space, word, space, word, end],
      scope: { 2: 'meta', 4: 'title', 6: 'keyword', 8: 'built_in' } },
    { match: [start, prefix, cli, space, word, end], scope: { 2: 'meta', 3: 'title', 5: 'keyword' } },
    { match: [start, prefix, command, end], scope: { 2: 'meta', 3: 'built_in' },
      'on:begin': (m, response) => {
        skipReserved(m, response);
        const builtin = ps ? builtins.has(m[3].toLowerCase()) || /^[a-z]+-[a-z]\w*$/i.test(m[3]) : builtins.has(m[3]);
        if (!builtin) response.ignoreMatch();
      } },
    { match: [start, prefix, command, end], scope: { 2: 'meta', 3: 'title' }, 'on:begin': skipReserved },
    { match: /(?:https?|ssh|ftp):\/\/[^\s"'<>|;)]+|git@[\w.-]+:[\w./-]+/, scope: 'link' },
    { match: /(?<=[ \t=])(?:[A-Za-z]:[\\/]|\\\\|~?[\\/]|[\w.-]+[\\/])[\w./\\-]+/, scope: 'string' }
  ];
  if (ps) {
    rules.push({ match: /(?<=::|\.)[A-Za-z_]\w*(?=\s*\()/, scope: 'title' });
    // A hyphen inside a package name is not a PowerShell switch.
    for (const rule of grammar.contains.flatMap(m => m.variants || [])) {
      if (rule.className === 'literal' && rule.begin?.source === /(-){1,2}[\w\d-]+/.source) {
        rule.begin = /(?<![\w.])-{1,2}[\w-]+/;
      }
    }
  } else {
    rules.push(
      { match: /(?<=[ \t])--?[a-zA-Z][\w-]*/, scope: 'params' },
      { match: /\b[A-Za-z_]\w*(?==[^=]|=$)/, scope: 'variable' }
    );
  }
  grammar.contains.unshift(...rules);
  hljs.registerLanguage(name, () => grammar);
  return name;
}

if (require.main !== module) {
  module.exports = dotfilesCodeLanguage;
  return;
}

const [action, directory] = process.argv.slice(2);
if (!['--apply', '--remove'].includes(action)) {
  throw Error('用法：node shell-highlight.cjs --apply | --remove [插件目录]');
}
const root = directory || path.join(os.homedir(), '.vscode', 'extensions', 'zaaack.markdown-editor-0.1.22');
const pkg = JSON.parse(fs.readFileSync(path.join(root, 'package.json'), 'utf8'));
if (pkg.publisher !== 'zaaack' || pkg.name !== 'markdown-editor' || pkg.version !== '0.1.22') {
  throw Error('仅验证过 zaaack.markdown-editor 0.1.22，已停止。');
}
const file = path.join(root, 'media', 'dist', 'main.js');
const current = fs.readFileSync(file, 'utf8');
const marker = '\n/* dotfiles-shell-highlight */\n';
const index = current.indexOf(marker);
const entry = 'var S=W.className.replace("language-","");if(window.hljs.getLanguage(S)';
const patched = 'var S=dotfilesCodeLanguage(window.hljs,W);if(window.hljs.getLanguage(S)';
const original = index < 0 ? current : current.slice(0, index).replace(patched, entry);
const digest = text => createHash('sha256').update(text).digest('hex');
const header = marker + '// ' + digest(original) + '\n';
if (index >= 0 && (!current.startsWith(header, index) || !current.endsWith('\n/* end-dotfiles-shell-highlight */\n'))) {
  throw Error('插件文件已发生其他变化，已停止。');
}
if (original.split(entry).length !== 2 || !original.includes('window.hljs.highlight(')) {
  throw Error('插件高亮入口不匹配，已停止。');
}
const extra = header + dotfilesCodeLanguage + '\n/* end-dotfiles-shell-highlight */\n';
const next = action === '--apply' ? original.replace(entry, patched) + extra : original;
if (next !== current) {
  const temp = file + '.dotfiles-' + process.pid;
  fs.writeFileSync(temp, next, { flag: 'wx' });
  fs.renameSync(temp, file);
  console.log(action === '--apply' ? '已应用，请重新打开 Markdown Editor。' : '已撤销，请重新打开 Markdown Editor。');
} else {
  console.log('无需修改。');
}
