# 内核漏洞提权模块

> 利用 Windows 内核或驱动漏洞获取 SYSTEM 权限。

| 模块路径                                                     | 说明                               | 对应漏洞      |
| :----------------------------------------------------------- | :--------------------------------- | :------------ |
| `exploit/windows/local/ms16_032_secondary_logon_handle_privesc` | MS16-032（Secondary Logon Handle） | CVE-2016-0099 |
| `exploit/windows/local/ms16_075_reflection`                  | MS16-075（Hot Potato）             | CVE-2016-3225 |
| `exploit/windows/local/ms17_010_eternalblue`                 | MS17-010（EternalBlue）            | CVE-2017-0144 |
| `exploit/windows/local/cve_2020_0787_bits_arbitrary_file_move` | CVE-2020-0787（BITS服务）          | 任意文件移动  |
| `exploit/windows/local/cve_2021_36934_hive_nightmare`        | CVE-2021-36934（HiveNightmare）    | SAM文件读取   |
| `exploit/windows/local/cve_2022_21882_win32k`                | CVE-2022-21882（win32k特权提升）   | Win32k漏洞    |

------

# 服务提权模块

> 滥用 Windows 服务配置不当（如可执行文件替换、DLL劫持、服务权限过高等）。

| 模块路径                                                | 说明                                           |
| :------------------------------------------------------ | :--------------------------------------------- |
| `exploit/windows/local/service_permissions`             | 利用服务权限弱配置（如 SERVICE_CHANGE_CONFIG） |
| `exploit/windows/local/trusted_service_path`            | 利用可信任服务路径漏洞（未引用的服务路径）     |
| `exploit/windows/local/unquoted_service_path`           | 利用未加引号的服务路径                         |
| `exploit/windows/local/service_dll_search_order_hijack` | 服务DLL搜索顺序劫持                            |
| `exploit/windows/local/persistence/service`             | 通过服务创建持久化（也可用于提权）             |

------

# Token窃取与模拟模块

> 利用Token模拟/复制提权（需已有一定权限）。

| 模块路径                                    | 说明                                   |
| :------------------------------------------ | :------------------------------------- |
| `exploit/windows/local/current_user_psexec` | 模拟当前用户Token启动SYSTEM进程        |
| `incognito`（MSF扩展）                      | 列出/窃取Token（需先加载 `incognito`） |
| `post/windows/manage/sticky_keys`           | 粘滞键后门（替换sethc.exe）            |

------

# 计划任务提权

> 滥用计划任务配置不当或创建高权限任务。

| 模块路径                                | 说明                          |
| :-------------------------------------- | :---------------------------- |
| `exploit/windows/local/s4u_persistence` | 使用S4U创建计划任务提权       |
| `post/windows/manage/scheduled_task`    | 创建计划任务（可结合payload） |

------

# 注册表提权模块

> 利用注册表键值权限不当或注册表相关漏洞。

| 模块路径                                        | 说明                                         |
| :---------------------------------------------- | :------------------------------------------- |
| `exploit/windows/local/registry_persistence`    | 通过注册表实现持久化（可提权）               |
| `post/windows/manage/registry`                  | 注册表操作（可修改相关键值提权）             |
| `exploit/windows/local/always_install_elevated` | 利用AlwaysInstallElevated策略（MSI安装提权） |

------

# COM/DCOM组件提权

> 滥用COM对象权限或DCOM漏洞。

| 模块路径                                       | 说明                                     |
| :--------------------------------------------- | :--------------------------------------- |
| `exploit/windows/local/com_dcom_adminsdholder` | 通过COM对象提权（需已有admin权限）       |
| `exploit/windows/local/dcom_cobalt_strike`     | DCOM横向移动/提权（如MMC20.Application） |

------

# UAC绕过模块

> 在已管理员权限但受UAC限制时绕过UAC。

| 模块路径                                    | 说明                              |
| :------------------------------------------ | :-------------------------------- |
| `exploit/windows/local/bypassuac`           | 通用UAC绕过（方法较老）           |
| `exploit/windows/local/bypassuac_injection` | 通过DLL注入绕过UAC                |
| `exploit/windows/local/bypassuac_fodhelper` | 利用FodHelper注册表键绕过UAC      |
| `exploit/windows/local/bypassuac_eventvwr`  | 利用EventVwr（事件查看器）绕过UAC |
| `exploit/windows/local/bypassuac_comhijack` | 通过COM组件劫持绕过UAC            |

------

# 组策略首选项（GPP）提权

> 利用域组策略中存储的凭据。

| 模块路径                              | 说明                            |
| :------------------------------------ | :------------------------------ |
| `post/windows/gather/credentials/gpp` | 提取GPP中保存的密码（需在域内） |

------

# 其他提权与辅助模块

| 模块路径                                 | 类型 | 说明                         |
| :--------------------------------------- | :--- | :--------------------------- |
| `post/windows/gather/enum_shares`        | 辅助 | 枚举共享（寻找可写目录）     |
| `post/windows/gather/enum_patches`       | 辅助 | 枚举已安装补丁（找缺失漏洞） |
| `post/windows/gather/enum_services`      | 辅助 | 枚举服务（找弱配置）         |
| `post/windows/gather/enum_tokens`        | 辅助 | 枚举可用Token                |
| `post/windows/gather/credentials/memory` | 辅助 | 从内存提取凭据（如Mimikatz） |

# PowerShell 提权模块

> 利用 PowerShell 相关漏洞和功能进行提权。

| 模块路径                                         | 说明                           | 适用条件        |
| :----------------------------------------------- | :----------------------------- | :-------------- |
| `exploit/windows/local/powershell_reverse_tcp`   | PowerShell 反弹提权            | PowerShell 可用 |
| `post/windows/manage/powershell/exec_powershell` | 执行 PowerShell 脚本提权       | PowerShell 启用 |
| `exploit/windows/local/ps_wmi_exec`              | 通过 PowerShell + WMI 执行命令 | 管理员权限      |

# WMI 提权模块

> 滥用 Windows Management Instrumentation 进行提权。

| 模块路径                                | 说明                    | 技术类型      |
| :-------------------------------------- | :---------------------- | :------------ |
| `exploit/windows/local/wmi`             | 通用 WMI 提权           | WMI 服务滥用  |
| `exploit/windows/local/wmi_persistence` | WMI 事件订阅持久化/提权 | WMI 事件订阅  |
| `post/windows/manage/wmi`               | WMI 命令执行            | 远程 WMI 执行 |

# 命名管道提权

> 利用命名管道进行权限提升。

| 模块路径                                   | 说明             | 相关漏洞      |
| :----------------------------------------- | :--------------- | :------------ |
| `exploit/windows/local/pipe_auditor`       | 命名管道权限审计 | 管道权限不当  |
| `exploit/windows/local/alpc`               | ALPC 漏洞提权    | CVE-2018-8440 |
| `exploit/windows/local/ms15_078_atmfd_bof` | ATM 字体驱动漏洞 | CVE-2015-2426 |

# 驱动程序提权

> 利用驱动程序漏洞或安装恶意驱动。

| 模块路径                                | 说明             | 对应漏洞                   |
| :-------------------------------------- | :--------------- | :------------------------- |
| `exploit/windows/local/capcom_sys_exec` | Capcom.sys 漏洞  | CVE-2018-8120              |
| `exploit/windows/local/driver_loader`   | 驱动加载提权     | 需要 SeLoadDriverPrivilege |
| `exploit/windows/local/intel_driver`    | 英特尔驱动漏洞   | 多个 CVE                   |
| `post/windows/gather/enum_drivers`      | 枚举驱动程序信息 | 信息收集                   |

# 进程注入与迁移

> 通过进程注入获取更高权限。

| 模块路径                                    | 说明              | 目标进程               |
| :------------------------------------------ | :---------------- | :--------------------- |
| `exploit/windows/local/current_user_psexec` | 注入到系统进程    | lsass.exe, svchost.exe |
| `post/windows/manage/migrate`               | 进程迁移          | 自动选择高权限进程     |
| `exploit/windows/local/psh_inject`          | PowerShell 注入   | PowerShell 进程        |
| `exploit/windows/local/payload_inject`      | 通用 payload 注入 | 指定 PID               |

# DLL 劫持与侧加载

> 利用应用程序加载机制缺陷。

| 模块路径                                                | 说明              | 劫持类型     |
| :------------------------------------------------------ | :---------------- | :----------- |
| `exploit/windows/local/dll_hijack`                      | 通用 DLL 劫持     | 搜索顺序劫持 |
| `exploit/windows/local/trusted_service_path_dll_hijack` | 服务路径 DLL 劫持 | 服务相关     |
| `post/windows/gather/enum_dll_hijacking`                | 枚举 DLL 劫持机会 | 信息收集     |
| `exploit/windows/local/sideload`                        | 应用程序侧加载    | 白名单绕过   |

# 容器与虚拟化逃逸

> (较新模块，针对虚拟化环境)

| 模块路径                                  | 说明            | 环境         |
| :---------------------------------------- | :-------------- | :----------- |
| `exploit/windows/local/hyperv_escape`     | Hyper-V 逃逸    | Hyper-V 环境 |
| `exploit/windows/local/docker_escape`     | Docker 容器逃逸 | Windows 容器 |
| `post/windows/gather/enum_virtualization` | 虚拟化环境检测  | 信息收集     |

# Active Directory 提权

> 域环境下的提权

| 模块路径                                 | 说明            | 域权限要求 |
| :--------------------------------------- | :-------------- | :--------- |
| `post/windows/gather/credentials/domain` | 提取域凭据      | 域成员     |
| `exploit/windows/local/ad_silo_escape`   | AD 安全容器逃逸 | 受限制环境 |
| `post/windows/manage/domain_persistence` | 域持久化提权    | 域管理员   |

# Windows Defender 与安全软件绕过

> 绕过安全软件的提权技术。

| 模块路径                                 | 说明                  | 目标软件         |
| :--------------------------------------- | :-------------------- | :--------------- |
| `exploit/windows/local/defender_bypass`  | Windows Defender 绕过 | Windows Defender |
| `post/windows/manage/av_bypass`          | 通用杀软绕过          | 多种 AV          |
| `exploit/windows/local/applocker_bypass` | AppLocker 绕过        | AppLocker 策略   |

# 存储凭据与密码提取

> 从系统各处提取凭据。

| 模块路径                                 | 说明                | 提取位置           |
| :--------------------------------------- | :------------------ | :----------------- |
| `post/windows/gather/credentials/memory` | 内存提取 (Mimikatz) | LSASS 进程         |
| `post/windows/gather/credentials/sso`    | 单点登录凭据提取    | Windows 凭据管理器 |
| `post/windows/gather/credentials/vnc`    | VNC 密码提取        | 注册表、文件       |
| `post/windows/gather/credentials/putty`  | PuTTY 会话提取      | 注册表             |
| `post/windows/gather/credentials/winscp` | WinSCP 密码提取     | 配置文件           |

# NTLM 与哈希相关提权

> 利用 NTLM 协议和哈希进行提权。

| 模块路径                              | 说明          | 技术       |
| :------------------------------------ | :------------ | :--------- |
| `exploit/windows/local/ntlm_theft`    | NTLM 哈希窃取 | 多种方法   |
| `post/windows/gather/hashdump`        | 哈希提取      | SAM/SYSTEM |
| `exploit/windows/local/pass_the_hash` | 哈希传递攻击  | PtH 技术   |

# 最新的 Windows 提权漏洞

> 2020年以后的重大提权漏洞

| 模块路径                               | 说明                     | CVE编号        |
| :------------------------------------- | :----------------------- | :------------- |
| `exploit/windows/local/cve_2023_36802` | Windows 错误报告服务提权 | CVE-2023-36802 |
| `exploit/windows/local/cve_2022_37985` | Windows Kerberos 提权    | CVE-2022-37985 |
| `exploit/windows/local/cve_2021_40449` | Win32k 提权漏洞          | CVE-2021-40449 |
| `exploit/windows/local/cve_2020_17136` | Exchange 提权漏洞        | CVE-2020-17136 |
| `exploit/windows/local/printnightmare` | Print Spooler 漏洞       | CVE-2021-34527 |

# Meterpreter 内置提权命令

> Meterpreter 会话中直接可用的提权命令。

| 命令                                           | 说明                 | 权限要求         |
| :--------------------------------------------- | :------------------- | :--------------- |
| `getsystem`                                    | 自动尝试多种提权技术 | 管理员权限       |
| `getprivs`                                     | 获取当前权限列表     | 任意权限         |
| `getuid`                                       | 查看当前用户身份     | 任意权限         |
| `steal_token`                                  | 窃取其他进程的 Token | 需有目标进程句柄 |
| `incognito`                                    | Token 操作扩展       | 需加载 incognito |
| `run post/multi/recon/local_exploit_suggester` | 本地漏洞建议器       | 任意权限         |

# 提权准备工作模块

> 在尝试提权前进行环境侦察。

| 模块路径                                   | 说明               | 输出信息      |
| :----------------------------------------- | :----------------- | :------------ |
| `post/windows/gather/enum_logged_on_users` | 枚举登录用户       | 当前/最近用户 |
| `post/windows/gather/enum_applications`    | 枚举安装的应用程序 | 软件列表      |
| `post/windows/gather/enum_patches`         | 枚举已安装补丁     | KB 列表       |
| `post/windows/gather/enum_domain`          | 枚举域信息         | 域环境信息    |
| `post/windows/gather/checkvm`              | 检测虚拟化环境     | 虚拟机检测    |

# 组合提权技术

> 模块之间的组合使用策略。

| 场景                | 推荐模块组合                                              | 说明       |
| :------------------ | :-------------------------------------------------------- | :--------- |
| 普通用户 → SYSTEM   | `bypassuac` → `getsystem` 或内核漏洞                      | 两步提权   |
| 域用户 → 域管理员   | `gpp` → `pass_the_hash` → `psexec`                        | 域内提权链 |
| 受限环境 → 完全控制 | `applocker_bypass` → `dll_hijack` → `service_permissions` | 多重绕过   |

# 自动化提权脚本

> Metasploit 中的自动化提权资源脚本。

| 脚本路径                                       | 说明           | 功能                 |
| :--------------------------------------------- | :------------- | :------------------- |
| `scripts/meterpreter/multi_console_command.rb` | 多命令执行     | 批量执行提权命令     |
| `scripts/meterpreter/getcountermeasure.rb`     | 安全措施检测   | 检测防病毒、防火墙等 |
| `scripts/meterpreter/checkvm.rb`               | 虚拟机检测脚本 | 优化提权策略         |

# 免杀与隐蔽提权

> 隐蔽的提权技术，避免触发安全警报。

| 模块路径                                         | 说明             | 隐蔽技术        |
| :----------------------------------------------- | :--------------- | :-------------- |
| `exploit/windows/local/process_hollowing`        | 进程空心化       | 内存注入        |
| `exploit/windows/local/reflective_dll_injection` | 反射式 DLL 注入  | 无文件落地      |
| `post/windows/manage/priv_migration`             | 权限迁移（隐蔽） | 低权限进程注入  |
| `exploit/windows/local/amsi_bypass`              | AMSI 绕过        | PowerShell 免杀 |

# Windows 特定版本提权

> 针对特定 Windows 版本的提权模块。

| Windows 版本          | 推荐模块            | 备注             |
| :-------------------- | :------------------ | :--------------- |
| Windows 7/2008        | `ms10_015_kitrap0d` | 经典漏洞         |
| Windows 8.1/2012 R2   | `ms16_032`          | 需要特定补丁状态 |
| Windows 10 (早期版本) | `ms17_010`          | EternalBlue      |
| Windows 10 21H2+      | 最新 CVE 模块       | 需要最新漏洞     |

