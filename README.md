# CSOL Idle Plugin

**v35** · Windows · AutoHotkey v2

**先安装 / Install first** · [AutoHotkey v2](https://www.autohotkey.com/) · [简体中文](#简体中文) · [English](#english)

| 下载 / Download | 操作手册 / User guide | 功能说明 / Features |
|---|---|---|
| [简体中文 ZIP](dist/CSOL-Idle-Plugin-v35-zh.zip) | [📖 操作手册](docs/GUIDE.zh.md) | [功能说明](docs/FEATURES.zh.md) |
| [English ZIP](dist/CSOL-Idle-Plugin-v35-eng.zip) | [📖 User guide](docs/GUIDE.eng.md) | [Features](docs/FEATURES.eng.md) |

[双语包 / Bilingual ZIP](dist/CSOL-Idle-Plugin-v35-bilingual.zip) · [反馈与贡献 / Contribute](CONTRIBUTING.md)

## 简体中文

**先在 Windows 上下载并安装 [AutoHotkey v2](https://www.autohotkey.com/)。** 请选择 v2，v1 无法运行本脚本。压缩包不含安装程序。

CSOL Idle Plugin 是独立运行的 Windows 控制面板。你可以指定一个游戏窗口，控制移动、攻击和换弹，并查看 TOTAL KILL 当前值及每五分钟的记录。

> **全部停止 • Ctrl+Alt+F10**。默认开启的前台切换会移动真实鼠标并连续左击。只想看计分栏时，请先取消“每5分钟切入”，也不要按 Ctrl+Alt+T。

### 第一次运行

1. 解压到可写文件夹，退出其他版本，仅启动 [CSOL-Idle-Plugin-v35.zh-CN.ahk](CSOL-Idle-Plugin-v35.zh-CN.ahk)。
2. 在游戏内按 **Ctrl+Alt+F7**，核对标题、程序和 PID 后确认。先将面板击杀数与游戏左侧数字对照。
3. 默认键盘攻击使用 J 和 K。先在游戏里设置主、副攻击，再按 **Ctrl+Alt+G** 测试随机移动和主攻击。用 **Ctrl+Alt+F10** 停止。

仅在允许自动化的环境中使用。不同客户端可能忽略后台输入。读数过期或无法识别时，5000 全停可能失效，请设置独立计时并留意实际画面。

[操作手册与全部 21 个快捷键](docs/GUIDE.zh.md) · [功能说明与默认值](docs/FEATURES.zh.md)

## English

**First, download and install [AutoHotkey v2](https://www.autohotkey.com/) on Windows.** Choose v2. Version 1 cannot run this script. The ZIP does not include the installer.

CSOL Idle Plugin is a standalone Windows control panel. Bind a game window to control movement, firing and reloading, then compare the live TOTAL KILL reading with a five-minute sample.

> **Stop all • Ctrl+Alt+F10**. Scheduled visits are on by default and move the real pointer and repeatedly left-click. For monitoring only, disable scheduled visits and avoid Ctrl+Alt+T.

### First run

1. Extract to a writable folder, exit previous copies and run only [CSOL-Idle-Plugin-v35.en.ahk](CSOL-Idle-Plugin-v35.en.ahk).
2. In the game, press **Ctrl+Alt+F7**. Check the title, process and PID before confirming. Compare the live reading with the left counter in the game.
3. Map J and K to primary and secondary fire in the game. Press **Ctrl+Alt+G** to test shuffled movement with primary fire. Stop with **Ctrl+Alt+F10**.

Use only where automation is permitted. Some clients ignore background input. Stale or missing readings can prevent the 5,000-kill stop. Set a separate timer and check the game yourself.

[User guide and all 21 shortcuts](docs/GUIDE.eng.md) · [Feature reference and defaults](docs/FEATURES.eng.md)
