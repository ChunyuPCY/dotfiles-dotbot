if status is-interactive
    # Commands to run in interactive sessions can go here
end

set -gx EDITOR nvim

fish_add_path "$HOME/.local/bin"

# 主题设置 (Catppuccin Mocha)
set -gx THEME catppuccin
set -gx THEME_STYLE mocha

# fish theme
fish_config theme choose "$THEME-$THEME_STYLE"

# 配置 Homebrew 环境变量
# 配置 Homebrew 核心镜像
eval (/opt/homebrew/bin/brew shellenv | string collect)
# git -C "$(brew --repo)" remote set-url origin https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git
# set -x HOMEBREW_BOTTLE_DOMAIN https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles
set -x HOMEBREW_NO_ENV_HINTS 1 # 可选：屏蔽提示信息

# 定义一个名为 proxy 的函数
# 注意：fish 函数内 set 默认是函数局部变量，必须用 -gx（全局+导出）才会生效
function proxy_on
    set -gx http_proxy http://127.0.0.1:7897
    set -gx https_proxy http://127.0.0.1:7897
    set -gx all_proxy socks5://127.0.0.1:7897
end

# 定义一个关闭代理的函数
function proxy_off
    set -e http_proxy
    set -e https_proxy
    set -e all_proxy
end

proxy_on

# Set up fzf key bindings
fzf --fish | source

# Set up zoxide
zoxide init fish | source

# Starship 配置
set -x STARSHIP_CONFIG "$XDG_CONFIG_HOME/starship/config.toml"
set -x STARSHIP_THEME "$THEME"_"$THEME_STYLE"
# Set up starship
starship init fish | source
# 设置 Starship 主题配色
starship config palette $STARSHIP_THEME

# Set up bat
for word in $THEME $THEME_STYLE
    set -a bat_theme_parts (string upper (string sub -l 1 $word))(string sub -s 2 $word)
end

set -x BAT_THEME (echo "$THEME $THEME_STYLE" | python3 -c "import sys; print(sys.stdin.read().strip().title())")

# 加载私有配置（如果存在）
if test -f "$XDG_CONFIG_HOME/fish/private/api-key.fish"
    source "$XDG_CONFIG_HOME/fish/private/api-key.fish"
end

# fnm
set -x FNM_NODE_DIST_MIRROR https://npmmirror.com/mirrors/node/
fnm env --use-on-cd --version-file-strategy=recursive --corepack-enabled --resolve-engines --shell fish | source

# nvim
# 默认使用 ~/.config/nvim；旧配置仍可通过 `minimax` 打开
alias vi nvim
alias minimax "env NVIM_APPNAME=nvim-minimax nvim"
alias lvim "env NVIM_APPNAME=lazyvim nvim"

# cici
alias ciciconfig "git config user.name panchunyu;git config user.email panchunyu@chinacici.com"

# vscode
alias code 'open -a "Visual Studio Code"'
# qoder
# alias qoder 'open -a "Qoder"'
# QODERCN_DISPATCHER_PATH v1
fish_add_path -p -m $HOME/.qoder-cn/entry
# 上面的目录下有 qodercn 可执行文件
# END QODERCN_DISPATCHER_PATH v1

alias fup "source $XDG_CONFIG_HOME/fish/config.fish;echo fish updated!"

#
# --------------------- Eza (better ls) ---------------------
#
set -x EZA_CONFIG_DIR "$XDG_CONFIG_HOME/eza"
# 默认显示 icons：
alias ls "eza --icons"
# 显示文件目录详情
alias ll "eza --icons --long --header"
# 显示全部文件目录，包括隐藏文件
alias la "eza --icons --long --header --all"
# 显示详情的同时，附带 git 状态信息
alias lg "eza --icons --long --header --all --git"
# 替换 tree 命令
alias lt "eza --tree -L 2 --icons"
alias tree "eza --tree --icons"
# -----------------------------------------------------------

#------------------------------------------------------------
# yazi                                                      |
#------------------------------------------------------------
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and test "$cwd" != "$PWD"; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end
# -----------------------------------------------------------

#
# lazygit
#
set -gx LG_CONFIG_FILE "$XDG_CONFIG_HOME/lazygit/config.yml,$XDG_CONFIG_HOME/lazygit/pink.yml"
alias lgit lazygit
# -----------------------------------------------------------

set -U fish_greeting

#
# ----------------------------- Rsut ----------------------------
#
set -x RUSTUP_UPDATE_ROOT https://mirrors.tuna.tsinghua.edu.cn/rustup/rustup
set -x RUSTUP_DIST_SERVER https://mirrors.tuna.tsinghua.edu.cn/rustup
set -gx RUSTUP_HOME "$XDG_DATA_HOME/rustup"
set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"
fish_add_path "$CARGO_HOME/bin"
# export RUST_ANALYZER_SERVER_PATH="$CARGO_HOME/bin/rust-analyzer"
# ---------------------------------------------------------------

#
# --------------------------- Postgres --------------------------
#
fish_add_path "/opt/homebrew/opt/postgresql@17/bin"
set -gx LDFLAGS "-L/opt/homebrew/opt/postgresql@17/lib"
set -gx CPPFLAGS "-I/opt/homebrew/opt/postgresql@17/include"
#
# ---------------------------------------------------------------

#
# ------------------------- UV (python) -------------------------
#
eval "$(uv generate-shell-completion fish)"
eval "$(uvx --generate-shell-completion fish)"
fish_add_path "$HOME/.local/bin"
#
# ---------------------------------------------------------------
#
# java (jenv 多版本管理: jenv local 17 / 21 按项目切换)
set -gx JENV_ROOT "$HOME/.jenv"
fish_add_path "$JENV_ROOT/bin"
# --no-rehash: Homebrew 的 vendor_functions.d/jenv.fish 已经会在启动时 rehash，
# 这里再 rehash 会和它抢锁（.jenv-shim），一旦上次被 Ctrl-C 打断就会留下锁文件，
# 导致每次开终端都报 "cannot rehash"。shims 只在装新 JDK 后手动 `jenv rehash` 即可。
jenv init - --no-rehash | source
jenv global 21

# 按 jenv 当前版本自动导出 JAVA_HOME（cd 时触发）。
# 背景：Homebrew mvn 包装脚本在 JAVA_HOME 为空时默认用 openjdk 26（maven 的依赖），
# 必须保证 JAVA_HOME 指向 jenv 选中的 JDK，否则 mvn/spring-boot 会跑到 26 上。
function __jenv_export_java_home --on-variable PWD
    set -l jenv_version (jenv version-name 2>/dev/null)
    set -l jenv_home (jenv prefix "$jenv_version" 2>/dev/null)
    if test -n "$jenv_home"
        set -gx JAVA_HOME "$jenv_home"
    else
        set -e JAVA_HOME
    end
end
__jenv_export_java_home

# pnpm
set -gx PNPM_HOME "/Users/pcy/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end
