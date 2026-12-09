# tmux config (C-a / popup 版)

基于 **tmux 3.8** 的一套个人配置：`C-a` 前缀、`|` `-` 分屏、hjkl 切面板，并把 yazi / sesh / zoxide 全部包进 `display-popup`，用 3.8 的浮窗（`new-pane`）当临时工作区。

开发环境：WSL2 Ubuntu 24.04 + Windows Terminal（Windows 剪贴板经 OSC52 直通），但这套配置本身不依赖 WSL。

## 依赖

| 组件 | 用途 | 是否必需 |
|---|---|---|
| tmux ≥ 3.7 | `new-pane` 浮窗、`display-popup -EE` | 必需 |
| [yazi](https://github.com/sxyazi/yazi) | `C-a y` 文件管理器 | 可选 |
| [sesh](https://github.com/joshmedeski/sesh) | `C-a s` 会话选择器 | 可选 |
| fzf / zoxide | `C-a C-f` 目录跳转（`bin/zcd`） | 可选 |
| lazygit / btop | `C-a G` / `C-a B` 浮窗 | 可选 |

缺哪个都不会报错，只是对应键位按下去没反应（弹窗会闪一下，或提示命令不存在）。

## 安装

```bash
git clone <this-repo> ~/dotfiles/tmux
cd ~/dotfiles/tmux
./install.sh
```

`install.sh` 做的事：

1. 备份已有的 `~/.tmux.conf`（`~/.tmux.conf.bak.YYYYMMDD-HHMMSS`，本来已是软链则跳过）
2. 把 `~/.tmux.conf` 软链到本仓库的 `tmux.conf`
3. 把 `bin/yazi-popup`、`bin/zcd` 软链到 `~/.local/bin`
4. 检查可选依赖是否在 PATH 里
5. 如果 tmux 正在运行，自动 `source-file` 重载

装完新开一个 tmux 即可；已经在 tmux 里的话按 `C-a r` 重载。

> 因为都是软链，**改仓库里的文件就等于改配置**：编辑 `tmux.conf` 后 `C-a r` 立即生效，`git commit` 就是版本记录。注意仓库目录别挪位置，否则软链会断。

如果只想临时试一下、不想留软链，直接 `cp tmux.conf ~/.tmux.conf` 即可。

## 键位

前缀是 `C-a`，`C-b` 作为第二前缀保留（嵌套 ssh / 借别人机器时用）。

### 分屏与面板

| 键 | 作用 |
|---|---|
| `C-a \|` / `C-a -` | 左右 / 上下分屏（沿用当前目录） |
| `C-a h j k l` | 切到左 / 下 / 上 / 右 面板 |
| `Alt + ←↓↑→` | 同上，无需前缀 |
| `C-a H J K L` | 调面板大小 5 格（可连按） |
| `C-a <` / `C-a >` | 交换面板位置（连按可连续换） |
| `C-a z` | 当前面板最大化 / 还原 |
| `C-a q` | 显示面板编号 |
| `C-a Space` | 弹出临时 shell |

### 窗口与会话

| 键 | 作用 |
|---|---|
| `C-a c` | 新建窗口（沿用当前目录） |
| `C-a 1/2/3…` | 切窗口（编号从 1 开始） |
| `C-a C-l` | 跳回上一个窗口 |
| `Shift + ←/→` | 上 / 下一个窗口，无需前缀 |
| `C-a s` / `C-a S` | sesh 会话选择器 / 直接跳最近会话 |
| `C-a w` | 窗口与面板的树状总览（tmux 原生） |

### 复制粘贴

鼠标拖选即复制（`set-clipboard on`，走 OSC52 到系统剪贴板），滚轮进 copy-mode。

| 键 | 作用 |
|---|---|
| `v` | 开始选择 |
| `y` | 复制并退出 copy-mode |
| `Enter` | 同样复制并退出（tmux 默认保留） |
| `C-v` | 矩形选择 |

### 弹窗

| 键 | 作用 |
|---|---|
| `C-a y` | yazi 文件管理器；退出后调用它的面板会 `cd` 到 yazi 里最后停留的目录 |
| `C-a C-f` | zoxide + fzf 目录跳转，选中后当前面板 `cd` 过去 |
| `C-a s` / `C-a S` | sesh 会话选择器 / 最近会话 |

`C-a y` 用的是 `display-popup -EE`：yazi 正常退出才关弹窗；如果 yazi 起不来（退出码非 0），弹窗会留在屏幕上显示报错，不会"闪一下什么都没看到"。

### 浮窗（tmux 3.8 的 `new-pane`）

浮窗是正经 pane，能挂后台、能 resize，`C-a @` 可以在浮窗和平铺之间互相转换。

| 键 | 作用 |
|---|---|
| `C-a F` | 空白 scratch 浮窗（85% × 70%） |
| `C-a G` | lazygit 浮窗 |
| `C-a B` | btop 浮窗 |
| `C-a @` | 浮窗 ↔ 平铺互转（3.8 原生） |
| `C-a Tab` | 底部浮出 shell（3.8 原生） |

### 关闭与杂项

| 键 | 作用 |
|---|---|
| `C-a x` | 关面板（弹 y/n 确认） |
| `C-a X` | 关窗口（弹 y/n 确认） |
| `C-a Q` | 杀掉整个 tmux 服务器，所有会话（弹 y/n 确认） |
| `C-a Y` | 多面板同步输入开关，切换后状态栏会提示当前状态 |
| `C-a r` | 重载配置 |
| `C-a t` | 时钟 |
| `C-a C-a` / `C-b C-b` | 发送字面 `^A` / `^B` 给程序（bash 行首键仍然可用） |

## 设计取舍

这套配置覆盖了一些 tmux 默认键位，都在这里列清楚，免得换机器时踩坑：

| 默认键位 | 原功能 | 现在 | 说明 |
|---|---|---|---|
| `%` / `"` | 左右 / 上下分屏 | 已解绑 | 换成 `\|` / `-` |
| `&` | 关窗口（带确认） | 已解绑 | 统一走 `C-a X` |
| `x` | 关面板（带确认） | 关面板（带自定义确认文案） | 行为一致 |
| `Space` | next-layout 轮换布局 | 临时 shell 弹窗 | 想换回布局循环就删掉那一行 |
| `s` | choose-tree 会话树 | sesh picker | `C-a w` 仍然是原生树状总览 |
| `<` / `>` | 窗口 / 面板的 display-menu | 交换面板 | 菜单没了，`C-a w` 可替代 |
| `l` | last-window | 右移面板 | last-window 挪到 `C-a C-l` |
| `-` | delete-buffer | 上下分屏 | 删缓冲很少手动用 |
| `L` | switch-client -l | 面板加宽 | — |
| `v`（copy-mode） | 矩形选择 | 开始选择 | 矩形选择仍可用 `C-v`；更接近 vim |
| `C-b` | send-prefix | 第二前缀 | `C-b C-b` 发字面 `^B` |

### 已知的外部键位冲突

- **`Alt + 方向键`** 被 root 表占用（切面板），会盖掉 bash/readline 里 `Alt+←/→` 的按词跳转，nvim 里同类绑定也会失效。要是更依赖按词跳转，删掉 `bind -n M-Left/M-Right` 两行即可。
- **`C-a` 前缀**与 readline 的行首键、vim 里 `C-a` 自增数字冲突。行首用 `C-a C-a` 解决；vim 用户如果实在别扭，可以把前缀换成 `C-Space`，只保留 `C-b` 作第二前缀。
- **`Shift + ←/→`**（切窗口）在个别终端/应用里可能自己有用，冲突时删掉 `bind -n S-Left/S-Right`。

## 文件说明

```
tmux.conf               # 主配置，安装到 ~/.tmux.conf
bin/yazi-popup          # C-a y：popup 里跑 yazi，退出后把 cwd 写回调用它的面板
bin/zcd                 # C-a C-f：zoxide + fzf 选目录后 cd 回去
docs/keymap-guide.md    # 更长的键位说明与排障（写于 2026-12-07，表格以本 README 为准）
install.sh              # 安装 / 重载
```

`yazi-popup` 和 `zcd` 里都有一段关键处理：`display-popup` 的命令行里 `#{pane_id}` 不会被展开，所以脚本自己向 tmux 查当前 pane，退出时用 `tmux send-keys` 把 `cd -- '<dir>'` 发给那个面板。这要求面板里跑的是 shell；如果跑的是 nvim/htop 之类的全屏程序，`cd` 会被当成普通按键喂进去。
