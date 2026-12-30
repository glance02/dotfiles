if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
fi

if command -v starship >/dev/null; then
  eval "$(starship init zsh)"
fi

if command -v lazygit >/dev/null; then
  alias gg='lazygit'
fi

# 退出 Yazi 时切换到最后浏览的目录
if command -v yazi >/dev/null; then
  function y() {
    local tmp cwd result
    tmp=$(mktemp -t 'yazi-cwd.XXXXXX') || return 1
    command yazi "$@" --cwd-file="$tmp"
    result=$?
    IFS= read -r -d '' cwd < "$tmp" || true
    command rm -f -- "$tmp"
    (( result == 0 )) || return "$result"
    if [[ -d $cwd && $cwd != $PWD ]]; then
      builtin cd -- "$cwd"
    fi
  }
fi

# 语法高亮放在最后，依次检查 Homebrew 和 Linux 的安装目录
brew_prefix=/usr/local
if command -v brew >/dev/null; then
  brew_prefix=$(brew --prefix)
fi

for plugin_dir in "$brew_prefix/share" /usr/share /usr/share/zsh/plugins; do
  highlight_file="$plugin_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  if [[ -r $highlight_file ]]; then
    source "$highlight_file"
    break
  fi
done
unset brew_prefix plugin_dir highlight_file
