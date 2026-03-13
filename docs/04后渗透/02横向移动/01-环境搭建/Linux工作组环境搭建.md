# **· 环境配置**

## ( 一 ) 操作系统

`Debain13 -> 内网某服务器`

`Ubuntu20.04 -> Web站点/跳板`

`Win11 -> 物理机/攻击机`

`Kali_Liunx -> 攻击机`

## ( 二 ) 网络配置

> NAT网络地址转换：

- 子网地址：`10.0.0.0`
- 子网掩码：`255.255.255.0`
- 综上，无分类编址：`10.0.0.0/24`
- 网关：`10.0.0.2`

![1770808897963](images/1770808897963.png)

## ( 三 ) 内网隔离策略

> LAN区段隔离：

`Ubuntu20.04` 

- NAT网络：用于共享物理机IP地址，作为出网网卡
- LAN1区段：内网隔离网卡，用于连接内网服务器

`Debain13`

- LAN1区段：内网服务器，必须通过Ubuntu的LAN1网卡访问，外网无法访问

`Kali_Liunx`

- NAT网络：与物理机共同作为攻击机

---

# **· 网络拓扑**

> 网络拓扑如图所示

![1770809579992](images/1770809579992.png)

## ( 一 ) IP地址分配表

| 设备             | 网卡  | 网络类型 | IP地址            | 作用              |
| :--------------- | :---- | :------- | :---------------- | :---------------- |
| **Win11物理机**  | eth0  | NAT      | 10.0.0.1/24       | 物理攻击机/管理机 |
| **Kali Linux**   | eth0  | NAT      | 10.0.0.104/24     | 攻击机            |
| **Ubuntu 20.04** | ens33 | NAT      | 10.0.0.222/24     | 出网/Web站点      |
|                  | ens37 | LAN1     | 192.168.100.10/24 | 连接内网          |
| **Debian 13**    | ens33 | LAN1     | 192.168.100.11/24 | 内网服务器        |

## ( 二 ) 访问关系说明

`▶ 外网 → 内网（正常访问路径）`
互联网 → Win11/Kali → Ubuntu(10.0.0.10) → Debian(192.168.100.100)

`▶ 横向移动路径`

1. Win11/Kali → Ubuntu（Web漏洞利用/SSH爆破）
2. Ubuntu → Debian（内网横向/端口转发）
3. Win11直连Debian （无法访问，LAN隔离）

`▶ Ubuntu关键配置（跳板机角色）`

开启IP转发（使Ubuntu成为路由器）

```bash
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -p
```

---

# **· 环境搭建**

## ( 一 ) Ubuntu

### 1. 添加一张网卡

![1770810246456](images/1770810246456.png)

![1770810294940](images/1770810294940.png)

### 2. 配置Ubuntu网络

> `ens37 -> ip:192.168.100.10                     子网掩码: 24                                   无网关`

![1770815308166](images/1770815308166.png)

![1770815347728](images/1770815347728.png)

### 3. 使Ubuntu成为路由器

```bash
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sudo iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o ens33 -j MASQUERADE
sudo iptables -A FORWARD -i ens33 -o ens37 -m state --state RELATED,ESTABLISHED -j ACCEPT
sudo iptables -A FORWARD -i ens37 -o ens33 -j ACCEPT
sysctl -p
```

![1770810874286](images/1770810874286.png)

## ( 二 ) Debain

### 1. 修改网卡

![1770811083132](images/1770811083132.png)

### 2. 配置Debain网络

> `ens33 -> ip:192.168.100.11                     子网掩码: 24                         网关:192.168.100.10`

![1770815458500](images/1770815458500.png)

![1770815497853](images/1770815497853.png)

## ( 三 ) 连通性测试

### 1. Ubuntu → Debain

`Ubuntu_ens37 Ping Debain_ens33`

![1770815854704](images/1770815854704.png)

```bash
jarway@jarway-virtual-machine:~$ ping 192.168.100.11
PING 192.168.100.11 (192.168.100.11) 56(84) bytes of data.
64 字节，来自 192.168.100.11: icmp_seq=1 ttl=64 时间=0.767 毫秒
64 字节，来自 192.168.100.11: icmp_seq=2 ttl=64 时间=1.26 毫秒
64 字节，来自 192.168.100.11: icmp_seq=3 ttl=64 时间=1.43 毫秒
64 字节，来自 192.168.100.11: icmp_seq=4 ttl=64 时间=1.18 毫秒
^C
--- 192.168.100.11 ping 统计 ---
已发送 4 个包， 已接收 4 个包, 0% 包丢失, 耗时 3037 毫秒
```

> 网络正常

### 2. Debain → Ubuntu

`Debain_ens33 Ping Ubuntu_ens37`

![1770815953049](images/1770815953049.png)

```bash
jarway@debian:~$ ping 192.168.100.10
PING 192.168.100.10 (192.168.100.10) 56(84) bytes of data.
64 bytes from 192.168.100.10: icmp_seq=1 ttl=64 time=0.621 ms
64 bytes from 192.168.100.10: icmp_seq=2 ttl=64 time=1.29 ms

--- 192.168.100.10 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1006ms
```

### 3. 外网 → Ubuntu

`Kali/Win11 Ping Ubuntu_ens33`

> `win11 → Ubuntu_ens33`
>
> Ping出网网卡，可以ping通

![1770816108450](images/1770816108450.png)

```bash
正在 Ping 10.0.0.222 具有 32 字节的数据:
来自 10.0.0.222 的回复: 字节=32 时间=1ms TTL=64
来自 10.0.0.222 的回复: 字节=32 时间=1ms TTL=64
来自 10.0.0.222 的回复: 字节=32 时间<1ms TTL=64
来自 10.0.0.222 的回复: 字节=32 时间<1ms TTL=64

10.0.0.222 的 Ping 统计信息:
    数据包: 已发送 = 4，已接收 = 4，丢失 = 0 (0% 丢失)，
往返行程的估计时间(以毫秒为单位):
    最短 = 0ms，最长 = 1ms，平均 = 0ms
```

> `win11 → Ubuntu_ens37`
>
> Ping内网网卡，ping不通

![1770816215745](images/1770816215745.png)

```bash
正在 Ping 192.168.100.10 具有 32 字节的数据:
请求超时。
请求超时。
请求超时。
请求超时。

192.168.100.10 的 Ping 统计信息:
    数据包: 已发送 = 4，已接收 = 0，丢失 = 4 (100% 丢失)，
```

> `Kali → Ubuntu_ens33`
>
> Ping出网网卡，可以ping通

![1770816339990](images/1770816339990.png)

```bash
┌──(root㉿jarway)-[~]
└─# ping 10.0.0.222   
PING 10.0.0.222 (10.0.0.222) 56(84) bytes of data.
64 bytes from 10.0.0.222: icmp_seq=1 ttl=64 time=0.802 ms
64 bytes from 10.0.0.222: icmp_seq=2 ttl=64 time=1.50 ms
64 bytes from 10.0.0.222: icmp_seq=3 ttl=64 time=1.15 ms

--- 10.0.0.222 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2013ms
rtt min/avg/max/mdev = 0.802/1.152/1.503/0.286 ms                                               
```

> `Kali → Ubuntu_ens37`
>
> Ping内网网卡，ping不通

![1770816427993](images/1770816427993.png)

```bash
┌──(root㉿jarway)-[~]
└─# ping 192.168.100.10
PING 192.168.100.10 (192.168.100.10) 56(84) bytes of data.

--- 192.168.100.10 ping statistics ---
8 packets transmitted, 0 received, 100% packet loss, time 7165ms
```

### 4. 外网 → Debain

> `Win11 Ping Debain`
>
> 收到LAN区段隔离，外网无法访问内网

![1770816555304](images/1770816555304.png)

> `Kali Ping Debain`
>
> 收到LAN区段隔离，外网无法访问内网



```bash
┌──(root㉿jarway)-[~]
└─# ping 192.168.100.11
PING 192.168.100.11 (192.168.100.11) 56(84) bytes of data.
--- 192.168.100.11 ping statistics ---
5 packets transmitted, 0 received, 100% packet loss, time 4085ms
```

![1770816601711](images/1770816601711.png)

| 测试项    | 源            | 目标          | 结果     | 说明                 |
| :-------- | :------------ | :------------ | :------- | :------------------- |
| ✅ LAN互通 | Ubuntu(ens37) | Debian(ens33) | **通**   | 跳板机能访问内网     |
| ✅ LAN互通 | Debian(ens33) | Ubuntu(ens37) | **通**   | 内网能回连跳板       |
| ✅ NAT出网 | Win11/Kali    | Ubuntu(ens33) | **通**   | 外网能访问跳板       |
| ✅ LAN隔离 | Win11/Kali    | Ubuntu(ens37) | **不通** | 外网不能直连内网卡   |
| ✅ LAN隔离 | Win11/Kali    | Debian(ens33) | **不通** | **核心隔离策略生效** |

