@echo off
title Windows提权实验环境一键部署脚本 v2.0
color 0A
mode con: cols=80 lines=40

REM ##################################################
REM # 免责声明: 仅用于合法的渗透测试学习和授权安全评估   #
REM # 请在隔离的虚拟机环境中使用，切勿用于非法用途！     #
REM ##################################################

:MAIN_MENU
cls
echo ========================================
echo    WINDOWS提权实验环境一键部署脚本
echo ========================================
echo.
echo 请选择部署模式:
echo.
echo [1] 完整部署（推荐）
echo     - 关闭所有安全功能
echo     - 配置所有经典提权漏洞
echo     - 安装常用工具
echo.
echo [2] 仅配置安全设置
echo     - 只关闭Defender/防火墙/UAC等
echo     - 不创建漏洞环境
echo.
echo [3] 仅创建漏洞环境
echo     - 假设安全功能已关闭
echo     - 只配置提权漏洞
echo.
echo [4] 仅安装提权工具
echo.
echo [5] 自定义选择配置项
echo.
echo [6] 恢复安全设置（实验后）
echo.
echo [0] 退出
echo.
set /p choice=请选择 [0-6]: 

if "%choice%"=="1" goto FULL_DEPLOY
if "%choice%"=="2" goto SECURITY_ONLY
if "%choice%"=="3" goto VULNS_ONLY
if "%choice%"=="4" goto TOOLS_ONLY
if "%choice%"=="5" goto CUSTOM
if "%choice%"=="6" goto RESTORE
if "%choice%"=="0" exit
goto MAIN_MENU

REM ###########################################################
REM # 1. 完整部署模式
REM ###########################################################

:FULL_DEPLOY
cls
echo [*] 开始完整部署提权实验环境...
echo [*] 预计需要5-10分钟，请耐心等待...
timeout /t 2 /nobreak >nul

REM 检查管理员权限
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] 请以管理员身份运行此脚本！
    pause
    exit /b 1
)

echo [1/6] 创建部署日志...
set LOG_FILE=C:\PrivEsc-Deploy-Log.txt
echo ======================================== > %LOG_FILE%
echo 提权环境部署日志 - %date% %time% >> %LOG_FILE%
echo ======================================== >> %LOG_FILE%
echo. >> %LOG_FILE%

echo [2/6] 关闭所有安全功能...
call :DISABLE_SECURITY
if %ERRORLEVEL% neq 0 (
    echo [!] 安全功能配置失败！
    goto ERROR_EXIT
)

echo [3/6] 创建提权漏洞环境...
call :CREATE_VULNERABILITIES
if %ERRORLEVEL% neq 0 (
    echo [!] 漏洞环境创建失败！
    goto ERROR_EXIT
)

echo [4/6] 安装提权工具包...
call :INSTALL_TOOLS
if %ERRORLEVEL% neq 0 (
    echo [!] 工具安装失败！
    goto ERROR_EXIT
)

echo [5/6] 创建测试用户...
call :CREATE_TEST_USERS
if %ERRORLEVEL% neq 0 (
    echo [!] 用户创建失败！
    goto ERROR_EXIT
)

echo [6/6] 配置网络和共享...
call :CONFIGURE_NETWORK
if %ERRORLEVEL% neq 0 (
    echo [!] 网络配置失败！
    goto ERROR_EXIT
)

echo [+] 完整部署完成！
echo [+] 部署日志: %LOG_FILE%
echo.
echo [*] 强烈建议重启系统使所有配置生效
echo.
set /p reboot=是否立即重启？(Y/N): 
if /i "%reboot%"=="Y" (
    shutdown /r /t 30 /c "提权实验环境配置完成，系统将在30秒后重启..."
    echo [*] 系统将在30秒后重启...
) else (
    echo [*] 请手动重启系统以应用所有配置
)
pause
exit /b 0

:ERROR_EXIT
echo [!] 部署过程中出现错误
echo [!] 请检查日志文件: %LOG_FILE%
pause
exit /b 1

REM ###########################################################
REM # 2. 仅配置安全设置
REM ###########################################################

:SECURITY_ONLY
cls
echo [*] 开始配置安全设置...
call :DISABLE_SECURITY
echo [+] 安全设置配置完成！
echo [*] 需要重启系统使设置生效
pause
goto MAIN_MENU

REM ###########################################################
REM # 3. 仅创建漏洞环境
REM ###########################################################

:VULNS_ONLY
cls
echo [*] 开始创建漏洞环境...
call :CREATE_VULNERABILITIES
echo [+] 漏洞环境创建完成！
pause
goto MAIN_MENU

REM ###########################################################
REM # 4. 仅安装提权工具
REM ###########################################################

:TOOLS_ONLY
cls
echo [*] 开始安装提权工具包...
call :INSTALL_TOOLS
echo [+] 工具安装完成！
pause
goto MAIN_MENU

REM ###########################################################
REM # 5. 自定义配置
REM ###########################################################

:CUSTOM
cls
echo ========================================
echo         自定义配置选项
echo ========================================
echo.
echo 请选择要配置的项目（可多选，用逗号分隔）:
echo.
echo [A] 关闭Windows Defender
echo [B] 关闭防火墙
echo [C] 关闭UAC（用户账户控制）
echo [D] 创建服务提权漏洞
echo [E] 启用AlwaysInstallElevated
echo [F] 配置弱文件权限
echo [G] 创建计划任务漏洞
echo [H] 安装提权工具包
echo [I] 创建测试用户
echo [J] 配置网络共享
echo.
echo [X] 全选
echo [0] 返回主菜单
echo.
set /p custom_choice=请选择: 

if "%custom_choice%"=="0" goto MAIN_MENU

REM 根据选择调用相应的函数
if not "%custom_choice%"=="" (
    echo %custom_choice% | find "A" >nul && call :DISABLE_DEFENDER
    echo %custom_choice% | find "B" >nul && call :DISABLE_FIREWALL
    echo %custom_choice% | find "C" >nul && call :DISABLE_UAC
    echo %custom_choice% | find "D" >nul && call :CREATE_SERVICE_VULNS
    echo %custom_choice% | find "E" >nul && call :ENABLE_ALWAYS_INSTALL_ELEVATED
    echo %custom_choice% | find "F" >nul && call :SET_WEAK_PERMISSIONS
    echo %custom_choice% | find "G" >nul && call :CREATE_SCHEDULED_TASK_VULNS
    echo %custom_choice% | find "H" >nul && call :INSTALL_TOOLS
    echo %custom_choice% | find "I" >nul && call :CREATE_TEST_USERS
    echo %custom_choice% | find "J" >nul && call :CONFIGURE_NETWORK
    echo %custom_choice% | find "X" >nul && call :DISABLE_SECURITY && call :CREATE_VULNERABILITIES && call :INSTALL_TOOLS
)

echo [+] 自定义配置完成！
pause
goto MAIN_MENU

REM ###########################################################
REM # 6. 恢复安全设置
REM ###########################################################

:RESTORE
cls
echo [警告] 这将恢复所有安全设置！
echo [警告] 提权漏洞环境将被保留，但安全功能将重新启用
echo.
set /p confirm=确定要恢复安全设置吗？(Y/N): 
if /i not "%confirm%"=="Y" goto MAIN_MENU

echo [*] 开始恢复安全设置...
call :RESTORE_SECURITY
echo [+] 安全设置已恢复！
echo [*] 需要重启系统使设置生效
pause
goto MAIN_MENU

REM ###########################################################
REM # 函数定义区域
REM ###########################################################

REM ========== 函数: 禁用所有安全功能 ==========
:DISABLE_SECURITY
echo. >> %LOG_FILE%
echo [DISABLE_SECURITY] 开始时间: %time% >> %LOG_FILE%
call :DISABLE_DEFENDER
call :DISABLE_FIREWALL
call :DISABLE_UAC
call :DISABLE_OTHER_SECURITY
echo [DISABLE_SECURITY] 完成时间: %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 禁用Windows Defender ==========
:DISABLE_DEFENDER
echo [*] 禁用Windows Defender...
echo [DEFENDER] 开始禁用Defender - %time% >> %LOG_FILE%

REM 方法1: 通过注册表彻底禁用
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /t REG_DWORD /d 1 /f >nul 2>&1
if %errorlevel% equ 0 (echo [+] 注册表禁用成功 >> %LOG_FILE%) else (echo [-] 注册表禁用失败 >> %LOG_FILE%)

REM 方法2: 禁用实时保护
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableOnAccessProtection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableScanOnRealtimeEnable /t REG_DWORD /d 1 /f >nul 2>&1

REM 方法3: 禁用云保护
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v SpyNetReporting /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v SubmitSamplesConsent /t REG_DWORD /d 2 /f >nul 2>&1

REM 方法4: 停止并禁用服务
net stop WinDefend >nul 2>&1
net stop WdNisSvc >nul 2>&1
sc config WinDefend start= disabled >nul 2>&1
sc config WdNisSvc start= disabled >nul 2>&1
sc config Sense start= disabled >nul 2>&1

REM 方法5: 通过组策略禁用（如果可用）
if exist "%SystemRoot%\System32\GroupPolicy\Machine" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" /v ForceUpdateFromMU /t REG_DWORD /d 0 /f >nul 2>&1
)

REM 方法6: 删除Defender计划任务
schtasks /Change /TN "Microsoft\Windows\Windows Defender\Windows Defender Cache Maintenance" /DISABLE >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\Windows Defender\Windows Defender Cleanup" /DISABLE >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan" /DISABLE >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\Windows Defender\Windows Defender Verification" /DISABLE >nul 2>&1

echo [+] Windows Defender 已禁用
echo [DEFENDER] Defender禁用完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 禁用防火墙 ==========
:DISABLE_FIREWALL
echo [*] 禁用防火墙...
echo [FIREWALL] 开始禁用防火墙 - %time% >> %LOG_FILE%

REM 禁用所有配置文件
netsh advfirewall set allprofiles state off >nul 2>&1
if %errorlevel% equ 0 (echo [+] 防火墙已关闭 >> %LOG_FILE%) else (echo [-] 防火墙关闭失败 >> %LOG_FILE%)

REM 禁用防火墙服务
sc config MpsSvc start= disabled >nul 2>&1
net stop MpsSvc >nul 2>&1

REM 添加允许所有连接的规则
netsh advfirewall firewall add rule name="ALLOW ALL IN" dir=in action=allow >nul 2>&1
netsh advfirewall firewall add rule name="ALLOW ALL OUT" dir=out action=allow >nul 2>&1

echo [+] 防火墙已禁用
echo [FIREWALL] 防火墙禁用完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 禁用UAC ==========
:DISABLE_UAC
echo [*] 禁用用户账户控制(UAC)...
echo [UAC] 开始禁用UAC - %time% >> %LOG_FILE%

REM 完全禁用UAC
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v PromptOnSecureDesktop /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableInstallerDetection /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableSecureUIAPaths /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableUIADesktopToggle /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableVirtualization /t REG_DWORD /d 0 /f >nul 2>&1

REM 禁用UAC文件虚拟化
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableVirtualization /t REG_DWORD /d 0 /f >nul 2>&1

echo [+] UAC已禁用
echo [UAC] UAC禁用完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 禁用其他安全功能 ==========
:DISABLE_OTHER_SECURITY
echo [*] 禁用其他安全功能...
echo [OTHER_SECURITY] 开始禁用其他安全功能 - %time% >> %LOG_FILE%

REM 关闭SmartScreen
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableSmartScreen /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /t REG_DWORD /d 0 /f >nul 2>&1

REM 关闭Windows Update
sc config wuauserv start= disabled >nul 2>&1
net stop wuauserv >nul 2>&1

REM 关闭安全中心
sc config wscsvc start= disabled >nul 2>&1
net stop wscsvc >nul 2>&1

REM 关闭错误报告
sc config WerSvc start= disabled >nul 2>&1
net stop WerSvc >nul 2>&1

REM 关闭Windows Telemetry
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1

REM 禁用AMSI (Antimalware Scan Interface)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\AMSI" /v "DisableAMSI" /t REG_DWORD /d 1 /f >nul 2>&1

REM 禁用Powershell日志记录
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" /v EnableScriptBlockLogging /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription" /v EnableTranscripting /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription" /v EnableInvocationHeader /t REG_DWORD /d 0 /f >nul 2>&1

echo [+] 其他安全功能已禁用
echo [OTHER_SECURITY] 其他安全功能禁用完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建所有提权漏洞 ==========
:CREATE_VULNERABILITIES
echo. >> %LOG_FILE%
echo [CREATE_VULNERABILITIES] 开始时间: %time% >> %LOG_FILE%
call :CREATE_SERVICE_VULNS
call :ENABLE_ALWAYS_INSTALL_ELEVATED
call :SET_WEAK_PERMISSIONS
call :CREATE_SCHEDULED_TASK_VULNS
call :CREATE_DLL_HIJACKING
call :CREATE_REGISTRY_VULNS
echo [CREATE_VULNERABILITIES] 完成时间: %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建服务提权漏洞 ==========
:CREATE_SERVICE_VULNS
echo [*] 创建服务提权漏洞...
echo [SERVICE_VULNS] 开始创建服务漏洞 - %time% >> %LOG_FILE%

REM 创建目录
if not exist "C:\VulnServices" mkdir "C:\VulnServices"
if not exist "C:\Program Files\VulnApp" mkdir "C:\Program Files\VulnApp"
if not exist "C:\My Programs\My Service" mkdir "C:\My Programs\My Service"

REM 1. 未引用服务路径漏洞
echo @echo off > "C:\My Programs\My Service\service.bat"
echo echo Vulnerable Service Running >> "C:\My Programs\My Service\service.bat"
echo pause >> "C:\My Programs\My Service\service.bat"

sc create "UnquotedPathService" binPath= "C:\My Programs\My Service\service.bat" start= auto >nul 2>&1
sc description "UnquotedPathService" "Service with unquoted path vulnerability" >nul 2>&1
echo [+] 创建未引用路径服务: UnquotedPathService >> %LOG_FILE%

REM 2. 可写服务二进制文件
copy /Y "%SystemRoot%\System32\calc.exe" "C:\Program Files\VulnApp\vulnservice.exe" >nul 2>&1
sc create "WeakService" binPath= "C:\Program Files\VulnApp\vulnservice.exe" start= auto >nul 2>&1
sc description "WeakService" "Service with weak permissions on binary" >nul 2>&1

REM 3. 可配置服务
sc create "ConfigurableService" binPath= "%SystemRoot%\System32\svchost.exe -k netsvcs" start= demand >nul 2>&1
sc description "ConfigurableService" "Service with configurable settings" >nul 2>&1
sc config "ConfigurableService" binPath= "C:\VulnServices\malicious.exe" >nul 2>&1

REM 4. 设置弱权限
icacls "C:\Program Files\VulnApp" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1
icacls "C:\My Programs" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1
icacls "C:\VulnServices" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1

REM 5. 服务DLL劫持漏洞
if not exist "C:\Windows\Temp\servicedll" mkdir "C:\Windows\Temp\servicedll"
echo // Fake DLL for hijacking > "C:\Windows\Temp\servicedll\fake.dll"
icacls "C:\Windows\Temp\servicedll" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1

echo [+] 服务提权漏洞创建完成
echo [SERVICE_VULNS] 服务漏洞创建完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 启用AlwaysInstallElevated ==========
:ENABLE_ALWAYS_INSTALL_ELEVATED
echo [*] 启用AlwaysInstallElevated...
echo [ALWAYS_INSTALL_ELEVATED] 开始启用 - %time% >> %LOG_FILE%

REM 启用系统级AlwaysInstallElevated
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /t REG_DWORD /d 1 /f >nul 2>&1
if %errorlevel% equ 0 (echo [+] 系统级AlwaysInstallElevated启用成功 >> %LOG_FILE%) else (echo [-] 系统级启用失败 >> %LOG_FILE%)

REM 启用用户级AlwaysInstallElevated
reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /t REG_DWORD /d 1 /f >nul 2>&1
if %errorlevel% equ 0 (echo [+] 用户级AlwaysInstallElevated启用成功 >> %LOG_FILE%) else (echo [-] 用户级启用失败 >> %LOG_FILE%)

REM 创建测试MSI文件
echo // 创建测试MSI文件的脚本 > "C:\VulnServices\create_test_msi.vbs"
echo Set oWi = CreateObject("WindowsInstaller.Installer") >> "C:\VulnServices\create_test_msi.vbs"
echo ' 这里可以添加创建MSI的代码 >> "C:\VulnServices\create_test_msi.vbs"

echo [+] AlwaysInstallElevated已启用
echo [ALWAYS_INSTALL_ELEVATED] 启用完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 设置弱文件权限 ==========
:SET_WEAK_PERMISSIONS
echo [*] 设置弱文件权限...
echo [WEAK_PERMISSIONS] 开始设置弱权限 - %time% >> %LOG_FILE%

REM 创建多个弱权限目录
set VULN_DIRS="C:\Vulnerable" "C:\WeakPermissions" "C:\Temp\Exploit" "C:\ProgramData\WeakDir" "C:\Users\Public\Vuln"

for %%D in (%VULN_DIRS%) do (
    if not exist %%D mkdir %%D
    icacls %%D /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1
    echo [+] 设置弱权限目录: %%D >> %LOG_FILE%
)

REM 设置弱权限系统文件
copy /Y "%SystemRoot%\System32\cmd.exe" "C:\Windows\System32\weakcmd.exe" >nul 2>&1
copy /Y "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" "C:\Windows\System32\weakps.exe" >nul 2>&1

icacls "C:\Windows\System32\weakcmd.exe" /grant "Everyone:F" /Q >nul 2>&1
icacls "C:\Windows\System32\weakps.exe" /grant "Everyone:F" /Q >nul 2>&1

REM 创建PATH环境变量劫持目录
if not exist "C:\EvilBin" mkdir "C:\EvilBin"
echo @echo off > "C:\EvilBin\net.exe"
echo echo This is a fake net.exe >> "C:\EvilBin\net.exe"

REM 添加到PATH（临时）
setx PATH "C:\EvilBin;%PATH%" /M >nul 2>&1

echo [+] 弱文件权限设置完成
echo [WEAK_PERMISSIONS] 弱权限设置完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建计划任务漏洞 ==========
:CREATE_SCHEDULED_TASK_VULNS
echo [*] 创建计划任务漏洞...
echo [SCHEDULED_TASK_VULNS] 开始创建计划任务漏洞 - %time% >> %LOG_FILE%

REM 创建任务目录
if not exist "C:\ScheduledTasks" mkdir "C:\ScheduledTasks"
if not exist "C:\Tasks" mkdir "C:\Tasks"

REM 1. 可写计划任务脚本
echo @echo off > "C:\ScheduledTasks\DailyTask.bat"
echo echo Daily task executed at %date% %time% >> "C:\ScheduledTasks\DailyTask.bat"
echo echo This is a vulnerable scheduled task >> "C:\ScheduledTasks\DailyTask.bat"
echo pause >> "C:\ScheduledTasks\DailyTask.bat"

REM 2. 创建计划任务
schtasks /create /tn "VulnerableTask" /tr "C:\ScheduledTasks\DailyTask.bat" /sc daily /st 09:00 /ru "SYSTEM" /f >nul 2>&1
if %errorlevel% equ 0 (echo [+] 计划任务创建成功: VulnerableTask >> %LOG_FILE%) else (echo [-] 计划任务创建失败 >> %LOG_FILE%)

REM 3. 设置弱权限
icacls "C:\ScheduledTasks" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1
icacls "C:\Tasks" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1

REM 4. 创建更多任务
schtasks /create /tn "Microsoft\Windows\VulnTask1" /tr "C:\Tasks\task1.bat" /sc onstart /ru "SYSTEM" /f >nul 2>&1
schtasks /create /tn "VulnTask2" /tr "cmd.exe /c echo Exploitable" /sc onlogon /ru "SYSTEM" /f >nul 2>&1

REM 5. 创建任务脚本
echo @echo off > "C:\Tasks\task1.bat"
echo echo System startup task >> "C:\Tasks\task1.bat"
echo ping 127.0.0.1 -n 5 >nul >> "C:\Tasks\task1.bat"

echo [+] 计划任务漏洞创建完成
echo [SCHEDULED_TASK_VULNS] 计划任务漏洞创建完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建DLL劫持环境 ==========
:CREATE_DLL_HIJACKING
echo [*] 创建DLL劫持环境...
echo [DLL_HIJACKING] 开始创建DLL劫持环境 - %time% >> %LOG_FILE%

REM 创建多个DLL劫持目录
set DLL_DIRS="C:\DLLHijack" "C:\AppVuln" "C:\Program Files\Common Files\VulnDLL" "C:\Temp\DLLs"

for %%D in (%DLL_DIRS%) do (
    if not exist %%D mkdir %%D
    REM 创建虚假DLL文件
    echo // Fake DLL for hijacking > "%%D\version.dll"
    echo // Fake DLL for hijacking > "%%D\wpcap.dll"
    echo // Fake DLL for hijacking > "%%D\dsound.dll"
    
    icacls %%D /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1
    echo [+] 创建DLL劫持目录: %%D >> %LOG_FILE%
)

REM 创建易受攻击的应用程序
copy /Y "%SystemRoot%\System32\notepad.exe" "C:\DLLHijack\vulnerableapp.exe" >nul 2>&1

REM 修改PATH环境变量以包含DLL劫持目录
setx PATH "C:\DLLHijack;%PATH%" /M >nul 2>&1

echo [+] DLL劫持环境创建完成
echo [DLL_HIJACKING] DLL劫持环境创建完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建注册表漏洞 ==========
:CREATE_REGISTRY_VULNS
echo [*] 创建注册表漏洞...
echo [REGISTRY_VULNS] 开始创建注册表漏洞 - %time% >> %LOG_FILE%

REM 1. 可写注册表项
reg add "HKLM\SOFTWARE\VulnerableApp" /f >nul 2>&1
reg add "HKLM\SOFTWARE\VulnerableApp" /v Test /t REG_SZ /d "Vulnerable" /f >nul 2>&1

REM 2. 设置弱权限（需要PowerShell）
echo # 设置注册表弱权限 > "C:\VulnServices\set_reg_perms.ps1"
echo $key = "HKLM:\SOFTWARE\VulnerableApp" >> "C:\VulnServices\set_reg_perms.ps1"
echo $acl = Get-Acl $key >> "C:\VulnServices\set_reg_perms.ps1"
echo $rule = New-Object System.Security.AccessControl.RegistryAccessRule("Everyone","FullControl","Allow") >> "C:\VulnServices\set_reg_perms.ps1"
echo $acl.SetAccessRule($rule) >> "C:\VulnServices\set_reg_perms.ps1"
echo Set-Acl $key $acl >> "C:\VulnServices\set_reg_perms.ps1"

REM 3. 创建自动运行项（需要高权限）
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v VulnAutoRun /t REG_SZ /d "C:\VulnServices\autorun.exe" /f >nul 2>&1

REM 4. 创建服务DLL注册表项
reg add "HKLM\SYSTEM\CurrentControlSet\Services\VulnService\Parameters" /v ServiceDll /t REG_EXPAND_SZ /d "C:\Windows\Temp\servicedll\fake.dll" /f >nul 2>&1

echo [+] 注册表漏洞创建完成
echo [REGISTRY_VULNS] 注册表漏洞创建完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 安装提权工具包 ==========
:INSTALL_TOOLS
echo [*] 安装提权工具包...
echo [INSTALL_TOOLS] 开始安装工具 - %time% >> %LOG_FILE%

REM 创建工具目录
if not exist "C:\Tools" mkdir "C:\Tools"
if not exist "C:\Tools\PrivEsc" mkdir "C:\Tools\PrivEsc"
if not exist "C:\Tools\Enum" mkdir "C:\Tools\Enum"
if not exist "C:\Tools\Exploits" mkdir "C:\Tools\Exploits"

REM 1. 创建模拟工具文件（实际使用时应替换为真实工具）
echo # Placeholder for PowerSploit > "C:\Tools\PrivEsc\PowerUp.ps1"
echo # Placeholder for Mimikatz > "C:\Tools\PrivEsc\mimikatz.exe"
echo # Placeholder for JuicyPotato > "C:\Tools\Exploits\JuicyPotato.exe"
echo # Placeholder for PrintSpoofer > "C:\Tools\Exploits\PrintSpoofer.exe"

REM 2. 创建枚举脚本
echo # Windows提权枚举脚本 > "C:\Tools\Enum\winpeas.bat"
echo @echo off >> "C:\Tools\Enum\winpeas.bat"
echo echo ======================================== >> "C:\Tools\Enum\winpeas.bat"
echo echo Windows Privilege Escalation Enumeration >> "C:\Tools\Enum\winpeas.bat"
echo echo ======================================== >> "C:\Tools\Enum\winpeas.bat"
echo echo. >> "C:\Tools\Enum\winpeas.bat"
echo echo [*] System Information: >> "C:\Tools\Enum\winpeas.bat"
echo systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"System Type" >> "C:\Tools\Enum\winpeas.bat"
echo echo. >> "C:\Tools\Enum\winpeas.bat"
echo echo [*] User Information: >> "C:\Tools\Enum\winpeas.bat"
echo whoami /all >> "C:\Tools\Enum\winpeas.bat"
echo echo. >> "C:\Tools\Enum\winpeas.bat"
echo echo [*] Network Information: >> "C:\Tools\Enum\winpeas.bat"
echo ipconfig /all >> "C:\Tools\Enum\winpeas.bat"
echo echo. >> "C:\Tools\Enum\winpeas.bat"
echo echo [*] Running Processes: >> "C:\Tools\Enum\winpeas.bat"
echo tasklist >> "C:\Tools\Enum\winpeas.bat"

REM 3. 创建常用提权脚本集合
echo # Privilege Escalation Collection > "C:\Tools\PrivEsc\Collection.bat"
echo @echo off >> "C:\Tools\PrivEsc\Collection.bat"
echo echo 1. Service Enumeration >> "C:\Tools\PrivEsc\Collection.bat"
echo sc query state= all >> "C:\Tools\PrivEsc\Collection.bat"
echo echo. >> "C:\Tools\PrivEsc\Collection.bat"
echo echo 2. Scheduled Tasks >> "C:\Tools\PrivEsc\Collection.bat"
echo schtasks /query /fo LIST /v >> "C:\Tools\PrivEsc\Collection.bat"
echo echo. >> "C:\Tools\PrivEsc\Collection.bat"
echo echo 3. AlwaysInstallElevated Check >> "C:\Tools\PrivEsc\Collection.bat"
echo reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated 2>nul >> "C:\Tools\PrivEsc\Collection.bat"
echo reg query "HKCU\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated 2>nul >> "C:\Tools\PrivEsc\Collection.bat"

REM 4. 下载SysInternals工具（如果联网）
echo [*] 如果要下载真实工具，请取消以下注释:
echo REM powershell -Command "Invoke-WebRequest -Uri 'https://download.sysinternals.com/files/SysinternalsSuite.zip' -OutFile 'C:\Tools\SysinternalsSuite.zip'"
echo REM powershell -Command "Expand-Archive -Path 'C:\Tools\SysinternalsSuite.zip' -DestinationPath 'C:\Tools\SysInternals' -Force"

REM 5. 设置工具目录权限
icacls "C:\Tools" /grant "Everyone:(OI)(CI)F" /T /Q >nul 2>&1

REM 6. 将工具目录添加到PATH
setx PATH "C:\Tools;C:\Tools\PrivEsc;C:\Tools\Enum;%PATH%" /M >nul 2>&1

echo [+] 提权工具包安装完成
echo [*] 工具目录: C:\Tools
echo [INSTALL_TOOLS] 工具安装完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 创建测试用户 ==========
:CREATE_TEST_USERS
echo [*] 创建测试用户...
echo [TEST_USERS] 开始创建测试用户 - %time% >> %LOG_FILE%

REM 激活内置管理员账户
net user administrator /active:yes >nul 2>&1
if %errorlevel% equ 0 (echo [+] 激活administrator账户成功 >> %LOG_FILE%) else (echo [-] 激活失败 >> %LOG_FILE%)

REM 设置简单密码
net user administrator "Admin123!" >nul 2>&1

REM 创建低权限用户
net user lowuser "Lowpass123!" /add >nul 2>&1
if %errorlevel% equ 0 (echo [+] 创建lowuser成功 >> %LOG_FILE%) else (echo [-] 创建lowuser失败 >> %LOG_FILE%)

net user lowuser2 "Lowpass456!" /add >nul 2>&1

REM 创建服务账户
net user svc_account "SvcPass123!" /add >nul 2>&1
net user sql_service "SqlPass123!" /add >nul 2>&1

REM 将低权限用户加入Users组
net localgroup users lowuser /add >nul 2>&1
net localgroup users lowuser2 /add >nul 2>&1

REM 创建弱密码用户（用于密码破解测试）
net user weakuser "password" /add >nul 2>&1
net user weakuser2 "123456" /add >nul 2>&1
net user weakuser3 "admin" /add >nul 2>&1

echo [+] 测试用户创建完成
echo [*] 用户名/密码:
echo [*] administrator / Admin123!
echo [*] lowuser / Lowpass123!
echo [*] lowuser2 / Lowpass456!
echo [*] weakuser / password
echo [TEST_USERS] 测试用户创建完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 配置网络和共享 ==========
:CONFIGURE_NETWORK
echo [*] 配置网络和共享...
echo [NETWORK_CONFIG] 开始配置网络 - %time% >> %LOG_FILE%

REM 开启远程桌面
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f >nul 2>&1
if %errorlevel% equ 0 (echo [+] 远程桌面已开启 >> %LOG_FILE%) else (echo [-] 远程桌面开启失败 >> %LOG_FILE%)

REM 开启远程桌面防火墙例外
netsh advfirewall firewall add rule name="RDP" dir=in action=allow protocol=TCP localport=3389 >nul 2>&1

REM 开启文件共享
net share Tools=C:\Tools /grant:Everyone,full >nul 2>&1
net share Vuln=C:\VulnServices /grant:Everyone,full >nul 2>&1

REM 启用网络发现（如果需要）
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" /v AutoShareWks /t REG_DWORD /d 1 /f >nul 2>&1

REM 开启SMB服务（如果未开启）
sc config LanmanServer start= auto >nul 2>&1
sc start LanmanServer >nul 2>&1

REM 创建网络共享测试文件
echo This is a shared file for testing > "C:\Tools\test_share.txt"
echo Network configuration successful > "C:\VulnServices\network_test.txt"

echo [+] 网络配置完成
echo [NETWORK_CONFIG] 网络配置完成 - %time% >> %LOG_FILE%
exit /b 0

REM ========== 函数: 恢复安全设置 ==========
:RESTORE_SECURITY
echo [*] 恢复安全设置...
echo [RESTORE_SECURITY] 开始恢复安全设置 - %time% >> %LOG_FILE%

REM 启用Windows Defender
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /f >nul 2>&1
sc config WinDefend start= auto >nul 2>&1
sc start WinDefend >nul 2>&1

REM 启用防火墙
netsh advfirewall set allprofiles state on >nul 2>&1
sc config MpsSvc start= auto >nul 2>&1
sc start MpsSvc >nul 2>&1

REM 启用UAC
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 5 /f >nul 2>&1

REM 启用Windows Update
sc config wuauserv start= auto >nul 2>&1

REM 启用安全中心
sc config wscsvc start= auto >nul 2>&1

REM 删除弱权限设置（部分）
icacls "C:\Program Files\VulnApp" /remove:g "Everyone" /T /Q >nul 2>&1
icacls "C:\My Programs" /remove:g "Everyone" /T /Q >nul 2>&1

REM 删除自动运行项
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v VulnAutoRun /f >nul 2>&1

echo [+] 安全设置已恢复
echo [RESTORE_SECURITY] 安全设置恢复完成 - %time% >> %LOG_FILE%
exit /b 0

REM ###########################################################
REM # 脚本结束
REM ###########################################################