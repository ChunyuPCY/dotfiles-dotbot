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

# 工具 init
(( $+commands[fzf] )) && eval "$(fzf --zsh)"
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