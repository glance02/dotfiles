# 优先沿用当前环境，否则查找家目录中的安装。
if [[ -n $CONDA_EXE && -x $CONDA_EXE ]]; then
  conda_root=${CONDA_EXE:h:h}
else
  for conda_root in ~/miniforge3 ~/miniconda3 ~/anaconda3; do
    [[ -x $conda_root/bin/conda ]] && break
  done
fi

if [[ ! -x $conda_root/bin/conda ]]; then
  unset conda_root
  return 0
fi

# 保留 conda 自己的激活设置，重复加载时跳过初始化。
if ! typeset -f conda >/dev/null; then
  if conda_hook=$("$conda_root/bin/conda" shell.zsh hook 2>/dev/null); then
    eval "$conda_hook"
  elif [[ -r $conda_root/etc/profile.d/conda.sh ]]; then
    source "$conda_root/etc/profile.d/conda.sh"
  else
    path=("$conda_root/bin" $path)
  fi
  unset conda_hook
fi

if [[ -x $conda_root/bin/mamba ]] && ! typeset -f mamba >/dev/null; then
  export MAMBA_EXE="$conda_root/bin/mamba"
  export MAMBA_ROOT_PREFIX="$conda_root"
  eval "$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$conda_root")"
fi

unset conda_root
