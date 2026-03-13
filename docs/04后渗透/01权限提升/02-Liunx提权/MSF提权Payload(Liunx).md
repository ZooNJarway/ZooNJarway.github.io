# 内核漏洞提权模块

> 利用 Linux 内核漏洞获取 root 权限。

| 模块路径                                                 | 说明                    | 影响版本            | CVE/漏洞                      |
| :------------------------------------------------------- | :---------------------- | :------------------ | :---------------------------- |
| `exploit/linux/local/cve_2017_1000112`                   | Dirty COW 漏洞          | Linux 2.6.22-4.8.3  | CVE-2016-5195                 |
| `exploit/linux/local/cve_2016_5195`                      | Dirty COW (备选)        | Linux 2.6.22-4.8.3  | CVE-2016-5195                 |
| `exploit/linux/local/suidexec`                           | SUID 二进制文件漏洞     | 多个版本            | -                             |
| `exploit/linux/local/netfilter_priv_esc`                 | Netfilter 提权          | Linux 2.6.17-2.6.24 | CVE-2009-1337                 |
| `exploit/linux/local/overlayfs_priv_esc`                 | OverlayFS 提权          | Ubuntu 12.04-14.04  | CVE-2015-1328                 |
| `exploit/linux/local/pktcdvd_ioctl`                      | pktcdvd ioctl 漏洞      | Linux 2.6.0-2.6.30  | CVE-2010-3437                 |
| `exploit/linux/local/udev_netlink`                       | udev 提权               | Linux 2.6.0-2.6.30  | CVE-2009-1185                 |
| `exploit/linux/local/vmware_guestd_rce`                  | VMware GuestDaemon 漏洞 | VMware Tools        | CVE-2017-4915                 |
| `exploit/linux/local/cve_2021_4034`                      | Polkit pkexec 漏洞      | 多版本              | CVE-2021-4034 (PwnKit)        |
| `exploit/linux/local/cve_2021_3156`                      | sudo 漏洞               | sudo 1.8.2-1.8.31p2 | CVE-2021-3156 (Baron Samedit) |
| `exploit/linux/local/cve_2022_0847`                      | Dirty Pipe 漏洞         | Linux 5.8-5.16.11   | CVE-2022-0847                 |
| `exploit/linux/local/cve_2023_0386`                      | OverlayFS 漏洞          | Linux 5.11-6.2      | CVE-2023-0386                 |
| `exploit/linux/local/cve_2023_2640`                      | Ubuntu OverlayFS        | Ubuntu 22.04+       | CVE-2023-2640                 |
| `exploit/linux/local/af_packet_packet_set_ring_priv_esc` | AF_PACKET 提权          | Linux 2.6.0-3.19    | CVE-2015-3636                 |
| `exploit/linux/local/raptor_xorgy`                       | Xorg X11 提权           | Xorg 1.19.0-1.20.3  | CVE-2018-14665                |

# SUID/SGID 二进制提权

> 利用配置错误的 SUID/SGID 程序。

| 模块路径                                             | 说明            | 目标程序 |
| :--------------------------------------------------- | :-------------- | :------- |
| `exploit/linux/local/suid_exec`                      | 通用 SUID 利用  | 多个程序 |
| `exploit/linux/local/exim4_deliver_message_priv_esc` | Exim 提权       | exim4    |
| `exploit/linux/local/mysql_udf_priv_esc`             | MySQL UDF 提权  | mysql    |
| `exploit/linux/local/postgres_priv_esc`              | PostgreSQL 提权 | postgres |
| `exploit/linux/local/ntp_priv_esc`                   | NTP 提权        | ntpd     |
| `exploit/linux/local/samba_symlink_traversal`        | Samba 符号链接  | samba    |
| `exploit/linux/local/abrt_raceabrt_priv_esc`         | ABRT 竞争条件   | abrt     |

# 服务提权模块

> 利用服务配置不当或服务漏洞。

| 模块路径                                                 | 说明                | 服务            |
| :------------------------------------------------------- | :------------------ | :-------------- |
| `exploit/linux/local/service_persistence`                | 服务持久化/提权     | systemd, init.d |
| `exploit/linux/local/docker_daemon_privilege_escalation` | Docker 守护进程提权 | docker          |
| `exploit/linux/local/ld_preload_priv_esc`                | LD_PRELOAD 劫持     | 动态链接器      |
| `exploit/linux/local/apport_abrt_chroot_priv_esc`        | Apport/ABRT 提权    | ubuntu 错误报告 |
| `exploit/linux/local/chrony_priv_esc`                    | Chrony 时间服务提权 | chronyd         |

# 容器逃逸模块

> 从容器环境逃逸到宿主机。

| 模块路径                               | 说明         | 容器类型    |
| :------------------------------------- | :----------- | :---------- |
| `exploit/linux/local/docker_escape`    | Docker 逃逸  | Docker      |
| `exploit/linux/local/lxc_escape`       | LXC 逃逸     | LXC         |
| `exploit/linux/local/container_escape` | 通用容器逃逸 | 多种容器    |
| `exploit/linux/local/cgroup_escape`    | cgroup 逃逸  | cgroup 漏洞 |

# 权限配置错误

> 利用文件/目录权限配置不当。

| 模块路径                                  | 说明             | 配置错误类型 |
| :---------------------------------------- | :--------------- | :----------- |
| `exploit/linux/local/writable_etc_passwd` | 可写 /etc/passwd | 文件权限     |
| `exploit/linux/local/cron_job_priv_esc`   | Cron 任务提权    | Cron 配置    |
| `exploit/linux/local/writable_ssh_dir`    | 可写 SSH 目录    | SSH 配置     |
| `exploit/linux/local/nfs_share_priv_esc`  | NFS 共享提权     | NFS 配置     |
| `exploit/linux/local/sudo_priv_esc`       | sudo 配置提权    | sudoers 配置 |

# Web 服务提权

> 通过 Web 服务漏洞提权。

| 模块路径                                 | 说明                | Web 服务 |
| :--------------------------------------- | :------------------ | :------- |
| `exploit/linux/local/apache_mod_cgi`     | Apache mod_cgi 提权 | Apache   |
| `exploit/linux/local/nginx_chunked_size` | Nginx 提权          | Nginx    |
| `exploit/linux/local/php_ldap_priv_esc`  | PHP LDAP 提权       | PHP      |
| `exploit/linux/local/tomcat_jsp_upload`  | Tomcat JSP 上传提权 | Tomcat   |

# 数据库提权

> 通过数据库服务提权。

| 模块路径                                  | 说明            | 数据库     |
| :---------------------------------------- | :-------------- | :--------- |
| `exploit/linux/local/mysql_udf`           | MySQL UDF 提权  | MySQL      |
| `exploit/linux/local/postgres_createlang` | PostgreSQL 提权 | PostgreSQL |
| `exploit/linux/local/redis_priv_esc`      | Redis 提权      | Redis      |
| `exploit/linux/local/mongodb_priv_esc`    | MongoDB 提权    | MongoDB    |

# 桌面环境提权

> 利用桌面环境漏洞。

| 模块路径                                  | 说明            | 桌面环境         |
| :---------------------------------------- | :-------------- | :--------------- |
| `exploit/linux/local/xorg_x11_priv_esc`   | Xorg X11 提权   | X Window System  |
| `exploit/linux/local/pulseaudio_priv_esc` | PulseAudio 提权 | 音频服务         |
| `exploit/linux/local/gdm_priv_esc`        | GDM 提权        | GNOME 显示管理器 |

# 最新的 Linux 提权漏洞

> 2020年以后的重要漏洞

| 模块路径                             | 说明                     | CVE            | 影响范围             |
| :----------------------------------- | :----------------------- | :------------- | :------------------- |
| `exploit/linux/local/cve_2021_3493`  | OverlayFS 提权           | CVE-2021-3493  | Ubuntu 20.10, 21.04  |
| `exploit/linux/local/cve_2022_25636` | Netfilter nf_tables 提权 | CVE-2022-25636 | Linux 5.12-5.16      |
| `exploit/linux/local/cve_2022_2586`  | io_uring 提权            | CVE-2022-2586  | Linux 5.10.90-5.18.1 |
| `exploit/linux/local/cve_2022_32250` | Netfilter 提权           | CVE-2022-32250 | Linux < 5.18.1       |
| `exploit/linux/local/cve_2023_0179`  | Netfilter 提权           | CVE-2023-0179  | Linux 5.5-6.2        |
| `exploit/linux/local/cve_2023_0386`  | OverlayFS 提权           | CVE-2023-0386  | Linux 5.11-6.2       |
| `exploit/linux/local/cve_2023_1118`  | TEE 子系统提权           | CVE-2023-1118  | 特定内核版本         |

# 信息收集与侦察模块

> 提权前的信息收集。

| 模块路径                               | 类型     | 说明             |
| :------------------------------------- | :------- | :--------------- |
| `post/linux/gather/enum_system`        | 信息收集 | 系统信息枚举     |
| `post/linux/gather/enum_configs`       | 配置收集 | 配置文件收集     |
| `post/linux/gather/enum_users_history` | 用户历史 | 用户操作历史     |
| `post/linux/gather/checkcontainer`     | 容器检测 | 检查是否在容器中 |
| `post/linux/gather/enum_protections`   | 防护检测 | 安全防护检测     |

# 自动化提权辅助模块

| 模块路径                                   | 说明           | 功能               |
| :----------------------------------------- | :------------- | :----------------- |
| `post/multi/recon/local_exploit_suggester` | 本地漏洞建议器 | 推荐可用提权模块   |
| `post/linux/gather/enum_suid`              | SUID 文件枚举  | 查找 SUID 程序     |
| `post/linux/gather/enum_system`            | 系统信息收集   | 内核版本、发行版等 |
| `post/linux/gather/enum_cron`              | Cron 任务枚举  | 计划任务收集       |

# 权限维持模块

> 提权后的权限维持。

| 模块路径                                  | 说明             | 方法           |
| :---------------------------------------- | :--------------- | :------------- |
| `exploit/linux/local/ssh_persistence`     | SSH 后门         | SSH 密钥/配置  |
| `exploit/linux/local/cron_persistence`    | Cron 后门        | 计划任务       |
| `exploit/linux/local/systemd_persistence` | systemd 服务后门 | systemd 服务   |
| `exploit/linux/local/ld_so_preload`       | LD_PRELOAD 后门  | 动态链接器劫持 |

# 特定发行版提权模块

> Ubuntu/Debian

| 模块路径                                   | 说明             | 影响版本         |
| :----------------------------------------- | :--------------- | :--------------- |
| `exploit/linux/local/ubuntu_ldap_priv_esc` | Ubuntu LDAP 提权 | Ubuntu 特定版本  |
| `exploit/linux/local/ubuntu_snap_priv_esc` | Snap 提权        | Ubuntu with Snap |
| `exploit/linux/local/apt_pkg_priv_esc`     | APT 包管理提权   | Debian/Ubuntu    |

> RedHat/CentOS

| 模块路径                              | 说明                 | 影响版本        |
| :------------------------------------ | :------------------- | :-------------- |
| `exploit/linux/local/rhel_ld_preload` | RHEL LD_PRELOAD 提权 | RHEL/CentOS     |
| `exploit/linux/local/yum_priv_esc`    | YUM 提权             | RHEL/CentOS 5-7 |

> Android (基于 Linux)

| 模块路径                                   | 说明               | 影响版本         |
| :----------------------------------------- | :----------------- | :--------------- |
| `exploit/android/local/futex_priv_esc`     | Android futex 提权 | Android 4.4-7.0  |
| `exploit/android/local/input_ext_priv_esc` | Android 输入扩展   | Android 特定版本 |

