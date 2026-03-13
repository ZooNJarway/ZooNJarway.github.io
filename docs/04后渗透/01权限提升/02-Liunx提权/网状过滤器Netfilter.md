# **· Netfilter是什么**

> Netfilter是Linux内核的数据包过滤框架

`主要组件：`

- iptables/nftables（用户空间工具）
- 内核模块（实现具体功能）
- 钩子点（Hook Points）

`五个预定义的网络包处理阶段`

```bash
NF_IP_PRE_ROUTING    # 进入网卡后，路由前
NF_IP_LOCAL_IN       # 路由后，本地进程接收前
NF_IP_FORWARD        # 转发数据包
NF_IP_LOCAL_OUT      # 本地进程发送后，路由前
NF_IP_POST_ROUTING   # 路由后，发送到网卡前
```

![1768992278801](images/1768992278801.png)

---

# **· CVE-2022-25636** 

`nftables双重释放`

> **影响版本**：Linux 5.4-rc1~5.17-rc5。5.17-rc6 已修补。
>
> PoC下载：https://github.com/Bonfee/CVE-2022-25636

`测试环境`

```bash
5.15.0-139-generic
Linux version 5.15.0-139-generic (buildd@lcy02-amd64-067) (gcc (Ubuntu 9.4.0-1ubuntu1~20.04.2) 9.4.0, GNU ld (GNU Binutils for Ubuntu) 2.34) #149~20.04.1-Ubuntu SMP Wed Apr 16 08:29:56 UTC 2025

apt install -y gcc make libfuse-dev libmnl-dev libnftnl-dev linux-headers-$(uname -r)
apt install gcc make linux-headers-$(uname -r)
```

> 假设已拿下webshell

![1768997139640](images/1768997139640.png)

> 上传Poc到/tmp/路径下

![1768997312231](images/1768997312231.png)

> 编译

```bash
make
```

![1768998391722](images/1768998391722.png)

> 运行

```bash
./exploit
```

> 理论上应该是成功的，由于我这台机器很小，启动后队列瞬间就满了，导致队列不足

![1768999166366](images/1768999166366.png)

```bash
ipcrm -a 2>/dev/null || true # 清空队列
sudo sysctl -w kernel.msgmni=2048  # 设定上限也不行
sudo sysctl -w kernel.msgmnb=6553600
```

---

# **· CVE-2022-1015 **

`nftables UAF`

```bash
make
./pwn
```



![1769000796015](images/1769000796015.png)

---

# **· CVE-2021-22555**

 (xtables UAF)

```bash
gcc -m32 -static -o exploit exploit.c
./exploit
```

---

