# AutoDL 在 /etc/profile 中设置 CUDA 路径、线程数和证书。
# 它会重写 PATH，先保留当前 Conda 环境和用户已有的命令路径。
typeset -U path
if [[ -r /etc/profile ]]; then
  autodl_saved_path=("$path[@]")
  source /etc/profile
  path=("$autodl_saved_path[@]" "$path[@]")
  unset autodl_saved_path
fi

# autodl/tools.sh 安装的工具优先于系统版本
path=("$HOME/.local/bin" "$path[@]")

# 安装了 Clash 时加载控制命令
if [[ -r "$HOME/.clashctl/scripts/cmd/clashctl.sh" ]]; then
  export CLASHCTL_HOME="$HOME/.clashctl"
  source "$CLASHCTL_HOME/scripts/cmd/clashctl.sh"
fi

# UTF-8 字符编码
export LANG=C.UTF-8
export LC_ALL=C.UTF-8