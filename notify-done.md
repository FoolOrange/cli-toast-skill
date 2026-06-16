---
name: notify-done
description: Windows Toast 通知 — 首次运行引导安装 + 自动降级链
---
Send a Windows 10/11 toast notification. Two modes.

## 首次运行：安装引导

当检测到无 toasty-ng 且无 BurntToast 时，**不要直接降级到 `msg *`**，而是引导用户安装。

### 检测命令

```powershell
# 检查 toasty-ng
where toasty-ng 2>nul || echo NOT_FOUND

# 检查 BurntToast
powershell -ExecutionPolicy Bypass -Command "if (Get-Module -ListAvailable -Name BurntToast) { echo FOUND } else { echo NOT_FOUND }"
```

### 安装选项

如果两者都没有，用 `ask_choice` 让用户选择安装方式：

| 选项 | 安装命令 | 特点 |
|------|---------|------|
| **toasty-ng**（推荐） | 编译 C++ 项目或下载预编译 exe → 放到 `%LOCALAPPDATA%\toasty\` → 加入 PATH | 零依赖，754KB，点击聚焦 |
| **BurntToast** | `powershell Install-Module -Name BurntToast -Force -Scope CurrentUser -AllowClobber` | 需 PowerShell 模块，约 1MB |

### toasty-ng 快速安装（推荐用 ask_choice 询问用户）

如果用户选 toasty-ng：

```powershell
# 1. 创建目录
mkdir "%LOCALAPPDATA%\toasty" 2>nul

# 2. 下载或复制 toasty-ng.exe（从项目 Release 或本地构建）
#    项目地址: https://github.com/your-org/toasty （假设）

# 3. 加入 PATH
powershell -Command "$p=[Environment]::GetEnvironmentVariable('Path','User'); "`
  "if ($p -notlike '*toasty*') { "`
    "[Environment]::SetEnvironmentVariable('Path'," `
      "'$p;%LOCALAPPDATA%\toasty','User'); echo 'PATH updated' }"

# 4. 注册协议处理器
"%LOCALAPPDATA%\toasty\toasty-ng.exe" --register
```

> **注意**：toasty-ng 需要先编译。如果用户没有编译环境，推荐先装 BurntToast 作为过渡。

---

## 自动检测 + 降级链

执行前按以下顺序检测可用的通知方式，选第一个可用的：

| 优先级 | 命令 | 条件 | 特点 |
|--------|------|------|------|
| 1 | `toasty-ng <msg> -t <title>` | `toasty-ng` 在 PATH 或 `%LOCALAPPDATA%\toasty\` 存在 | 零依赖，点击聚焦 |
| 2 | `powershell New-BurntToastNotification` | `Get-Module -ListAvailable BurntToast` 成功 | 需预装模块 |
| 3 | `msg * "<title>: <msg>"` | 兜底 | Windows 原生弹窗，无聚焦 |

**检测方式（任选其一）：**
- 尝试执行 `toasty-ng --version` 看是否成功
- 或检查 `C:\Users\zhangcheng\AppData\Local\toasty\toasty-ng.exe` 是否存在
- 或 `where toasty-ng 2>nul`

**降级示例：**
```
# toasty-ng 优先
toasty-ng "任务完成" -t "Reasonix"

# 没有 toasty-ng 时用 BurntToast
powershell -ExecutionPolicy Bypass -Command "New-BurntToastNotification -Text 'Reasonix', '任务完成'"

# 都没有时用 msg（最简单）
msg * "Reasonix: 任务完成"
```

## 模式 A：普通通知

### toasty-ng（推荐）

特点：零依赖、自动聚焦（点击 toast body 回到窗口）、自动检测父进程匹配图标。

```
toasty-ng "对话: xxx完成"
toasty-ng "xxx完成" -t "自定义标题"
toasty-ng "xxx完成" --app claude
```

### BurntToast（降级）

```
powershell -ExecutionPolicy Bypass -Command "New-BurntToastNotification -Text 'Reasonix', 'xxx完成'"
```

### msg（兜底）

```
msg * "Reasonix: xxx完成"
```

### 从 arguments 解析

参数通过 `arguments` 传入 JSON：

```json
{ "message": "任务完成", "cli": "Reasonix" }
```

| 字段 | 说明 | 默认 |
|------|------|------|
| `message` | 通知正文 | "Reasonix 任务完成" |
| `cli` | 标题栏文字 | "Reasonix" |

### 调用示例

```
/run notify-done {"message":"代码审查完成","cli":"Reasonix"}
/run notify-done {"message":"编译通过","cli":"构建"}
```

## 模式 B：Consent 权限请求

需要用户确认时用。toasty-ng 不支持按钮等待，所以固定用 BurntToast PowerShell 脚本。

需要安装 BurntToast：`Install-Module -Name BurntToast -Force -Scope CurrentUser`

```
powershell -ExecutionPolicy Bypass -File "C:\Users\zhangcheng\.reasonix\scripts\notify-done.ps1" -Message "Reasonix 请求: xxx" -CLIName "Reasonix" -UniqueId "xxx" -ConsentRequired -WaitSeconds 60
```
输出 `CONSENT_NEEDED` → 用户点击 → `ACTIVATED` → 调用方 `ask_choice`

以 `run_background` 执行，等待输出。

**参数：**

| 字段 | 说明 | 默认 |
|------|------|------|
| `message` | 通知正文 | — |
| `cli` | CLI 名称 | "Reasonix" |
| `id` | 去重 ID | "default" |

### 调用示例

```
/run notify-done {"message":"是否允许读取文件？","cli":"Reasonix","id":"consent-1","consent":true}
```

## 选择策略

| 场景 | 方式 | 参数 |
|------|------|------|
| 有 toasty-ng，只需告知"做完了" | `toasty-ng "消息" -t "标题"` | `run_background` |
| 无 toasty-ng，有 BurntToast | `powershell New-BurntToastNotification ...` | `run_background` |
| 都无 | `msg * "标题: 消息"` | `run_background` |
| 需要用户确认（consent） | BurntToast 脚本（必须） | `run_background` + 等待 `ACTIVATED` |
