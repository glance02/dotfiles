# Dotfiles

这个仓库使用 [Dotbot](https://github.com/anishathalye/dotbot) 管理配置文件。`install.conf.yaml` 负责把仓库中的配置链接到用户目录。

## 目录结构

```text
nvim/
└── .config/nvim/                    -> ~/.config/nvim/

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

## Linux 使用说明

Linux 直接使用 `$HOME/.config` 下的配置路径。克隆仓库后，在仓库根目录执行：

```bash
./install
```

安装前可以预览变化：

```bash
./install -n
```

Dotbot 会根据 `install.conf.yaml` 创建或更新配置链接。Neovim、Yazi、WezTerm、Glow、Rclone、Starship 和 Crossnote 的配置都会按目录结构链接到 `$HOME`。

## macOS Rime 配置

本仓库提供单独的 `install.macos.conf.yaml`，用于将 Neovim、Yazi、WezTerm、Glow、Rclone、Starship、Crossnote、Kitty 的配置链接到 `~/.config`，并将鼠须管配置链接到 `~/Library/Rime`。Obsidian 未包含在此配置中；macOS 路径也不会进入 Windows 共用的 `install.conf.yaml`。

首次链接前先退出鼠须管，并备份现有的 `~/Library/Rime`。保留其中的用户词典、同步目录、`user.yaml` 和 `installation.yaml` 等设备数据；确认这些数据已经安全保存并合并到仓库配置目录后，再将原目录移出链接位置。若其他 `~/.config` 目标已存在，也先备份并移开。配置没有启用强制覆盖，遇到已存在的目标时会停止而不会替换。然后在仓库根目录执行：

```bash
./install-macos -n
./install-macos
```

`install-macos` 会自动初始化 Dotbot 子模块。第一条命令仅预览链接，确认目标路径都指向仓库中对应的配置目录后，再运行第二条创建链接。之后在鼠须管菜单中执行“重新部署”。

## macOS zsh 配置

在 `zsh/.zshrc` 维护 Tab 补全、共享命令历史、zoxide 和 Starship。`./install-macos` 会把它链接到 `~/.zshrc`。如果该路径已有文件或指向其他位置的链接，Dotbot 会保留原配置并报告冲突。首次迁移时，先备份并移开旧文件，查看其中需要保留的环境配置，再运行 `./install-macos -n` 预览链接，确认后运行 `./install-macos`。

zoxide 和 Starship 只在已安装时加载。可以用 `brew install starship zoxide` 安装，之后新开一个终端标签页。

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
