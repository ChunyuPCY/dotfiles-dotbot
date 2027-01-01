# 历史（沿用旧历史文件 ~/.local/state/zsh/zhistory）
HISTFILE="$XDG_STATE_HOME/zsh/zhistory"
HISTSIZE=50000
SAVEHIST=50000
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
setopt EXTENDED_HISTORY INC_APPEND_HISTORY SHARE_HISTORY \
       HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_VERIFY \
       INTERACTIVE_COMMENTS NO_BEEP

# 补全样式
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_CACHE_HOME/zsh"

# fzf 键位（Ctrl-R/Ctrl-T/Alt-C）须在 fzf-tab 之前加载，
# 否则 fzf --zsh 会把 Tab 绑成 fzf-completion，覆盖 fzf-tab-complete
(( $+commands[fzf] )) && eval "$(fzf --zsh)"

# zinit（复用现有安装，新机器自动 clone）
ZINIT_HOME="$XDG_DATA_HOME/zinit/zinit.git"
if [[ ! -f "$ZINIT_HOME/zinit.zsh" ]]; then
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "$ZINIT_HOME/zinit.zsh"

# 插件顺序敏感：completions -> compinit -> fzf-tab -> autosuggestions -> syntax-highlighting(最后)
zinit light zsh-users/zsh-completions
fpath+=(
  "$XDG_DATA_HOME/zinit/plugins/zsh-users---zsh-completions/src"
  "$ZDOTDIR/completions"
  /opt/homebrew/share/zsh/site-functions
)
autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zinit light Aloxaf/fzf-tab
zinit light zsh-users/zsh-autosuggestions
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=245'
zinit light zsh-users/zsh-syntax-highlighting

# _complete_help（C-x h）等系统函数会在清理时 unfunction compadd，
# 连带清掉 fzf-tab 的捕获钩子导致补全退化为原生菜单（上游已知问题）。
# 每次 prompt 前检测并恢复钩子，仅在 fzf-tab 处于启用状态时生效。
_ftb_restore_compadd_hook() {
  if (( $+_ftb_orig_widget && $+functions[-ftb-compadd] && ! $+functions[compadd] )); then
    functions[compadd]=$functions[-ftb-compadd]
  fi
}
precmd_functions+=(_ftb_restore_compadd_hook)

# 工具 init
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd --version-file-strategy=recursive --corepack-enabled --resolve-engines --shell zsh)"
fi
# JAVA_HOME 由 jenv export 插件的 precmd 钩子自动导出；
# --no-rehash 避免与 brew vendor 初始化抢 rehash 锁（同 fish 侧注释）
(( $+commands[jenv] )) && eval "$(jenv init - --no-rehash zsh)"

# alias（对齐 fish config.fish / conf.d/30-zk.fish）
alias vi='nvim'
alias minimax='NVIM_APPNAME=nvim-minimax nvim'
alias lvim='NVIM_APPNAME=lazyvim nvim'
alias ciciconfig='git config user.name panchunyu;git config user.email panchunyu@chinacici.com'
alias fup='exec zsh'
alias ls='eza --icons'
alias ll='eza --icons --long --header'
alias la='eza --icons --long --header --all'
alias lg='eza --icons --long --header --all --git'
alias lt='eza --tree -L 2 --icons'
alias tree='eza --tree --icons'
alias lgit='lazygit'
alias zknew='zk new'
alias zkl='zk list'
alias zkf='zk edit --interactive'
alias zkg='zk graph -f json > graph.json'
alias zkt='zk tag list'

# 代理（按需手动，对齐 fish）
proxy_on() {
  export http_proxy=http://127.0.0.1:7897
  export https_proxy=http://127.0.0.1:7897
  export all_proxy=socks5://127.0.0.1:7897
}
proxy_off() {
  unset http_proxy https_proxy all_proxy
}

# yazi cwd 跟随（官方 zsh 版）
y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  command yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" && -d "$cwd" ]]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# zk 交互式建笔记（移植自 fish functions/zkn.fish）
zkn() {
  local tdir="$XDG_CONFIG_HOME/zk/templates"
  local file template title dir
  local -a args
  file="$(printf '%s\n' "$tdir"/*.md \
    | fzf --prompt='Template> ' \
        --preview='bat --color=always --plain {}' \
        --preview-window=right:50%)"
  [[ -n "$file" ]] || return 1
  template="${${file:t}%.md}"
  read -r "title?Title> "
  [[ -n "$title" ]] || return 1
  read -r "dir?Directory (empty = auto)> "
  [[ -n "$dir" ]] && args=("$dir")
  zk new "${args[@]}" --template="$template.md" --title="$title"
}

# Vite+ bin (https://viteplus.dev)
. "$XDG_CONFIG_HOME/vite-plus/env"
