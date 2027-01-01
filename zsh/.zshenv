# XDG Base Directory Specification
: "${XDG_CONFIG_HOME:=$HOME/.config}"
: "${XDG_CACHE_HOME:=$HOME/.cache}"
: "${XDG_DATA_HOME:=$HOME/.local/share}"
: "${XDG_STATE_HOME:=$HOME/.local/state}"
export XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME

# path 与 PATH 绑定，数组去重防止 PATH 堆积
typeset -U path PATH

export EDITOR=nvim

# Homebrew 国内镜像 (中科大 USTC)，对齐 fish conf.d/10-brew.fish
export HOMEBREW_API_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles/api"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_ENV_HINTS=1

# Rust (rustup 清华 TUNA 镜像)，对齐 fish conf.d/20-rustup.fish
export RUSTUP_UPDATE_ROOT="https://mirrors.tuna.tsinghua.edu.cn/rustup/rustup"
export RUSTUP_DIST_SERVER="https://mirrors.tuna.tsinghua.edu.cn/rustup"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export CARGO_HOME="$XDG_DATA_HOME/cargo"

# 工具配置（配置文件本身经 ~/.config 与 fish 共享）
export BAT_THEME="Catppuccin Mocha"
export EZA_CONFIG_DIR="$XDG_CONFIG_HOME/eza"
export LG_CONFIG_FILE="$XDG_CONFIG_HOME/lazygit/config.yml,$XDG_CONFIG_HOME/lazygit/pink.yml"
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/config.toml"
export FNM_NODE_DIST_MIRROR="https://npmmirror.com/mirrors/node/"
export JENV_ROOT="$HOME/.jenv"
export PNPM_HOME="$XDG_DATA_HOME/pnpm"

# postgresql@19
export LDFLAGS="-L/opt/homebrew/opt/postgresql@19/lib"
export CPPFLAGS="-I/opt/homebrew/opt/postgresql@19/include"

path=(
  "$HOME/.qoder-cn/entry"
  "$PNPM_HOME"
  "/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
  "$HOME/.local/bin"
  "/opt/homebrew/opt/postgresql@19/bin"
  $path
)

# cargo env（合并自原 ~/.zshenv，脚本自带 PATH 判重）
[[ -f "$CARGO_HOME/env" ]] && source "$CARGO_HOME/env"

# API keys（dotbot-age 渲染产物，存在则加载）
[[ -f "$ZDOTDIR/private/api-key.zsh" ]] && source "$ZDOTDIR/private/api-key.zsh"

# Vite+ bin (https://viteplus.dev)
. "$XDG_CONFIG_HOME/vite-plus/env"
