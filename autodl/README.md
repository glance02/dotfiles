# 在 AutoDL 上使用 dotfiles

适用于使用 apt 的 x86_64 AutoDL 实例。以下命令以 root 身份运行，需要 Git、Python 3 和能访问 GitHub 的网络。安装后仍默认登录 Bash，输入 `zsh` 进入配置好的终端，输入 `exit` 返回 Bash。

## 首次安装

在服务器上克隆仓库。已有副本时直接进入仓库根目录。

```bash
git clone https://github.com/glance02/dotfiles.git
cd ~/dotfiles
```

运行 [tools.sh](tools.sh) 补齐工具。它通过 apt 安装 Zsh、语法高亮、tmux 和下载依赖，将 Starship、zoxide、Yazi 和 ya 安装到 `~/.local/bin`。工具齐全时可跳过这一步。

```bash
bash autodl/tools.sh
```

先预览软链接，再运行 [install-autodl](../install-autodl)。首次预览会初始化 Dotbot 子模块。如果目标路径已有自己的配置，先备份并移开冲突项，再执行安装。安装器不会强制覆盖。

```bash
./install-autodl -n
./install-autodl
```

启动 Zsh，在新提示符下安装 Yazi 插件并检查命令是否可用。

```zsh
zsh
```

```zsh
ya pkg install
type y
command -v starship zoxide yazi ya tmux
```

`type y` 应显示它是一个 Shell 函数，其余命令应各自输出路径。

## 默认登录 Zsh

安装脚本会保留原来的登录 Shell。确认 Zsh 启动正常后，以 root 身份执行一次以下命令，让后续 SSH 登录默认进入 Zsh。

```bash
chsh -s /usr/bin/zsh
```

保留当前会话，另开一个 SSH 连接，检查账户设置和实际运行的 Shell。

```bash
getent passwd root | cut -d: -f7
ps -p "$$" -o comm=
```

预期分别输出 `/usr/bin/zsh` 和 `zsh`。如果第一项正确，Winc 里却仍显示 `bash`，检查连接设置是否指定了 Bash 启动命令。

如需恢复 Bash，执行以下命令后重新登录。

```bash
chsh -s /bin/bash
```

## 日常使用

| 操作         | 用法                                                                     |
| ------------ | ------------------------------------------------------------------------ |
| 浏览项目     | 输入 `y ~/autodl-tmp`，进入项目目录后按 `q`，终端会切换到该目录      |
| 快速跳转     | 访问过项目后，用 `z fundus-mae` 跳回项目目录                           |
| 查看训练环境 | 用 `conda env list` 查看环境，再用 `conda activate 环境名` 激活      |
| 新建训练会话 | 运行 `tmux new -s train zsh`，在会话内激活环境并启动训练               |
| 断开并恢复   | 先按 `Ctrl+b`，松开后按 `d`。重新登录后运行 `tmux attach -t train` |

tmux 可以在 SSH 断开后保留会话。实例关机或重启会终止训练进程。

## 配置与更新

[Dotbot 配置](../install.autodl.conf.yaml) 创建以下软链接。请保留仓库目录，移动或删除它会导致链接失效。

| 服务器路径                   | 仓库内容                                                              |
| ---------------------------- | --------------------------------------------------------------------- |
| `~/.zshrc`                 | [Zsh 入口](../zsh/.zshrc)                                                |
| `~/.config/tmux`           | [tmux 配置](../tmux/.config/tmux)，[快捷键及可选插件](../readme.md#tmux) |
| `~/.config/zsh/autodl.zsh` | [AutoDL 工具路径](../zsh/autodl.zsh)                                     |
| `~/.config/starship.toml`  | [Starship 主题](../starship/.config/starship.toml)                       |
| `~/.config/yazi`           | [完整 Yazi 配置](../yazi/.config/yazi)，包括快捷键、主题、VFS 和插件清单 |

仅在本机使用的代理、别名和环境变量可以写入 `~/.zshrc.local`。修改软链接指向的文件会直接改动仓库。

更新配置后重新启动 Zsh。若插件清单有变化，再运行 `ya pkg install`。

```zsh
cd ~/dotfiles
git pull --ff-only
exec zsh
```

如果提示符图标显示为方框，在本地终端中选择支持这些图标的 Nerd Font。
