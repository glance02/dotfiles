# 跟随 ~/.zshrc 的软链接，找到仓库里的 zsh 目录
dotfiles_zsh=${(%):-%x}
dotfiles_zsh=${dotfiles_zsh:A:h}

if [[ $OSTYPE == darwin* ]]; then
  source "$dotfiles_zsh/macos.zsh"
elif [[ -r ~/.config/zsh/autodl.zsh ]]; then
  source ~/.config/zsh/autodl.zsh
fi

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

source "$dotfiles_zsh/conda.zsh"

# 本机设置优先于仓库默认值
if [[ -r ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi

source "$dotfiles_zsh/tools.zsh"
unset dotfiles_zsh
