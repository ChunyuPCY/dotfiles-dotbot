# Rust (rustup 清华 TUNA 镜像)
set -x RUSTUP_UPDATE_ROOT https://mirrors.tuna.tsinghua.edu.cn/rustup/rustup
set -x RUSTUP_DIST_SERVER https://mirrors.tuna.tsinghua.edu.cn/rustup
set -gx RUSTUP_HOME "$XDG_DATA_HOME/rustup"
set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"
# cargo env.fish 负责把 $CARGO_HOME/bin 加入 PATH
source "$XDG_DATA_HOME/cargo/env.fish"