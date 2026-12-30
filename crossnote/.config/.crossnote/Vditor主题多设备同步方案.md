# Markdown Editor 主题多设备同步

Git 同步主题源码和编译好的 [vditor.css](./vditor.css)。Dotbot 将本目录链接到 `~/.config/.crossnote`。每台设备在自己的 VS Code 用户设置中保存本机 CSS 路径。

## 每台设备首次配置

1. 确认 Dotbot 已创建链接，且 `~/.config/.crossnote/vditor.css` 存在。
2. 如果启用了 VS Code Settings Sync，先在设置界面搜索 `markdown-editor.customCss`，通过该项的齿轮菜单取消同步。也可以将 `"markdown-editor.customCss"` 追加到已有的 `settingsSync.ignoredSettings` 数组中。
3. 在本机终端运行以下命令。脚本只输出一行配置，不修改设置。需要 Node.js，无需安装 npm 依赖。

   ```sh
   node "$HOME/.config/.crossnote/setup-vditor.cjs"
   ```

4. 切换到使用 Markdown Editor 的 VS Code 配置文件（例如 `python`），运行 `Preferences: Open User Settings (JSON)`。将输出粘贴到最外层对象中，按需补逗号。已有同名设置时，替换原来的主题引用，保留其他手写样式。
5. 重新用 Markdown Editor 打开 [test.md](./test.md)，检查一级标题是否居中、代码块配色是否生效。

例如，Windows 和 macOS 上的输出分别可能是下面两行。每台设备只使用自己生成的那一行。

```jsonc
// Windows
"markdown-editor.customCss": "@import url('/c%3A/Users/glance/.config/.crossnote/vditor.css');"

// macOS
"markdown-editor.customCss": "@import url('/Users/glance/.config/.crossnote/vditor.css');"
```

## 日常更新

**修改主题的设备**在编辑 LESS 后运行编译脚本，将源码和生成的 `vditor.css` 一起提交并推送到 Git。

```sh
node "$HOME/.config/.crossnote/build-vditor.cjs"
```

**其他设备**在 dotfiles 仓库执行 `git pull`，然后重新打开 Markdown Editor。无需重新编译或修改设置。只有本机用户目录路径变化时才需要重新生成引用。

## 可选的 Shell 命令高亮

Markdown Editor 0.1.22 使用的 Highlight.js 11.7.0 不认识 `zsh`，也不会标记部分命令和路径。[shell-highlight.cjs](./shell-highlight.cjs) 修改插件 `media/dist/main.js` 中选择高亮语言的调用，给 Bash 和 PowerShell 增加常见命令、参数和方法名规则。Zsh 代码块复用 Bash 语法，不提供完整的 Zsh 解析。

在需要增强的设备上运行以下命令，关闭并重新打开 Markdown Editor。可用 [AutoDL 安装说明](../../../autodl/README.md) 检查命令、路径和参数的颜色。

```sh
node "$HOME/.config/.crossnote/shell-highlight.cjs" --apply
```

默认查找 `~/.vscode/extensions/zaaack.markdown-editor-0.1.22`。自定义安装位置可在参数末尾追加插件目录。脚本更新或重装该版本后需再次应用。其他版本会停止，需先确认兼容性。只更新 CSS 时无需重新应用。

撤销增强并保留主题配色：

```sh
node "$HOME/.config/.crossnote/shell-highlight.cjs" --remove
```
