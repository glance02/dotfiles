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

# 共用 ~/.config/starship.toml
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
