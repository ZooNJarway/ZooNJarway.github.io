# **· 网络命令**

## **1. IP**

### `1.1 查看IP信息`

```bash
root㉿jarway)-[~]
└─# ip a       
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 00:0c:29:7c:0d:f3 brd ff:ff:ff:ff:ff:ff
    inet 10.0.0.104/24 brd 10.0.0.255 scope global noprefixroute eth0
       valid_lft forever preferred_lft forever
    inet6 fe80::e14b:6ade:dd3f:edbc/64 scope link noprefixroute 
       valid_lft forever preferred_lft forever
# ============================================= #
inet 10.0.0.104/24 -> 10.0.0.104:ip地址，/24 -> 子网掩码
```

### `1.2 出口信息`

```bash
┌──(root㉿jarway)-[~]
└─# ip r
default via 10.0.0.2 dev eth0 proto static metric 100 
10.0.0.0/24 dev eth0 proto kernel scope link src 10.0.0.104 metric 100
# ===================================== #
default via 10.0.0.2 -> 出口网关
```

### `1.3 网络接口`

```bash
┌──(root㉿jarway)-[~]
└─# ip -s link show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    RX:  bytes packets errors dropped  missed   mcast           
           480       8      0       0       0       0 
    TX:  bytes packets errors dropped carrier collsns           
           480       8      0       0       0       0 
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
    link/ether 00:0c:29:7c:0d:f3 brd ff:ff:ff:ff:ff:ff
    RX:  bytes packets errors dropped  missed   mcast           
          1148      13      0       0       0       0 
    TX:  bytes packets errors dropped carrier collsns           
          3892      38      0       0       0       0
```

### `1.4 ARP/NDP缓存`

```bash
┌──(root㉿jarway)-[~]
└─# ip neigh show
10.0.0.2 dev eth0 lladdr 00:50:56:fb:db:ae STALE

- flush # 清空缓存
```

### `1.5 网络命名空间`

```bash
(root㉿jarway)-[~]
└─# ip netns list
```

### `1.5 实用案例`

```bash
# 全面收集网络信息
┌──(root㉿jarway)-[~]
└─# ip a show && ip r show && ip neigh show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 00:0c:29:7c:0d:f3 brd ff:ff:ff:ff:ff:ff
    inet 10.0.0.104/24 brd 10.0.0.255 scope global noprefixroute eth0
       valid_lft forever preferred_lft forever
    inet6 fe80::e14b:6ade:dd3f:edbc/64 scope link noprefixroute 
       valid_lft forever preferred_lft forever
default via 10.0.0.2 dev eth0 proto static metric 100 
10.0.0.0/24 dev eth0 proto kernel scope link src 10.0.0.104 metric 100 
10.0.0.2 dev eth0 lladdr 00:50:56:fb:db:ae REACHABLE 
```

```bash
# 识别所有网络接口（包括隐藏的）
┌──(root㉿jarway)-[~]
└─# ip link show | grep -E "^[0-9]+:" | awk -F: '{print $2}'
 lo
 eth0
```

```bash
# 检查是否有多IP绑定（可能用于负载均衡或隐藏服务）
┌──(root㉿jarway)-[~]
└─# ip addr show | grep "inet " | grep -v "127.0.0.1"
    inet 10.0.0.104/24 brd 10.0.0.255 scope global noprefixroute eth0
```

## **2. ss**

```bash
ss -tnulp
┌──(root㉿jarway)-[~]
└─# ss -tnulp
Netid    State     Recv-Q    Send-Q         Local Address:Port         Peer Address:Port    Process                                                                                                                                                           
tcp      LISTEN    0         128                  0.0.0.0:22                0.0.0.0:*        users:(("sshd",pid=919,fd=3))                                                                                                                                    
tcp      LISTEN    0         511                        *:80                      *:*        users:(("apache2",pid=955,fd=4),("apache2",pid=954,fd=4),("apache2",pid=953,fd=4),("apache2",pid=952,fd=4),("apache2",pid=951,fd=4),("apache2",pid=941,fd=4))    
tcp      LISTEN    0         128                     [::]:22                   [::]:*        users:(("sshd",pid=919,fd=4))  
#==========================================
-t:tcp
-u:udp
-n:以数字形式
-l:监听状态的套接字
-P:显示进程ID
```

### 显示选项

| 选项                | 说明                                 |
| :------------------ | :----------------------------------- |
| `-t`, `--tcp`       | 显示 TCP 套接字                      |
| `-u`, `--udp`       | 显示 UDP 套接字                      |
| `-4`, `--ipv4`      | 仅显示 IPv4 套接字                   |
| `-6`, `--ipv6`      | 仅显示 IPv6 套接字                   |
| `-l`, `--listening` | 显示监听状态的套接字                 |
| `-a`, `--all`       | 显示所有套接字（监听+非监听）        |
| `-n`, `--numeric`   | 不解析服务名（显示端口号而非服务名） |
| `-p`, `--processes` | 显示使用套接字的进程信息             |
| `-s`, `--summary`   | 显示套接字使用统计                   |
| `-o`, `--options`   | 显示计时器信息                       |

### 输出格式选项

| 选项                | 说明                   |
| :------------------ | :--------------------- |
| `-e`, `--extended`  | 显示详细套接字信息     |
| `-m`, `--memory`    | 显示套接字内存使用情况 |
| `-i`, `--info`      | 显示 TCP 内部信息      |
| `-H`, `--no-header` | 不显示标题行           |

### 各字段含义详解

| 字段                   | 含义                               |
| :--------------------- | :--------------------------------- |
| **Netid**              | 套接字类型：tcp, udp, raw, unix 等 |
| **State**              | 连接状态（见下方状态说明）         |
| **Recv-Q**             | 接收队列中的字节数                 |
| **Send-Q**             | 发送队列中的字节数                 |
| **Local Address:Port** | 本地地址和端口                     |
| **Peer Address:Port**  | 远端地址和端口                     |
| **Process**            | 使用该套接字的进程信息             |

### TCP 状态

| 状态             | 含义                       | 渗透测试关注度 |
| :--------------- | :------------------------- | :------------- |
| **LISTEN**       | 监听状态，等待连接         | ★★★★★          |
| **ESTABLISHED**  | 已建立的连接               | ★★★★★          |
| **SYN-SENT**     | 发送 SYN 后等待响应        | ★★★☆☆          |
| **SYN-RECEIVED** | 收到 SYN 并发送 SYN-ACK    | ★★★☆☆          |
| **FIN-WAIT-1**   | 发送 FIN 后等待对方 FIN    | ★★☆☆☆          |
| **FIN-WAIT-2**   | 收到对方 ACK，等待对方 FIN | ★★☆☆☆          |
| **TIME-WAIT**    | 等待足够时间确保连接关闭   | ★★☆☆☆          |
| **CLOSE-WAIT**   | 收到 FIN 但尚未发送 FIN    | ★★★☆☆          |
| **CLOSED**       | 连接已关闭                 | ★☆☆☆☆          |

### 过滤功能

> `ss` 的过滤功能非常强大，可以直接在命令行中过滤结果：

#### `按端口过滤`

```bash
# 显示使用22端口的连接
ss -t src :22
ss -t dst :22

# 显示源端口或目标端口为80的连接
ss -t sport = :80
ss -t dport = :80

# 显示端口范围
ss -t sport \> :1024
ss -t sport \< :1024
ss -t sport \>= :1000 and sport \<= :2000
```

#### `按IP地址过滤`

```bash
# 显示与特定IP的连接
ss -t dst 192.168.1.1
ss -t src 192.168.1.100

# 显示特定网段的连接
ss -t dst 192.168.1.0/24
```

#### `按状态过滤`

```bash
# 显示所有监听状态的连接
ss -t state listening

# 显示所有已建立的连接
ss -t state established

# 显示除监听外的所有连接
ss -t state connected

# 显示所有非监听连接
ss -t state !listening
```

#### `组合过滤`

```bash
# 显示所有连接到外部80端口的已建立连接
ss -t state established dst :80

# 显示来自192.168.1.0/24的所有连接
ss -t src 192.168.1.0/24

# 显示所有状态为 TIME-WAIT 的连接
ss -t state time-wait
```

## 3. Dig

### `基本DNS查询`

```bash
┌──(root㉿jarway)-[~]
└─# dig www.oldboyedu.com 

; <<>> DiG 9.20.0-Debian <<>> www.oldboyedu.com
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 61768
;; flags: qr rd ra; QUERY: 1, ANSWER: 9, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
;; QUESTION SECTION:
;www.oldboyedu.com.             IN      A

;; ANSWER SECTION:
www.oldboyedu.com.      600     IN      CNAME   www.oldboyedu.com.w.kunlungr.com.
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.134.51
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.133.98
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.133.99
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.133.100
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.133.97
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.134.52
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.134.53
www.oldboyedu.com.w.kunlungr.com. 60 IN A       117.157.134.54

;; Query time: 307 msec
;; SERVER: 223.5.5.5#53(223.5.5.5) (UDP)
;; WHEN: Fri Feb 06 22:54:39 EST 2026
;; MSG SIZE  rcvd: 217

```

`只查询IP地址`

```bash
┌──(root㉿jarway)-[~]
└─# dig +short www.oldboyedu.com
www.oldboyedu.com.w.kunlungr.com.
117.157.133.99
117.157.133.98
117.157.133.97
117.157.134.54
117.157.134.53
117.157.134.52
117.157.134.51
117.157.133.100
```

`查询邮件地址`

```bash
┌──(root㉿jarway)-[~]
└─# dig mx www.oldboyedu.com    

; <<>> DiG 9.20.0-Debian <<>> mx www.oldboyedu.com
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 1111
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 1, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
;; QUESTION SECTION:
;www.oldboyedu.com.             IN      MX

;; ANSWER SECTION:
www.oldboyedu.com.      600     IN      CNAME   www.oldboyedu.com.w.kunlungr.com.

;; AUTHORITY SECTION:
w.kunlungr.com.         299     IN      SOA     ns3.kunlungr.com. root.taobao.com. 35 3600 3600 360000 300

;; Query time: 204 msec
;; SERVER: 223.5.5.5#53(223.5.5.5) (UDP)
;; WHEN: Fri Feb 06 22:56:34 EST 2026
;; MSG SIZE  rcvd: 159
```

