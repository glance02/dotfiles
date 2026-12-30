# [共用] 优先沿用当前 Conda 安装，否则依次查找家目录下的安装。
if [[ -n $CONDA_EXE && -x $CONDA_EXE ]]; then
  conda_root=${CONDA_EXE:h:h}
else
  for conda_root in ~/miniforge3 ~/miniconda3 ~/anaconda3; do
    [[ -x $conda_root/bin/conda ]] && break
  done
fi

# [共用] 找不到 Conda 时结束本文件，后面的 Mamba 初始化也会跳过。
if [[ ! -x $conda_root/bin/conda ]]; then
  unset conda_root
  return 0
fi

# [共用] 已定义 conda 函数时，跳过重复初始化。
if ! typeset -f conda >/dev/null; then
  # [macOS] darwin* 表示 macOS。执行 Conda hook，由 Conda 决定是否自动激活 base。
  # 其他系统在没有可读的 autodl.zsh 时也走这个分支。
  if [[ ! -r ~/.config/zsh/autodl.zsh || $OSTYPE == darwin* ]] &&
     conda_hook=$("$conda_root/bin/conda" shell.zsh hook 2>/dev/null); then
    eval "$conda_hook"
  elif [[ -r $conda_root/etc/profile.d/conda.sh ]]; then
    # [AutoDL] 有可读的 autodl.zsh 时跳过 hook，直接加载 conda.sh，按需激活环境。
    # macOS 上 hook 执行失败时也会回退到这里。
    source "$conda_root/etc/profile.d/conda.sh"
  else
    # [共用] conda.sh 也不可用时，只将命令目录加入 PATH。
    path=("$conda_root/bin" $path)
  fi
  unset conda_hook
fi

# [共用] macOS 和 AutoDL 都会检查同一安装目录下的 Mamba，存在且尚未初始化时加载。
if [[ -x $conda_root/bin/mamba ]] && ! typeset -f mamba >/dev/null; then
  export MAMBA_EXE="$conda_root/bin/mamba"
  export MAMBA_ROOT_PREFIX="$conda_root"
  eval "$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$conda_root")"
fi

# 禁止 Conda 修改提示符，由 Starship 统一显示环境名称
export CONDA_CHANGEPS1=false

unset conda_root
