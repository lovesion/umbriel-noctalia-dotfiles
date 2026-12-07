[简体中文](README.md) · [English](README.en.md)

# umbriel-noctalia-dotfiles

一套能每天用的 [Umbriel](https://docs.noctalia.dev/umbriel/) + [Noctalia](https://noctalia.dev/)
桌面配置：上下双栏、从 labwc 迁过来的键位、wofi 窗体菜单，以及几个围绕
Wayland 原生微信/QQ 的小工具。

不是安装器，也不是完整系统镜像。这里只有我实际在跑的配置文件，脱敏后原样
放出来。二进制、字体、壁纸和第三方插件都不随仓库分发。

测试环境：Arch / CachyOS，Umbriel `0.1.0.r1813`，Noctalia `5.6.0`。

## 里面有什么

```
config/umbriel/config.toml      合成器配置：环境、键位、窗口/图层规则
config/umbriel/outputs.toml.example  显示器示例（需要按机器改）
config/noctalia/config.toml     Noctalia 的静态配置（通知过滤、插件参数）
config/noctalia/settings.toml   Noctalia 的栏位/主题/插件状态（脱敏版）
config/wofi/                    Alt+F2 / Alt+F3 菜单的样式
bin/runmenu                    wofi 运行命令，重复按键 toggle
bin/winmenu                    wofi 窗体操作菜单，贴目标窗口弹出
bin/xwayland-app-toggle        微信/QQ 显隐：最小化、托盘 Activate、按需启动
bin/toggle-wechat, toggle-qq   上面脚本的两个入口
docs/keybinds.md               键位表
install.sh                     复制到 $HOME，替换 @HOME@，先备份
```

## 安装

```bash
git clone https://github.com/lovesion/umbriel-noctalia-dotfiles.git
cd umbriel-noctalia-dotfiles
./install.sh --dry-run     # 先看会写哪些文件
./install.sh
```

安装前请退出 Noctalia 会话：它会把 `settings.toml` 留在内存里，运行中覆盖会
在下次写盘时被冲掉。脚本检测到 `noctalia` 进程会直接拒绝。

装完还有三步：

1. 改 `~/.config/umbriel/outputs.toml`。示例按 `eDP-1` 和 2560x1600@165 写，
   你的接口名和模式大概率不一样，用 `umbriel outputs` 查。
2. 检查键位里带 `@HOME@` 的几行（安装时已经替换成真实路径）；不用微信/QQ 就
   把对应条目删掉。
3. 装好字体和光标。仓库不带任何二进制。

第一次登录建议留一个 TTY（`Ctrl+Alt+F2`），配置写错时 `umbriel config
validate` 能指出行号。

## 依赖

| 用途 | 包 / 程序 |
| --- | --- |
| 合成器 | `umbriel`，可选 `umbriel-settings` |
| 桌面壳 | `noctalia`，可选 `noctalia-greeter` |
| 栏位插件 | `umbriel-companion`、`umbriel-displays`、`umbriel-settings`、`screen_recorder`、`lyrics`、`super-caffeine`、`dropkitty`、`stdout`、`file-search`、`cmd-runner` |
| 终端 / 文件管理器 | `kitty`、`luciole`（可换成任意） |
| 菜单 | `wofi`、`jq`（`winmenu` 解析 `umbriel windows -j`） |
| 显隐脚本 | `python3`、`xdotool`、`dbus-send` |
| 输入法 | `fcitx5`（配置里是 fcitx 的 Qt/GTK 变量，不用可删） |
| 字体 / 光标 | `noto-fonts`、`bibata-cursor-theme`；等宽字体自选 |

插件在 Noctalia 的插件市场里装，`[plugins]` 段只负责启用和来源。

## 几个设计点

**双栏。** 上栏是状态（工作区、活动窗口、媒体、歌词、系统托盘），下栏是任务
和资源（CPU/RAM/网络、taskbar）。上栏留了一块 `dead_zone` 接滚轮，指针压在栏
上也能用 `Mod+滚轮` 切工作区。

**键位是迁移来的，不是默认值。** `[keybinds]` 一旦出现就整体替换内置键位，
所以常用的都得自己列全。`Mod+Shift+R` 特意从「循环窗口宽度」改成「重载配置」，
和 labwc 的习惯对齐；窗口宽度改用 `Mod+R` / `Mod+Equal`。

**窗口规则补客户端的短板。** Wayland 客户端不能自己定位，kitty 的固定大小和
右上角位置、Noctalia 面板的浮动尺寸、画中画的角落，都写在 `[[window_rule]]`
里。这些数字是按 2560x1600 调的，换屏幕要跟着改。

**模糊分两种。** 栏和桌面组件贴在壁纸上，模糊走缓存；通知、dock、面板、OSD
浮在窗口上，必须实时模糊后面内容，所以单独一条 `layer_rule` 把
`blur_optimized` 关掉。

**微信/QQ 走原生 Wayland。** `bin/xwayland-app-toggle` 不用「移出屏幕」这种假
显隐：窗口可见时发最小化，收进托盘时发 StatusNotifierItem 的 `Activate`（等价
于点托盘）。微信启动时去掉 `DISPLAY` 并强制 `QT_QPA_PLATFORM=wayland`，否则
XDG portal 不注册全局快捷键，截图也会退化成 X11 抓屏，结果是空白。

## 脱敏做了什么

公开仓库里不应该出现能定位到具体机器或人的东西。这一版处理了：

- 所有绝对路径改成 `@HOME@`，`install.sh` 安装时替换；
- 显示器型号串（面板厂 + 型号）换成通用的 `eDP-1` 示例；
- 删掉 `[location]`（城市）、Steam 账号、壁纸与 mpvpaper 缓存路径；
- 删掉按输出保存的锁屏布局（Noctalia 会自己重建）；
- 界面字体从带微信表情字形的本地字体改回 `Noto Sans`；
- 代理段改成注释示例，不写死端口；
- 不包含任何 token、密钥、主机、用户名。

提交前可以自己扫一遍：

```bash
grep -RInE '/home/|@|token|secret|password' . --exclude-dir=.git
```

## 已知限制

- `settings.toml` 的 `config_version = 20` 对应 Noctalia 5.6；升级后字段可能
  被重写，属正常。
- 插件 ID 和上游仓库会变。装不上时先看插件市场里的实际 ID。
- 上栏厚度、`ui_scale = 1.25`、kitty 的 1374x838 都是 16:10 高分屏参数。
- 仓库只覆盖桌面壳；systemd、内核参数、VFIO、显示管理器不在这里。

## 许可

MIT。配置里的注释引用了 Umbriel 官方文档的段落结构，键位和规则本身是我自己
写的。
