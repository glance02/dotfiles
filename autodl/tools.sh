#!/usr/bin/env bash
# AutoDL x86_64，系统工具由 apt 管理，其余工具安装到用户目录。
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

packages=()
for tool in zsh tmux curl unzip; do
  command -v "$tool" >/dev/null || packages+=("$tool")
done
if [[ ! -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  packages+=(zsh-syntax-highlighting)
fi
if (( ${#packages[@]} )); then
  apt-get update
  apt-get install -y --no-install-recommends "${packages[@]}"
fi

target=x86_64-unknown-linux-musl
if [[ $(uname -m) != x86_64 ]]; then
  echo "仅支持 x86_64 自动安装，请手动安装工具后用 --links-only" >&2
  exit 1
fi

bin="$HOME/.local/bin"
mkdir -p "$bin"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"

download() {
  curl -fSL --retry 3 "https://github.com/$1/releases/$2" -o "$3"
  echo "$4  $3" | sha256sum -c -
}

if ! command -v starship >/dev/null; then
  download starship/starship "download/v1.28.1/starship-$target.tar.gz" starship.tar.gz \
    e37c84a07c3ed34da273934c2474380ddac1f1c67a6593051e8a938b04e3e168
  tar -xzf starship.tar.gz starship
  install -m 755 starship "$bin/"
fi

if ! command -v zoxide >/dev/null; then
  download ajeetdsouza/zoxide "download/v0.9.8/zoxide-0.9.8-$target.tar.gz" zoxide.tar.gz \
    4092ee38aa1efde42e4efb2f9c872df5388198aacae7f1a74e5eb5c3cc7f531c
  tar -xzf zoxide.tar.gz zoxide
  install -m 755 zoxide "$bin/"
fi

if ! command -v yazi >/dev/null || ! command -v ya >/dev/null; then
  download sxyazi/yazi "download/v26.9.1/yazi-$target.zip" yazi.zip \
    9b9c39decccf8cb0ff53a7d637d38f8a79d93bbd0099f4ea9c619ef6bb392f5d
  unzip -q yazi.zip
  install -m 755 "yazi-$target"/{ya,yazi} "$bin/"
fi
