# Dotfiles

这个仓库使用 [Dotbot](https://github.com/anishathalye/dotbot) 管理配置文件。`install.conf.yaml` 负责把仓库中的配置链接到用户目录。

## 目录结构

```text
nvim/
└── .config/nvim/                    -> ~/.config/nvim/

tmux/
└── .config/tmux/                    -> ~/.config/tmux/

yazi/
└── .config/yazi/                    -> ~/.config/yazi/
    ├── init.lua, keymap.toml, ...   # 个人配置
    └── package.toml                  # ya 插件清单

wezterm/
└── .config/wezterm/                 -> ~/.config/wezterm/

glow/
└── .config/glow/                    -> ~/.config/glow/

rclone/
└── .config/rclone/                  -> ~/.config/rclone/

starship/
└── .config/starship.toml            -> ~/.config/starship.toml

crossnote/
└── .config/.crossnote/              -> ~/.config/.crossnote/

powershell/
└── Documents/WindowsPowerShell/      -> ~/Documents/WindowsPowerShell/
    ├── Microsoft.PowerShell_profile.ps1
    └── Modules/Catppuccin/
└── Documents/PowerShell/             -> ~/Documents/PowerShell/
    └── Microsoft.PowerShell_profile.ps1
```

`.crossnote` 是 VS Code Markdown Preview Enhanced (MPE) 的用户配置目录，包含自定义 CSS、主题、解析器和 Neovide 光标脚本。当前配置将它安装到 `~/.config/.crossnote`。

## 安装

在仓库根目录执行：

```powershell
.\install.ps1
```

安装前可以先预览变更：

```powershell
.\install.ps1 -n
```

PowerShell 5.1 和 PowerShell 7 的 profile 都由 `install.conf.yaml` 自动链接。

## AutoDL

在 x86_64 的 AutoDL 实例中以 root 身份进入仓库，运行以下命令。需要 Git、Python 3 和 GitHub 网络访问。

```bash
bash autodl/tools.sh  # 已安装工具时可跳过
./install-autodl -n   # 预览 Dotbot 链接
./install-autodl      # 创建链接
zsh
ya pkg install        # 首次使用或插件清单更新后执行
```

`install-autodl` 和 `install-macos` 使用相同的 Dotbot 入口。AutoDL 配置保留冲突文件，默认登录 Shell 不变。

- `autodl/tools.sh` 通过 apt 安装 Zsh、语法高亮、tmux 及下载依赖。Starship、zoxide、Yazi 和 ya 放在 `~/.local/bin`。
- `~/.config/yazi` 直接链接到仓库的 `yazi/.config/yazi`。用 `y` 或 `y 路径` 打开 Yazi，按 `q` 回到最后浏览的目录。
- 用 `tmux new -s train zsh` 开始训练会话，用 `tmux attach -t train` 恢复。

## tmux

使用 tmux 3.2 或更高版本。macOS 和 AutoDL 的 Dotbot 配置会链接 `~/.config/tmux`。如果已有 `~/.tmux.conf`，先检查其中的配置，避免旧入口优先加载。WSL 可在仓库根目录单独创建链接（目标路径应不存在）。

```bash
mkdir -p ~/.config
ln -sT "$PWD/tmux/.config/tmux" ~/.config/tmux
```

基础配置可离线使用。要使用 Catppuccin Mocha、tmux-resurrect 和 [tmux-which-key](https://github.com/alexwforsythe/tmux-which-key)，首次安装 [TPM](https://github.com/tmux-plugins/tpm) 后启动 tmux。tmux-which-key 使用插件自带的默认菜单。

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux
```

已有会话可在其中运行 `tmux source-file ~/.config/tmux/tmux.conf`。按前缀键并松开，再按大写 `I` 下载插件。主题圆角需要本地终端字体支持相应字形。

使用 tmux 默认前缀键 `Ctrl+b`。以下按键均在前缀之后使用。

| 按键 | 操作 |
| --- | --- |
| `r` / `?` | 重载配置 / 查看快捷键 |
| 空格 | 打开默认菜单，按 `w` 进入窗口管理，按 Esc 关闭 |
| `c` / `1` 至 `9` | 在当前目录新建窗口 / 切换窗口 |
| `\|` / `-` | 左右分屏 / 上下分屏 |
| `h j k l` / `H J K L` | 切换面板 / 调整大小 |
| `t` / `y` / `g` | 打开浮动终端 / Yazi / Lazygit，后两项需已安装对应程序 |
| `[` | 进入复制模式，按 `v` 开始选择，按 `y` 复制 |
| `d` | 脱离会话，保留运行中的任务 |
| `Ctrl+s` / `Ctrl+r` | 使用 tmux-resurrect 保存 / 恢复布局，无法恢复已终止的训练进程 |

## macOS Rime 配置

本仓库提供单独的 `install.macos.conf.yaml`，用于将 Neovim、Yazi、WezTerm、Glow、Rclone、Starship、Crossnote、Kitty 的配置链接到 `~/.config`，并将鼠须管配置链接到 `~/Library/Rime`。Obsidian 未包含在此配置中；macOS 路径也不会进入 Windows 共用的 `install.conf.yaml`。

首次链接前先退出鼠须管，并备份现有的 `~/Library/Rime`。保留其中的用户词典、同步目录、`user.yaml` 和 `installation.yaml` 等设备数据；确认这些数据已经安全保存并合并到仓库配置目录后，再将原目录移出链接位置。若其他 `~/.config` 目标已存在，也先备份并移开。配置没有启用强制覆盖，遇到已存在的目标时会停止而不会替换。然后在仓库根目录执行：

```bash
./install-macos -n
./install-macos
```

`install-macos` 会自动初始化 Dotbot 子模块。第一条命令仅预览链接，确认目标路径都指向仓库中对应的配置目录后，再运行第二条创建链接。之后在鼠须管菜单中执行“重新部署”。

## macOS 和 AutoDL 共用的 Zsh 配置

macOS 继续使用 `./install-macos` 链接 `zsh/.zshrc`。该安装器启用了强制链接，执行前请备份已有配置。AutoDL 的安装命令见上文。

只需链接 `~/.zshrc`，请保留仓库中的整个 `zsh/` 目录。入口文件会沿软链接找到同目录的配置。

| 文件 | 修改内容 |
| --- | --- |
| `zsh/.zshrc` | 加载顺序、补全和历史记录 |
| `zsh/macos.zsh` | Homebrew、n2n 和 Clash，仅 macOS 加载 |
| `zsh/autodl.zsh` | AutoDL 工具路径，仅 AutoDL 安装器链接 |
| `zsh/conda.zsh` | Conda 和 Mamba 的查找与初始化 |
| `zsh/tools.zsh` | zoxide、Starship、lazygit、Yazi 和语法高亮 |
| `~/.zshrc.local` | 本机覆盖项，在 Conda 之后、可选工具之前加载，无需提交 |

## Windows 相关配置

`powershell` package 保留的是 Windows PowerShell 5.1 的路径：

```text
~/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1
~/Documents/WindowsPowerShell/Modules/Catppuccin/
```

PowerShell 7 使用 `~/Documents/PowerShell/`，其中的 profile 会复用 Windows PowerShell profile 的配置。

Catppuccin 模块由 profile 中的 `Import-Module Catppuccin` 加载。安装后重新打开 PowerShell，或手动执行：

```powershell
. $PROFILE
```

## 其他依赖

### 字体

使用 Maple Mono NF CN 字体。在 Scoop 中安装：

```powershell
scoop bucket add nerd-fonts
scoop install Maple-Mono-NF-CN
```

### yazi

yazi 配置位于 `~/.config/yazi/`。Windows PowerShell 中如需显式指定配置目录：

```powershell
[Environment]::SetEnvironmentVariable("YAZI_CONFIG_HOME", "$HOME\.config\yazi", "User")
```

yazi 的目录跳转功能依赖 `zoxide`，请先安装 `zoxide`。

插件由 `package.toml` 管理，不把插件源码提交到此仓库。完成 Dotbot 链接并安装 Yazi 后，在终端执行以下命令安装插件：

```bash
ya pkg install
```

macOS 和 Linux 默认会从 `~/.config/yazi/package.toml` 读取插件清单；Windows 如使用自定义配置目录，需先设置 `YAZI_CONFIG_HOME`（见上文），再运行同一条命令。后续修改插件清单后，再运行 `ya pkg install` 同步插件。

### Neovim

Neovim 配置位于 `~/.config/nvim/`。Linux 上 Neovim 会直接读取这个路径；Windows 上如果使用 Neovim 默认的 `AppData/Local/nvim`，可以创建 Junction：

```powershell
New-Item -ItemType Junction -Path "$env:LOCALAPPDATA\nvim" -Target "$HOME\.config\nvim"
```

Linux 上 Neovim 默认读取 `~/.config/nvim`，无需额外创建 Junction。Yazi 默认读取 `~/.config/yazi`；如果环境没有自动识别该路径，可以设置：

```bash
export YAZI_CONFIG_HOME="$HOME/.config/yazi"
```

如需永久生效，将这行加入使用中的 shell 配置文件，例如 `~/.bashrc` 或 `~/.zshrc`。
