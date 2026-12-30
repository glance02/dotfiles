# Apple Silicon 上的 Homebrew
if [[ -d /opt/homebrew/bin ]]; then
  typeset -U path
  path=(/opt/homebrew/bin $path)
fi

alias n2n='sudo "$HOME/code/github/n2n/edge" "$HOME/code/github/n2n/edge.conf"'

# Clash
export http_proxy=http://127.0.0.1:7897
export https_proxy=$http_proxy
export all_proxy=socks5://127.0.0.1:7897
