#!/usr/bin/env bash
# 安装 tmux 配置：~/.tmux.conf + ~/.local/bin 里的两个弹窗脚本
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="$HOME/.tmux.conf"
LOCAL_BIN="$HOME/.local/bin"

info() { printf '\033[34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[33m[!]\033[0m %s\n' "$*"; }

# 1. tmux 版本检查（new-pane 浮窗 / display-popup -EE 需要 3.7+）
if command -v tmux >/dev/null 2>&1; then
    ver="$(tmux -V | awk '{print $2}')"
    info "tmux 版本: $ver"
    case "$ver" in
        3.[7-9]*|3.[1-9][0-9]*|[4-9].*) ;;
        *) warn "当前 tmux < 3.7，C-a F/G/B 浮窗与 -EE 相关行为可能不可用" ;;
    esac
else
    warn "没有找到 tmux，请先安装"
fi

# 2. 备份并安装 tmux.conf（软链：改仓库即改配置）
mkdir -p "$LOCAL_BIN"
if [ -f "$CONF" ] && [ ! -L "$CONF" ]; then
    backup="$CONF.bak.$(date +%Y%m%d-%H%M%S)"
    cp "$CONF" "$backup"
    info "已备份原配置到 $backup"
fi
ln -sfn "$DIR/tmux.conf" "$CONF"
info "已软链 $CONF -> $DIR/tmux.conf"

# 3. 安装弹窗脚本（同样软链）
ln -sfn "$DIR/bin/yazi-popup" "$LOCAL_BIN/yazi-popup"
ln -sfn "$DIR/bin/zcd" "$LOCAL_BIN/zcd"
info "已软链 $LOCAL_BIN/yazi-popup 和 $LOCAL_BIN/zcd"

# 4. 可选依赖检查
missing=0
for cmd in yazi sesh fzf zoxide lazygit btop; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        warn "缺少可选依赖: $cmd（对应键位会无效）"
        missing=$((missing + 1))
    fi
done
[ "$missing" -eq 0 ] && info "可选依赖齐全"

# 5. 若 tmux 正在运行，直接重载
if tmux ls >/dev/null 2>&1; then
    tmux source-file "$CONF" && info "已重载运行中的 tmux 会话"
else
    info "tmux 未运行，下次启动时自动加载"
fi

info "完成。前缀键 C-a（第二前缀 C-b），重载用 C-a r。"
