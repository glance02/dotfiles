# Tab 补全
zmodload zsh/complist
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select

# 多个终端共享历史，重复命令保留最近一条
HISTFILE="$HOME/.zsh_history"
HISTSIZE=20000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS

# 常用目录跳转
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# lazygit的别名
alias gg='lazygit'

# 共用 ~/.config/starship.toml
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# yazi的配置
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# Homebrew的配置
export PATH="/opt/homebrew/bin:$PATH"

# clash的配置
export https_proxy=http://127.0.0.1:7897 http_proxy=http://127.0.0.1:7897 all_proxy=socks5://127.0.0.1:7897

source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
