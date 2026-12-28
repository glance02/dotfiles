# Vditor 主题多设备同步方案

**状态：设计草案。** 当前的 [build-vditor.cjs](./build-vditor.cjs) 已能编译主题。下文的自动配置、Profile 选择和依赖管理尚未实现。

## 目标

用 Git 同步主题源码，在每台设备上生成适用于本机的 CSS 引用。换用户名、换盘符或移动 dotfiles 仓库后，只需重新运行一次初始化命令。平时调整颜色或字体，只需重新编译 CSS。

以 VS Code 扩展 `zaaack.markdown-editor` 0.1.22 为例，它把 `markdown-editor.customCss` 的内容直接插入 Webview 的 `<style>` 标签。该字段没有展开 `~`、`${userHome}` 或 `${env:USERPROFILE}` 的逻辑。当前 Windows 设备使用的配置如下。

```json
{
  "markdown-editor.customCss": "@import url('/c%3A/Users/glance/.config/.crossnote/vditor.css');"
}
```

其中盘符和用户名只对当前设备有效。脚本应在本机生成这段内容，避免将它写进共享设置模板。

## 当前用法

先确保 `~/.config/.crossnote` 已链接到 dotfiles 仓库中的 `crossnote/.config/.crossnote`。在 PowerShell 中运行以下命令。

```powershell
node "$HOME/.config/.crossnote/build-vditor.cjs"
```

脚本读取 [style.less](./style.less) 的正文样式、[themes](./themes/) 中选用的配色和 [vditor.less](./vditor.less) 的编辑器适配规则，生成同目录下的 `vditor.css`。它优先使用 Easy LESS 扩展自带的编译器，找不到该扩展时尝试加载 `less`。当前脚本不会修改 VS Code 设置。

## 拟议的命令行接口

以下示例均在 `~/.config/.crossnote` 目录中执行。带参数的功能实现前，现有脚本会忽略这些参数，仅执行编译。

| 命令 | 预期行为 |
| --- | --- |
| `node build-vditor.cjs` | 只编译，保留现有行为 |
| `node build-vditor.cjs --apply` | 编译并更新 VS Code 默认配置 |
| `node build-vditor.cjs --apply --profile python` | 按名称查找并更新 python 配置 |
| `node build-vditor.cjs --apply --settings <文件路径>` | 直接指定本机 settings.json，适用于自定义安装位置 |

当前项目使用 **python** 配置。功能完成后，在新设备上先恢复 dotfiles 链接和 VS Code 配置，再安装依赖并运行带 `--profile python` 的命令。若 CSS 路径保持不变，后续只需运行无参数命令并重新打开 Markdown Editor。

## 实现步骤

### 1. 编译并确认主题文件

在本目录增加 `package.json`，声明 `less` 和 `jsonc-parser`，提交锁文件，方便新设备使用 `npm ci` 安装一致的依赖。优先使用项目依赖，避免依赖某个 VS Code 扩展的安装目录。

编译时可以用 `__dirname` 定位源码。生成引用时使用 `os.homedir()` 拼接约定路径，因为 Node.js 可能把脚本所在的符号链接解析为仓库真实路径。写入设置前，用 `fs.realpathSync` 核对两个路径指向同一个生成文件。若链接缺失或指向旧副本，报告路径并停止写入。

### 2. 生成 Webview 样式引用

下面是待集成的路径转换示例。以正斜杠分隔路径，按段编码空格、中文、井号和盘符中的冒号，保留目录分隔符。

```js
const os = require('node:os');
const path = require('node:path');

function themeImport() {
  const file = path.join(os.homedir(), '.config', '.crossnote', 'vditor.css');
  let pathname = file.split(path.sep).join('/');
  if (process.platform === 'win32') {
    if (!/^[A-Za-z]:\//.test(pathname)) {
      throw new Error('暂不支持网络共享路径，请使用本地盘符');
    }
    pathname = '/' + pathname[0].toLowerCase() + pathname.slice(1);
  }
  const url = pathname.split('/').map(encodeURIComponent).join('/');
  return "@import url('" + url + "');";
}
```

| 本机用户目录 | 预期 URL 路径 |
| --- | --- |
| `C:\Users\glance` | `/c%3A/Users/glance/.config/.crossnote/vditor.css` |
| `D:\Users\Li Ming` | `/d%3A/Users/Li%20Ming/.config/.crossnote/vditor.css` |
| `/home/glance` | `/home/glance/.config/.crossnote/vditor.css` |
| `/Users/glance` | `/Users/glance/.config/.crossnote/vditor.css` |

这种写法依赖当前插件设置的 Webview 基准地址和资源访问范围。路径转换正确不代表 Webview 一定能加载文件，需要在目标设备上实际打开文档验证。远程工作区、浏览器版 VS Code 和网络共享路径暂不在本方案的验证范围内。

### 3. 定位并更新 VS Code 设置

| 系统 | VS Code 稳定版本机用户目录 |
| --- | --- |
| Windows | `%APPDATA%\Code\User` |
| Linux | `${XDG_CONFIG_HOME:-~/.config}/Code/User` |
| macOS | `~/Library/Application Support/Code/User` |

默认配置使用用户目录下的 `settings.json`。命名配置通常使用 `profiles/<本机 ID>/settings.json`。查询本机 Profile 元数据时按名称匹配，不把当前电脑的 ID 写进脚本。若名称不存在、匹配不唯一或元数据格式变化，停止并提示使用 `--settings`，避免误改默认配置。`--profile` 与 `--settings` 互斥。

用 `jsonc-parser` 的 `modify` 和 `applyEdits` 做局部更新。配置键应传入 `['markdown-editor.customCss']`，保留键名中的点。保留现有注释、尾随逗号、缩进和其它设置。发现手写 CSS 时先报告冲突，避免覆盖。写入前备份原文件，确认磁盘内容没有发生并发变化，写入后重新解析核对。重复运行且内容相同时跳过写入。

### 4. 避免设备间同步冲突

如果使用 [VS Code Settings Sync](https://code.visualstudio.com/docs/configure/settings-sync)，将下面的键追加到已有忽略列表中，保留其它忽略项。建议先配置同步排除，再生成本机路径。

```json
{
  "settingsSync.ignoredSettings": [
    "markdown-editor.customCss"
  ]
}
```

这个设置只影响 VS Code 自带的同步。若 `settings.json` 本身是指向 Git 仓库的符号链接，直接写入仍会改变仓库内容。此时应让 dotfiles 保存共享模板，由初始化脚本在仓库外生成本机设置文件。确认部署方式之前，`--apply` 应提示并停止写入受 Git 跟踪的设置文件。

| 内容 | 管理方式 |
| --- | --- |
| `themes/`、`style.less`、`vditor.less`、编译脚本及依赖清单和锁文件 | 随 dotfiles 提交 |
| `node_modules/`、`vditor.css` | 建议本机生成，加入本目录的 .gitignore |
| `markdown-editor.customCss` | 每台设备独立生成 |

如果 `vditor.css` 已被 Git 跟踪，单独增加忽略规则不会取消跟踪。应在各设备都能独立编译后，再决定是否从版本控制中移除生成文件。

## 验收与回退

- 在两台用户名或盘符不同的设备上运行初始化命令，确认各自引用本机文件。同步设置后再次检查路径没有互相覆盖。
- 在 python 配置中打开 [test.md](./test.md)，分别检查即时渲染、所见即所得和分屏预览。确认宋体正文、居中一级标题、代码块和表格配色生效。
- 若主题未加载，使用 VS Code 的 Webview 开发者工具查看 `vditor.css` 请求地址和加载错误，再检查符号链接、文件权限和 CSS 规则优先级。
- 重复执行同一命令，确认设置文件没有额外改动。模拟编译失败和 Profile 不存在，确认原有配置保持不变。
- 回退时只恢复备份中的 `markdown-editor.customCss` 原值。若原来没有该键，删除新增键即可，避免覆盖之后修改的其它配置。
