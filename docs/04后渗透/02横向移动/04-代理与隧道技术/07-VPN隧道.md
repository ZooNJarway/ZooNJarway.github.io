# **· VPN隧道概述**

> 在后渗透阶段，当攻击者获得了一台双网卡跳板机的控制权后，可以利用该机器建立VPN隧道，将攻击机“接入”目标内网，从而绕过网络隔离，直接访问原本不可达的内网资源。VPN隧道具有以下优势：

- **透明访问**：攻击机获得内网IP，所有流量均可通过隧道路由，无需逐个端口转发。
- **加密通信**：防止流量被内网监控设备分析。
- **稳定性**：适合长时间控制及后续渗透工具（如Metasploit、Cobalt Strike）的使用。

---

# **· 环境**

`Windows`

| 设备            | 网卡  | IP地址             | 网络类型 | 作用                 |
| :-------------- | :---- | :----------------- | :------- | :------------------- |
| **Win11物理机** | eth0  | 10.0.0.1/24        | NAT      | 攻击机/管理机        |
| **Kali Linux**  | eth0  | 10.0.0.104/24      | NAT      | 攻击机               |
| **Win2003**     | ens33 | 10.0.0.101/24      | NAT      | 出网/Web站点（跳板） |
|                 | ens37 | 192.168.100.100/24 | LAN1     | 连接内网             |
| **WinXP**       | ens33 | 192.168.100.101/24 | LAN1     | 内网服务器           |

`Linux`

| 设备             | 网卡  | IP地址            | 网络类型 | 作用                 |
| :--------------- | :---- | :---------------- | :------- | :------------------- |
| **Win11物理机**  | eth0  | 10.0.0.1/24       | NAT      | 攻击机/管理机        |
| **Kali Linux**   | eth0  | 10.0.0.104/24     | NAT      | 攻击机               |
| **Ubuntu 20.04** | ens33 | 10.0.0.222/24     | NAT      | 出网/Web站点（跳板） |
|                  | ens37 | 192.168.100.10/24 | LAN2     | 连接内网             |
| **Debian 13**    | ens33 | 192.168.100.11/24 | LAN2     | 内网服务器           |

---

# **· VPN隧道搭建**

## ( 一 ) Ubuntu配置服务端

### 安装WireGuard

```bash
sudo apt install wireguard resolvconf -y
```

![1773133265954](images\1773133265954.png)

### 生成服务器端密钥对

```bash
cd /etc/wireguard/
umask 077
wg genkey | tee server_private.key | wg pubkey > server_public.key
```

**umask 077**

**作用**：设置当前 shell 会话的文件创建掩码（umask）为 `077`。

`umask` 决定了新创建文件的默认权限。

`077` 意味着：**移除** 组用户（group）和其他用户（others）的 **所有** 权限（读、写、执行）。

结果：随后在此 shell 中创建的任何文件，其权限将自动变为 **仅所有者可读写（600）**，其他用户无法访问。

私钥`server_private.key`必须严格保密，只能由root或特定服务用户读取

![1773133529416](images\1773133529416.png)

```bash
# server_private.key 私钥
UF33SjYGrFsAnRa+JRNdtgBrDQNCNaNqxAmPMvbNR0I=

# server_public.key 公钥
rjB0QosfZkkL8btwY7FQf6md4HhL3lvh0YHKev6e6Ds=
```

### 创建服务器配置文件

`/etc/wireguard/wg0.conf`

```ini
[Interface]
Address = 10.0.2.1/24          # VPN隧道内网IP（可自定义）
ListenPort = 51820             # WireGuard监听端口
PrivateKey = UF33SjYGrFsAnRa+JRNdtgBrDQNCNaNqxAmPMvbNR0I=   # 粘贴 server_private.key 的内容

# 开启IP转发并添加iptables规则，允许VPN客户端访问内网192.168.100.0/24
PostUp = sysctl -w net.ipv4.ip_forward=1
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT
PostUp = iptables -t nat -A POSTROUTING -s 10.0.2.0/24 -o ens37 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s 10.0.2.0/24 -o ens37 -j MASQUERADE

[Peer]
# 第一个客户端（Kali）
PublicKey = cCPXvmzzeQJCUZCafGMTiexFW+pfDPb4B1dlnXSmjDE=   # 稍后生成客户端密钥后填写
AllowedIPs = 10.0.2.2/32   # 分配给该客户端的IP
```

> `PostUp` 中的MASQUERADE规则指定了出接口为`ens37`（内网网卡），确保VPN客户端访问内网时，源IP被转换为Ubuntu的内网IP，使Debian能够正确回包。

## ( 二 ) Kali配置客户端

### 安装WireGuard

```bash
apt install wireguard resolvconf -y
```

![1773134153619](images\1773134153619.png)

### 生成客户端密钥对

```bash
cd /etc/wireguard/
umask 077
wg genkey | tee client_private.key | wg pubkey > client_public.key
```

![1773134229811](images\1773134229811.png)

```bash
# client_private.key 
uP6cdBFg46bbRyeL4Mv3mPdAzs2AUbrRDZeeGtq7YXE=

# client_public.key 
cCPXvmzzeQJCUZCafGMTiexFW+pfDPb4B1dlnXSmjDE=
```

### 创建客户端配置文件

 `/etc/wireguard/wg0.conf`

```ini
[Interface]
Address = 10.0.2.2/24          # 与服务器分配的IP一致
PrivateKey = uP6cdBFg46bbRyeL4Mv3mPdAzs2AUbrRDZeeGtq7YXE=  # 粘贴 client_private.key 的内容
DNS = 114.114.114.114         # 可选，指定DNS

[Peer]
PublicKey = rjB0QosfZkkL8btwY7FQf6md4HhL3lvh0YHKev6e6Ds=    # 粘贴服务器端 server_public.key 的内容
Endpoint = 10.0.0.222:51820    # Ubuntu的NAT网卡IP及WireGuard端口
AllowedIPs = 192.168.100.0/24, 10.0.2.0/24   # 允许通过隧道访问的内网网段
PersistentKeepalive = 25       # 保持连接
```

> `AllowedIPs` 告诉操作系统哪些目的IP应该通过VPN路由。此处我们将内网段`192.168.100.0/24`加入，这样访问Debian时流量会自动走VPN隧道。

## ( 三 ) 完善配置文件

### Ubuntu(Server)

```ini
[Interface]
Address = 10.0.2.1/24
ListenPort = 51820
PrivateKey = UF33SjYGrFsAnRa+JRNdtgBrDQNCNaNqxAmPMvbNR0I=

PostUp = sysctl -w net.ipv4.ip_forward=1
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT
PostUp = iptables -t nat -A POSTROUTING -s 10.0.2.0/24 -o ens37 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s 10.0.2.0/24 -o ens37 -j MASQUERADE

[Peer]
PublicKey = cCPXvmzzeQJCUZCafGMTiexFW+pfDPb4B1dlnXSmjDE=
AllowedIPs = 10.0.2.2/32
```

![1773134773232](images\1773134773232.png)

### Kali(Client)

```ini
[Interface]
Address = 10.0.2.2/24
PrivateKey = uP6cdBFg46bbRyeL4Mv3mPdAzs2AUbrRDZeeGtq7YXE=
DNS = 114.114.114.114

[Peer]
PublicKey = rjB0QosfZkkL8btwY7FQf6md4HhL3lvh0YHKev6e6Ds=
Endpoint = 10.0.0.222:51820
AllowedIPs = 192.168.100.0/24, 10.0.2.0/24
PersistentKeepalive = 25
```

![1773134741153](images\1773134741153.png)

## ( 四 ) 启动连接

### 启动WireGuard服务

```bash
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0
```

![1773134889571](images\1773134889571.png)

```bash
# 检查状态
sudo wg show
```

![1773134909180](images\1773134909180.png)

### 启动客户端连接

```bash
sudo wg-quick up wg0
```

![1773135018832](images\1773135018832.png)

```bash
# 检查连接状态
sudo wg show
```

![1773135041542](images\1773135041542.png)

## ( 五 ) 连通性测试

### 验证VPN隧道

> 在Kali执行

```bash
# 测试与VPN服务器虚拟IP的连通性
ping 10.0.2.1

# 测试与内网Debian的连通性
ping 192.168.100.11
```

![1773135250766](images\1773135250766.png)

### 进一步扫描

> 获得内网访问权限后，攻击机可直接对Debian进行渗透：

**端口扫描**：`nmap -sS 192.168.100.11`

**服务探测**：`nmap -sV 192.168.100.11`

![1773135311007](images\1773135311007.png)

`web`

![1773135354744](images\1773135354744.png)

