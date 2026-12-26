# 登录级：Homebrew。macOS /etc/zprofile 的 path_helper 会重排 PATH，
# brew shellenv 在其后重新前置 /opt/homebrew/bin；jenv/fnm 在 .zshrc 再前置 shims。
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"