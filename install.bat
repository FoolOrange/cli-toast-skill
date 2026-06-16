@echo off
chcp 65001 >nul
title Toasty 安装程序
setlocal enabledelayedexpansion

echo ============================================
echo   Toasty Notification - 一键安装
echo ============================================
echo.

REM ---- 1. 检查管理员权限（可选，不强制） ----
REM 大多数操作在 HKCU 级别，不需要管理员

REM ---- 2. 获取脚本所在目录 ----
set "SCRIPT_DIR=%~dp0"
set "EXE_SRC=%SCRIPT_DIR%toasty-ng.exe"
set "INSTALL_DIR=%LOCALAPPDATA%\toasty"

if not exist "%EXE_SRC%" (
    echo [错误] 找不到 toasty-ng.exe
    echo        请确保 install.bat 和 toasty-ng.exe 在同一个目录。
    pause
    exit /b 1
)

echo [1/4] 部署 toasty-ng.exe ...
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
copy /Y "%EXE_SRC%" "%INSTALL_DIR%\toasty-ng.exe" >nul
if %errorlevel% neq 0 (
    echo [错误] 复制失败
    pause
    exit /b 1
)
echo   ✓ 已复制到 %INSTALL_DIR%\toasty-ng.exe

REM ---- 3. 加入用户 PATH ----
echo [2/4] 配置 PATH ...
powershell -Command ^
    "$p=[Environment]::GetEnvironmentVariable('Path','User');" ^
    "if ($p -notlike '*toasty*') {" ^
        "[Environment]::SetEnvironmentVariable('Path'," ^
            "'%INSTALL_DIR%;$p','User');" ^
        "echo '  ✓ 已加入 PATH'" ^
    "} else { echo '  - PATH 中已存在，跳过' }"

REM ---- 4. 注册 AUMID + 协议处理器 ----
echo [3/4] 注册通知协议 ...
"%INSTALL_DIR%\toasty-ng.exe" --register >nul
if %errorlevel% equ 0 (
    echo   ✓ 注册成功
) else (
    echo   [警告] 注册失败，可稍后手动运行 toasty-ng --register
)

REM ---- 5. 安装 Claude Code hook ----
echo [4/4] 安装 Claude Code 通知 hook ...
"%INSTALL_DIR%\toasty-ng.exe" --install claude >nul 2>&1
if %errorlevel% equ 0 (
    echo   ✓ Claude Code hook 已安装
) else (
    echo   - Claude Code 未检测到，跳过（可稍后手动安装）
)

echo.
echo ============================================
echo   安装完成！发送一条测试通知：
echo.
echo     toasty-ng "Hello World" -t "Toasty"
echo.
echo   或直接测试：
echo     "%INSTALL_DIR%\toasty-ng.exe" "安装成功" -t "Toasty"
echo ============================================
echo.
pause
