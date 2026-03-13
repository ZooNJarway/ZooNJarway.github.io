# **· 从基础到隧道的高级用法**

> SSH（Secure Shell）是网络安全中最常用的协议之一，它不仅提供安全的远程登录，还支持文件传输、端口转发、X11转发等多种功能。本文将从基础命令开始，详细讲解各种参数及其用途，并结合实际环境演示高级隧道技术。

------

## 一、SSH基础

### 1.1 基本连接

```bash
ssh user@hostname
# 示例
ssh jarway@10.0.0.222
```

- `user`：远程主机上的用户名
- `hostname`：远程主机的IP或域名
- 默认端口22，可通过`-p`指定

### 1.2 认证方式

- **密码认证**：交互式输入密码

- **密钥认证**（更安全）：

  ```bash
  ssh-keygen -t rsa -b 4096   # 生成密钥对
  ssh-copy-id user@hostname   # 将公钥复制到远程主机
  ssh user@hostname           # 自动使用私钥登录
  ```

### 1.3 退出连接

- `exit` 或 `Ctrl+D`

------

## 二、SSH端口转发详解

> 端口转发是SSH最强大的功能之一，允许将网络流量通过安全的SSH隧道进行转发，绕过防火墙、访问内网资源。

### 2.1 本地端口转发（`-L`）

> **概念**：将本地（客户端）的某个端口通过SSH隧道转发到远程主机可以访问的目标主机和端口。

**命令格式**：

```bash
ssh -L [本地地址:]本地端口:目标主机:目标端口 用户@跳板机
```

- `本地地址`：默认为`127.0.0.1`，可指定`0.0.0.0`允许其他机器连接
- `本地端口`：本地监听的端口
- `目标主机:目标端口`：最终要访问的服务地址（从跳板机的视角可达）

**示例**

```bash
# 将本地的2222端口转发到内网Debian的22端口（SSH）
ssh -L 2222:192.168.100.11:22 jarway@10.0.0.222

# 然后新开终端连接
ssh -p 2222 jarway@127.0.0.1
```

> 此时访问本地2222端口相当于访问Debian的SSH服务。

**应用场景**：

- 访问内网数据库（如MySQL 3306）
- 连接内网Web服务（如80端口）
- 绕过防火墙对外部IP的访问限制

**多个转发**：

```bash
# 同时转发多个端口
ssh -L 8080:192.168.100.11:80 -L 2222:192.168.100.11:22 jarway@10.0.0.222
```

### 2.2 远程端口转发（`-R`）

> **概念**：将远程主机（跳板机）的某个端口转发到本地（客户端）可以访问的目标主机和端口。常用于将内网服务暴露到公网。

**命令格式**：

```bash
ssh -R [远程地址:]远程端口:目标主机:目标端口 用户@公网主机
```

- `远程地址`：默认为`127.0.0.1`，可指定`0.0.0.0`允许他人访问（需远程主机配置`GatewayPorts yes`）
- `远程端口`：远程主机上监听的端口
- `目标主机:目标端口`：本地可以访问的服务地址

**示例**（假设有一台公网服务器`10.0.0.119`）：

```bash
# 在Ubuntu上执行，将Ubuntu的3333端口映射到公网服务器的80端口（实际是公网服务器上的80端口转发到Debian的80）
ssh -R 3333:192.168.100.11:80 root@10.0.0.119
```

> 之后访问`10.0.0.119:3333`即可访问Debian的Web服务。

**应用场景**：

- 将内网服务临时暴露给外网
- 穿透NAT（如果公网主机有公网IP）

> **注意**：需要公网主机开启SSH服务，并且本地能连上公网主机。

### 2.3 动态端口转发（`-D`）

> **概念**：在本地启动一个SOCKS代理服务器，所有发往该代理的流量都通过SSH隧道转发，由跳板机代为访问任意目标。

**命令格式**：

```bash
ssh -D [本地地址:]本地SOCKS端口 用户@跳板机
```

- `本地SOCKS端口`：本地SOCKS代理监听的端口

**示例**：

```bash
ssh -D 1080 jarway@10.0.0.222
```

> 然后配置浏览器或工具（如`proxychains`）使用SOCKS5代理`127.0.0.1:1080`，即可访问内网任意IP和端口。

**验证**：

```bash
curl --socks5 127.0.0.1:1080 http://192.168.100.11
```

**优势**：

- 一次设置，即可访问内网所有服务
- 无需为每个端口单独配置

### 2.4 转发参数详解

- **-f**：请求SSH在认证成功后进入后台运行。通常与`-N`合用，用于只进行转发的会话。

  ```bash
  ssh -f -N -L 2222:192.168.100.11:22 jarway@10.0.0.222
  ```

- **-N**：不执行远程命令，仅用于端口转发。与`-f`配合后台运行。

  ```bash
  ssh -fN -D 1080 jarway@10.0.0.222
  ```

- **-C**：启用压缩，提高慢速网络下的传输效率。

  ```bash
  ssh -C -D 1080 jarway@10.0.0.222
  ```

- **-g**：允许远程主机连接本地转发的端口（即监听`0.0.0.0`）。通常与`-L`合用。

  ```bash
  ssh -g -L 8080:192.168.100.11:80 jarway@10.0.0.222
  ```

- **-o**：指定配置选项，如`ServerAliveInterval=60`防止超时断开。

  ```bash
  ssh -o ServerAliveInterval=60 -D 1080 jarway@10.0.0.222
  ```

- **-p**：指定远程SSH端口（非默认22）。

  ```bash
  ssh -p 2222 user@host
  ```

- **-i**：指定私钥文件。

  ```bash
  ssh -i ~/.ssh/id_rsa user@host
  ```

------

## 三、SSH高级用法

### 3.1 通过跳板机连接目标（ProxyJump / ProxyCommand）

> 当需要经过一个跳板机才能访问目标时，可以使用`-J`参数（OpenSSH 7.3+）。

```bash
ssh -J user1@跳板机 user2@目标主机
```

示例（从Kali经过Ubuntu访问Debian）：

```bash
ssh -J jarway@10.0.0.222 jarway@192.168.100.11
```

旧版本可使用`ProxyCommand`：

```bash
ssh -o ProxyCommand="ssh -W %h:%p jarway@10.0.0.222" jarway@192.168.100.11
```

### 3.2 X11转发（`-X` / `-Y`）

> 在远程执行图形界面程序，并在本地显示。

```bash
ssh -X user@host
# 然后运行图形程序，如 xclock
```

`-Y`（信任转发）比`-X`安全性稍低，但兼容性更好。

### 3.3 文件传输

- **SCP**：

  ```bash
  scp local_file user@host:/remote/path
  scp user@host:/remote/file local_path
  ```

- **SFTP**：交互式文件传输

  ```bash
  sftp user@host
  ```

### 3.4 SSH配置文件（~/.ssh/config）

> 为常用主机配置别名、密钥、端口等，简化命令。

```bash
Host ubuntu-jump
    HostName 10.0.0.222
    User jarway
    Port 22
    IdentityFile ~/.ssh/id_rsa

Host debian-target
    HostName 192.168.100.11
    User jarway
    ProxyJump ubuntu-jump
```

之后直接：

```bash
ssh debian-target
```

### 3.5 保持连接（多路复用）

> 通过控制主连接，避免重复认证。

```bash
# 在配置文件中添加
ControlMaster auto
ControlPath ~/.ssh/controlmasters/%r@%h:%p
ControlPersist 10m
```

------

## 四、SSH隧道应用场景实战（基于环境）

### 场景1：访问Debian的SSH服务

```bash
# Kali执行
ssh -L 2222:192.168.100.11:22 jarway@10.0.0.222
# 新终端
ssh -p 2222 jarway@127.0.0.1
```

### 场景2：访问Debian的Web服务

```bash
# 方法一：本地转发
ssh -L 8080:192.168.100.11:80 jarway@10.0.0.222
# 浏览器访问 http://localhost:8080

# 方法二：动态转发
ssh -D 1080 jarway@10.0.0.222
# 配置SOCKS代理后访问 http://192.168.100.11
```

### 场景3：从Ubuntu将内网Web暴露到Kali

```bash
# 在Kali上先开启SSH服务（确保22端口监听）
sudo systemctl start ssh

# 在Ubuntu上执行远程转发
ssh -R 8888:192.168.100.11:80 kali@10.0.0.104
# Kali访问 http://localhost:8888 即可看到Debian的Web
```

### 场景4：通过跳板机直接登录Debian

```bash
# 使用ProxyJump
ssh -J jarway@10.0.0.222 jarway@192.168.100.11
```