# Toasty Notification Pack

Windows Toast 通知工具包。给 Claude Code、Reasonix 等 AI CLI 工具配上桌面弹窗。

## 文件说明

```
toasty-pack/
├── toasty-ng.exe     # 主程序（零依赖，单 exe）
├── install.bat       # 一键安装脚本
├── notify-done.md    # Reasonix skill 文件
└── README.md         # 本文件
```

## 快速安装（2 分钟）

### 方法 A：一键安装

```cmd
# 双击 install.bat，或：
install.bat
```

自动完成：
1. 复制 `toasty-ng.exe` 到 `%LOCALAPPDATA%\toasty\`
2. 加入用户 PATH
3. 注册 AUMID + 协议处理器（点击 toast 回到窗口）
4. 安装 Claude Code hook（如检测到 Claude Code）

### 方法 B：手动安装

```cmd
# 1. 部署
mkdir "%LOCALAPPDATA%\toasty"
copy toasty-ng.exe "%LOCALAPPDATA%\toasty\"

# 2. 加 PATH
powershell -Command "$p=[Environment]::GetEnvironmentVariable('Path','User'); [Environment]::SetEnvironmentVariable('Path','%LOCALAPPDATA%\toasty;%p','User')"

# 3. 注册
"%LOCALAPPDATA%\toasty\toasty-ng.exe" --register
```

> 安装后**重启终端**让 PATH 生效。

## 验证安装

```cmd
toasty-ng "安装成功" -t "Toasty"
```

右下角应该弹出 toast 通知，点击可回到当前窗口。

## 给 Claude Code 用

### 自动安装 hook

```cmd
toasty-ng --install claude
```

这会在 `~/.claude/settings.json` 添加一个 Stop hook。以后每次 Claude Code 完成任务，自动弹 toast。

效果：`"Claude Code" → "Task complete"`，点击回到终端。

### 查看安装状态

```cmd
toasty-ng --status
```

### 卸载 hook

```cmd
toasty-ng --uninstall
```

## 给 Reasonix 用

### 安装 notify-done skill

将 `notify-done.md` 复制到：

```
%USERPROFILE%\.reasonix\skills\notify-done.md
```

然后在 Reasonix 中调用：

```
# 任务完成通知
/run notify-done {"message":"审查完成","cli":"Reasonix"}

# 权限请求（需 BurntToast）
/run notify-done {"message":"是否允许执行？","cli":"Reasonix","id":"consent-1","consent":true}
```

### 自动降级链

如果电脑上没有 toasty-ng，skill 会自动降级：

```
toasty-ng  →  BurntToast  →  msg *
  (最优先)    (需安装模块)    (Windows 原生弹窗)
```

### 安装 BurntToast（降级方案）

不想用 toasty-ng 的话，可以只装 BurntToast：

```powershell
Install-Module -Name BurntToast -Force -Scope CurrentUser -AllowClobber
```

## toasty-ng 命令参考

```
toasty-ng <消息> [-t 标题] [选项]

选项：
  -t, --title <文本>    通知标题
  --app <名称>          指定 AI CLI 预设 (claude/copilot/gemini/codex/cursor)
  -i, --icon <路径>     自定义图标
  --install [agent]     安装 AI CLI hook
  --uninstall           卸载所有 hook
  --status              查看安装状态
  --register            重新注册通知
  --dry-run             预览模式（不实际执行）
  -v, --version         版本号
  -h, --help            帮助

示例：
  toasty-ng "编译完成" -t "构建"
  toasty-ng "Task done" --app claude
  toasty-ng --install claude
  toasty-ng --status
```

## 常见问题

**Q: 通知没弹出来？**
- 检查 Windows 专注助手（Focus Assist）是否开启
- 运行 `toasty-ng --register` 重新注册
- 检查 Windows 设置 > 系统 > 通知 > Toasty 是否启用

**Q: 点 toast 没回到窗口？**
- 确认 `toasty-ng --status` 显示注册正常
- 重装：`toasty-ng --register`

**Q: toasty-ng 命令找不到？**
- 重启终端
- 手动检查 `%LOCALAPPDATA%\toasty\toasty-ng.exe` 是否存在
- 用完整路径执行

## 技术说明

- 语言：C++20 / WinRT
- 依赖：无（Windows 10+ 自带 API）
- 大小：~750 KB
- 原理：直接调用 `Windows.UI.Notifications` API，AUMID 通过 Start Menu 快捷方式注册
