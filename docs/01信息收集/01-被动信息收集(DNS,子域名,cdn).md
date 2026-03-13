# 信息收集-(DNS & Domain)

> 信息收集是渗透测试和网络安全评估中至关重要的第一步，在不惊动`IDS`，`IPS`的情况下，尽可能全面地搜集情报。下面这个是我的整体思路：

![1760451861714](images/1760451861714.png)

---

## **· 域名与DNS信息**

> - **攻击面测绘**：通过**子域名发现**，安全人员可以找到一个组织所有暴露在互联网上的入口点（如 `admin.example.com`, `test.example.com`），其中一些可能因疏于管理而存在漏洞。
> - **寻找真实服务器**：网站使用CDN（内容分发网络）来隐藏和保护其源服务器。通过**CDN检测与真实IP查找**，安全研究人员可以尝试绕过CDN，找到网站的“老巢”，以进行更深入的安全评估或防御加固。
> - **调查网络攻击**：分析钓鱼网站或恶意软件的域名和IP信息，追踪其来源和托管基础设施。

| 功能领域                | 工具类型   | 工具名称                     | 主要用途/特点                                        |
| :---------------------- | :--------- | :--------------------------- | :--------------------------------------------------- |
| **DNS记录查询**         | 命令行工具 | **nslookup** (Windows)       | 基础DNS查询，内置于Windows系统                       |
|                         | 命令行工具 | **dig** (Linux/Mac)          | 显示详细的DNS解析信息                                |
|                         | 在线工具   | **MXToolBox**                | 支持多种记录类型查询，功能全面                       |
|                         | 在线工具   | **Google Admin Toolbox**     | 可指定查询特定DNS服务器，提供详细TTL信息             |
|                         | 在线工具   | **站长之家DNS查询**          | 支持查看国内各运营商解析结果                         |
| **子域名发现**          | 在线工具   | **uutool在线工具**           | 输入主域名即可快速查询，结果可导出                   |
|                         | 在线工具   | **Columbus**                 | 基于API的子域名发现服务，可快速返回大量结果          |
|                         | 命令行工具 | **xsubfind3r**               | 从众多被动在线数据源收集子域名信息，适合整合进工作流 |
| **CDN检测与真实IP查找** | 在线工具   | **站长之家超级Ping**         | 通过多地Ping检测，判断是否存在CDN                    |
|                         | 在线工具   | **securitytrails CDN查找器** | 专门用于查找网站是否使用了CDN                        |
|                         | 技术方法   | **查询DNS历史记录**          | 寻找使用CDN前的IP记录                                |
|                         | 技术方法   | **查询子域名**               | 部分子域名可能未接入CDN，从而暴露真实IP              |
|                         | 技术方法   | **检查邮件服务器头信息**     | 从网站发出的邮件中寻找原始IP                         |

**常用DNS服务器列表**

- Google Public DNS: `8.8.8.8`, `8.8.4.4`
- Cloudflare DNS: `1.1.1.1`, `1.0.0.1`
- OpenDNS: `208.67.222.222`, `208.67.220.220`
- 阿里云DNS: `223.5.5.5`, `223.6.6.6`
- 114DNS: `114.114.114.114`, `114.114.115.115`

### (一)  nslookup

#### 基础信息

##### `所有DNS记录类型`

```bash
nslookup -type=ANY <target.com>
```

![1760283683929](images/1760283683929.png)

> 核心信息：
>
> 这个 `HINFO` 记录的内容 `CPU = RFC8482` **极有可能是一个人为设置的、非标准的记录**。
>
> - **`RFC8482`是什么？** 它是一个`IETF`的标准文档，标题是 **"提供最小化响应的`SERVFAIL`法"**。简单说，这是一种`DNS`查询隐私保护技术，当`DNS`服务器不想回答你的问题时，它会返回一个`SERVFAIL`错误，而不是直接说"这个域名不存在"。
> - **为什么设置这个值？** 这通常是域名所有者或安全管理员故意设置的"陷阱"或"标记"，目的可能是：
>   1. **迷惑和干扰攻击者**：提供无用的、误导性的信息。
>   2. **标记和告警**：一些安全监控系统会记录对特定记录（如这个奇怪的`HINFO`）的查询。如果一个攻击者工具（如`nslookup -type=ANY`）扫描到了这个记录，安全团队可能会收到警报，知道有人正在对他们的域名进行深度侦察。
>   3. **占用攻击者时间**：让渗透测试员或攻击者去研究这个无用的RFC文档，浪费其时间。

```bash
nslookup -debug <target.com>
```

![1760283786005](images/1760283786005.png)

![1760283809556](images/1760283809556.png)

> 核心信息：
>
> - `IP地址 (203.107.60.192)：` 这是攻击的直接目标。有了IP，我们可以进行端口扫描、服务识别、漏洞探测等后续操作。
> - `TTL = 600秒：`非常短的TTL（生存时间）。这通常意味着：
>   - **基础设施可能在使用负载均衡或CDN**，通过短TTL可以快速切换后端服务器。
>   - **可能正在计划或正在进行网络变更**。
>   - **从攻击者视角**：短TTL使得通过DNS缓存来长期确定服务器位置变得困难，目标IP可能会变。

##### `查询域名服务器`

```bash
nslookup -type=NS target.com
```

![1760284525208](images/1760284525208.png)

> - **服务商**： `alidns.com` 是**阿里巴巴/阿里云**提供的企业级DNS解析服务。
> - **目标拥有专业的技术运维**： 他们没有使用注册商提供的免费DNS或自建DNS，而是选择了付费、高可用的云服务。这表明目标具备一定的技术实力和预算。
> - **高可靠性与安全性**： 像阿里巴巴这样的服务提供高防攻击能力、高可用性、全球任播网络等。直接对基础设施进行攻击的难度大大增加。

```bash
# 指定公共DNS服务器获取更准确结果
nslookup -type=NS target.com 223.5.5.5
```

![1760284808032](images/1760284808032.png)



#### 子域名枚举

##### `NS服务器查子域名`

```bash
nslookup -type=NS target.com  # 先获取权威NS服务器
nslookup -type=A sub.target.com ns1.target.com # 然后使用权威NS查询
```

![1760285096624](images/1760285096624.png)

> 返回了服务器信息（`vip1.alidns.com` 的IP是 `47.108.36.161`），但在“名称”部分没有任何记录。这通常意味着 **www.oldboyedu.com 这个子域名没有配置A记录**，或者根本不存在。



#### 邮件服务器侦察

##### `获取MX记录和邮件服务器IP`

```bash
nslookup -type=MX target.com
nslookup -type=A mail.target.com # 查询邮件服务器A记录
```

![1760285431519](images/1760285431519.png)

![1760285631479](images/1760285631479.png)

> `oldboyedu.com` 这个域名的邮件服务是由 **腾讯企业邮箱** 处理的。
>
> `mxbiz1.qq.com` 和 `mxbiz2.qq.com` 是腾讯企业邮箱的官方邮件交换器。
>
> `preference = 5` 表示这两个服务器优先级相同，可以进行负载均衡。
>
> - **不同的防御体系**： 攻击阿里云上的Web服务器和攻击腾讯的邮件系统，需要完全不同的策略和知识。邮件系统的安全防护可能独立于Web体系。
> - **新的突破口**： 如果Web服务器坚固无比，那么邮件系统就可能成为一个更容易的突破口。经典的网络入侵往往始于一封钓鱼邮件。



##### `邮件服务器反向查找`

```bash
# 获取MX服务器IP后反向查询
nslookup -type=PTR 42.194.253.16
```

> **渗透测试价值**：
>
> - **基础设施情报**： 配置了PTR记录的服务器通常属于更专业、更注重规范管理的组织（例如，邮件服务器必须有PTR记录才能避免被标记为垃圾邮件）。**没有PTR记录可能表明**
>   - 这是一个云服务商（如阿里云、腾讯云）的普通弹性公网IP。
>   - 可能是一个负载均衡器、CDN节点或临时性的云主机。
>   - 管理员没有特意为它设置反向解析。

`综合扫描批处理脚本`

```bat
@echo off
chcp 65001 >nul
title DNS扫描工具

if "%1"=="" (
    echo 用法: %0 ^<域名^>
    echo 示例: %0 oldboyedu.com
    pause
    exit /b 1
)

set domain=%1

:: 修复文件名中的空格问题
set "hour=%time:~0,2%"
set "minute=%time:~3,2%"
set "hour=%hour: =0%"  :: 将空格替换为0
set outfile=DNS_%domain%_%hour%%minute%.txt

echo 正在扫描 %domain% ...
echo 结果将保存到: %outfile%
echo.

echo DNS扫描报告 - %domain% > "%outfile%"
echo 扫描时间: %date% %time% >> "%outfile%"
echo ========================= >> "%outfile%"

:: 使用公共DNS服务器避免超时
set dns_server=8.8.8.8

for %%t in (A NS MX TXT) do (
    echo 查询 %%t 记录...
    echo. >> "%outfile%"
    echo [%%t记录] >> "%outfile%"
    nslookup -type=%%t %domain% %dns_server% >> "%outfile%" 2>&1
)

echo. >> "%outfile%"
echo [子域名扫描] >> "%outfile%"
for %%s in (www ftp mail admin api cdn vpn test blog shop ns1 ns2) do (
    nslookup -type=A %%s.%domain% %dns_server% >nul 2>&1 && echo 发现: %%s.%domain% >> "%outfile%"
)

:: 添加IP地址信息
echo. >> "%outfile%"
echo [IP地址信息] >> "%outfile%"
nslookup -type=A %domain% %dns_server% | findstr "Address" >> "%outfile%"

echo.
echo 扫描完成!
echo 结果文件: %outfile%

start notepad "%outfile%"
pause
```

```bash
# 基本用法
dns_scan.bat example.com
```



### (二)  dig

#### 基础域名信息收集

##### `基本 A 记录查询`

```bash
dig example.com A
```

![1760345966531](images/1760345966531.png)

> - 域名 `gsupl.edu.cn` 存在且注册在案
> - 查询状态为 `NOERROR`，说明域名有效
>
> - 序列号: `2100000850` (可用于跟踪DNS更新)



##### `获取所有记录类型`

```bash
dig example.com ANY
```

![1760346216089](images/1760346216089.png)

> - RFC8482 规范了 "通过提供最小化响应来减轻DNS放大攻击"
> - 当查询类型为 `ANY` 时，许多DNS服务器会返回 `HINFO` 记录而不是真实的DNS信息
>
> 这个结果表明目标组织有**较好的DNS安全意识**，实施了现代DNS安全实践。这意味着：
>
> 1. **不能通过ANY查询快速枚举所有记录**
> 2. **需要更耐心地进行针对性侦察**
> 3. **目标可能还有其他安全措施**

#### 权威域名服务器查询

##### `查询 NS 记录`

```bash
dig example.com NS
```

![1760346374643](images/1760346374643.png)

> - **主NS服务器**: `ns1.gsupl.edu.cn`
> - **辅NS服务器**: `ns2.gsupl.edu.cn`
> - 标准的双NS服务器配置，提供冗余



##### `从权威服务器直接查询`

```bash
# 先获取权威NS
dig example.com NS +short
# 然后从权威NS查询
dig @ns1.example.com example.com A
```

![1760346560793](images/1760346560793.png)

> - **IP地址**: `210.26.64.36`
> - **TTL**: 3600秒（1小时）
> - 这是主DNS服务器的实际IP地址
> - **没有A记录** - 主域名没有直接指向任何IP
> - **SOA记录**显示：
>   - 权威服务器: `ns.gsupl.edu.cn`（注意不是ns1/ns2）
>   - 管理员邮箱: `admin.example.com`（仍然是占位符）
>   - **极短TTL**: 5秒 - 这很不寻常！
>
> - NS记录指向：`ns1.gsupl.edu.cn` 和 `ns2.gsupl.edu.cn`
> - SOA记录指向：`ns.gsupl.edu.cn`
> - 这表明可能存在配置不一致



#### 邮件服务器侦察

##### `MX 记录查询`

```bash
dig example.com MX
```

![1760346782503](images/1760346782503.png)

> 1. **邮件服务提供商**
>
> - **使用腾讯企业邮箱**（QQ企业邮）：
>   - `mxbiz1.qq.com` (优先级5)
>   - `mxbiz2.qq.com` (优先级10)
>
> 2. **MX记录配置**
>
> - **优先级5**: `mxbiz1.qq.com` (主邮件服务器)
> - **优先级10**: `mxbiz2.qq.com` (备用邮件服务器)
> - **TTL**: 3600秒（标准配置）



#### DNS 跟踪和调试

##### `跟踪 DNS 解析过程`

```bash
dig example.com A +trace
```

![1760346971391](images/1760346971391.png)

```bash
┌──(root㉿jarway)-[~]
└─# dig gsupl.edu.cn A +trace 

; <<>> DiG 9.20.0-Debian <<>> gsupl.edu.cn A +trace
;; global options: +cmd
.                       185     IN      NS      e.root-servers.net.
.                       185     IN      NS      d.root-servers.net.
.                       185     IN      NS      c.root-servers.net.
.                       185     IN      NS      b.root-servers.net.
.                       185     IN      NS      a.root-servers.net.
.                       185     IN      NS      m.root-servers.net.
.                       185     IN      NS      l.root-servers.net.
.                       185     IN      NS      k.root-servers.net.
.                       185     IN      NS      j.root-servers.net.
.                       185     IN      NS      i.root-servers.net.
.                       185     IN      NS      h.root-servers.net.
.                       185     IN      NS      g.root-servers.net.
.                       185     IN      NS      f.root-servers.net.
;; Received 444 bytes from 223.5.5.5#53(223.5.5.5) in 28 ms

;; UDP setup with 2001:500:1::53#53(2001:500:1::53) for gsupl.edu.cn failed: network unreachable.
;; no servers could be reached

;; UDP setup with 2001:500:1::53#53(2001:500:1::53) for gsupl.edu.cn failed: network unreachable.
;; no servers could be reached

;; UDP setup with 2001:500:1::53#53(2001:500:1::53) for gsupl.edu.cn failed: network unreachable.
cn.                     172800  IN      NS      a.dns.cn.
cn.                     172800  IN      NS      b.dns.cn.
cn.                     172800  IN      NS      c.dns.cn.
cn.                     172800  IN      NS      d.dns.cn.
cn.                     172800  IN      NS      e.dns.cn.
cn.                     172800  IN      NS      ns.cernet.net.
cn.                     86400   IN      DS      33094 8 2 CCCF13ED73A83244F7D2936F0B6C3507D85C3EBC5E1BE4FB644064BC 5B5FE3B2
cn.                     86400   IN      RRSIG   DS 8 1 86400 20251026050000 20251013040000 61809 . Ax9kfmylS9bkNyg3tyljcUPBrTnSJtuXxExqNeLp/6TodWNWTWHHH+/1 lqKMvLgS6cFb+DL6j0Zq31yWVuivC9It2b1mn6c3Fd/V7c/C+faZJfiP jB2TSJpxTBkPV3dy/gJDs75pPspE5eeuI82JObGLiTekelYBBT4NyH9e yvkTh6nyIlAcqXSxVUnmMGdTpyLNEpfYTagxYRRBaE+lfdbKkpAJm/ar xxBJ++qE5uiglspW+LI4MqIedLDwyLmBbgiSI4SHKF7p3H9kwkTdJ33e v0NqKaJCVUnanlDJ3P2GWs8a5t9nXHvNtc4NIVClGTPoj2cfVzYNUkwp rBipog==
;; Received 723 bytes from 192.203.230.10#53(e.root-servers.net) in 76 ms

edu.cn.                 172800  IN      NS      ns4.cernet.net.
edu.cn.                 172800  IN      NS      ns5.cernet.net.
edu.cn.                 172800  IN      NS      dns2.edu.cn.
edu.cn.                 172800  IN      NS      dns3.edu.cn.
edu.cn.                 172800  IN      NS      dns.edu.cn.
edu.cn.                 172800  IN      NS      ns2.cernet.net.
edu.cn.                 86400   IN      DS      15397 8 1 CA602972D554DF57CC8322C18D9CF942FAC47430
edu.cn.                 86400   IN      DS      15397 8 2 3A6C89D32B3143D193521CE64389548821DA90F770AB09ECD9C8680B 2F4848B5
edu.cn.                 86400   IN      RRSIG   DS 8 2 86400 20251021031844 20250921021844 38388 cn. nIiR+bKfOQ9ojuFVmw97DSQDM6ISpVRnOopYW8vawWHZruHKvY2O9qr2 RKjwBFiFkuCUJfwMZ7jdZhaAsuDjTsdVDCZIl8unia4TDUpBsgAckFOM H60gmO3atVqQaK1bShY225+Mbxq9XSRgqzTOQ3rdYo3X1D/oIVjjKXTD bVg=
;; Received 567 bytes from 202.112.0.44#53(ns.cernet.net) in 100 ms

gsupl.edu.cn.           172800  IN      NS      ns1.gsupl.edu.cn.
gsupl.edu.cn.           172800  IN      NS      ns2.gsupl.edu.cn.
7BIE74R29CSII30PR1H5U8D10IJ93L7D.edu.cn. 21600 IN NSEC3 1 1 0 - 8399FTV70V65KB1AM314E1LV9KNPSVI6 NS SOA RRSIG DNSKEY NSEC3PARAM CDS CDNSKEY
7BIE74R29CSII30PR1H5U8D10IJ93L7D.edu.cn. 21600 IN RRSIG NSEC3 8 3 21600 20251026221710 20251012213339 44583 edu.cn. SCPUNeOZ8bNh7O6h4aVGEwPqIT5y7SBwLhYpPA2WYFt95DdYdlpRjZ/8 jQ+En1MEwTDuiCntr8bNxGBxsAhoFqmALHkPEFqPu/JXgD7ySMosdhM0 OWqONiztx5SDt8ooJ4hgq9v1Q8uXEJGw9rVlYBqCrfcV3KgL36wdgNMW 9PblIPsMK1zzjnZzGes9w5P92tL3/+2/TyHN1I/YL+jpp08WDFvRW9X0 gT/3tvMJjRvjY7oUVX9Ij407NRYGvRNU9SuUzryErfRfAS69hLIk0cqA CTyYa30BVYZWE7OJ0fRALXFw4To6Prel0i59OLO28SQlX2i6hZJNwMax QkdXKg==
UFRPAJJ7GBFQ3DRJ190LKJ0E1O2PECCS.edu.cn. 21600 IN NSEC3 1 1 0 - USV5D2IQDGM8LQM9003QE9LQM5F94MHP A RRSIG
UFRPAJJ7GBFQ3DRJ190LKJ0E1O2PECCS.edu.cn. 21600 IN RRSIG NSEC3 8 3 21600 20251022132337 20251008122851 44583 edu.cn. JWM0evrNdMQVVUyrWYqz4m4RCb4E+4YRC6Q2tzlx2CbBMx3sjex+eX+5 5hz+beqyy25FLDmnj/TyPP8bPZt6DARs0nR5/ucxUkE8PgvhhFPBK3cm OsSHM4PNzVH9MQDbv1NtnlQ4wqRC3gWD8g+o46q0jcHPr6BxFxnIKGsQ sTX+EjAWFMCfSfekT8zVF7KQrwpHFLD5l7EcYIa56cRPe3pfa1Ws8UbN W5uwn07yLv4ZfVjo8Rd1oKrhQnvq+mk5/DtxMt/zcbvoGC7FNbPiGEXk ULtJXTMM48xd3Hxk9/MaVO+tk24GVjPnxsQ5RMhd9Vt+cyuoylfhKQXf x/A3Kg==
;; Received 941 bytes from 193.174.75.78#53(ns4.cernet.net) in 216 ms

gsupl.edu.cn.           7200    IN      SOA     ns.gsupl.edu.cn. admin.example.com. 2100000850 10800 900 604800 86400
;; Received 125 bytes from 210.26.64.50#53(ns2.gsupl.edu.cn) in 0 ms

```

> 1. **DNS解析路径**
>
> - **根服务器** → **.cn TLD** → **edu.cn** → **gsupl.edu.cn**
> - 完整的DNS层次结构可见
>
> 2. **权威DNS服务器确认**
>
> - **ns1.gsupl.edu.cn**
> - **ns2.gsupl.edu.cn** - IP: `210.26.64.50` (从响应中发现)
>
> 3. **DNSSEC配置**
>
> - 在 `.cn` 和 `edu.cn` 级别启用了DNSSEC
> - 使用了NSEC3记录，提供安全的否认存在
>
> 4. **重要IP地址发现**
>
> - **ns2.gsupl.edu.cn**: `210.26.64.50`
> - 结合之前发现的ns1: `210.26.64.36`

`综合扫描脚本`

```sh
#!/bin/bash
# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 <域名>"
    echo "示例: $0 gsupl.edu.cn"
    exit 1
fi

DOMAIN="$1"
echo -e "${GREEN}[*] 开始DNS侦察: $DOMAIN${NC}"
echo "========================================"

# 1. 基础DNS记录查询
echo -e "${YELLOW}[1] 基础DNS记录查询${NC}"

echo -e "${BLUE}A 记录:${NC}"
dig "$DOMAIN" A +short

echo -e "${BLUE}NS 记录:${NC}"
dig "$DOMAIN" NS +short

echo -e "${BLUE}MX 记录:${NC}"
dig "$DOMAIN" MX +short

echo -e "${BLUE}TXT 记录:${NC}"
dig "$DOMAIN" TXT +short

echo -e "${BLUE}SOA 记录:${NC}"
dig "$DOMAIN" SOA +short

echo -e "${BLUE}AAAA 记录:${NC}"
dig "$DOMAIN" AAAA +short

# 2. 子域名枚举
echo -e "${YELLOW}[2] 常见子域名枚举${NC}"

subdomains=("www" "mail" "ftp" "admin" "test" "dev" "api" "vpn" "webmail" "portal" "oa" "crm" "ns1" "ns2" "mx" "smtp" "pop" "imap")

for sub in "${subdomains[@]}"; do
    result=$(dig "$sub.$DOMAIN" A +short 2>/dev/null)
    if [ -n "$result" ]; then
        echo -e "${GREEN}[+] $sub.$DOMAIN -> $result${NC}"
    fi
done

# 3. 区域传输测试
echo -e "${YELLOW}[3] 区域传输漏洞测试${NC}"

ns_servers=$(dig "$DOMAIN" NS +short 2>/dev/null)

if [ -z "$ns_servers" ]; then
    echo -e "${RED}[-] 无法获取NS服务器${NC}"
else
    for ns in $ns_servers; do
        echo -e "${BLUE}[*] 测试 $ns${NC}"
        # 先解析NS服务器的IP
        ns_ip=$(dig "$ns" A +short 2>/dev/null | head -1)
        if [ -n "$ns_ip" ]; then
            result=$(dig @"$ns_ip" "$DOMAIN" AXFR 2>/dev/null)
            if echo "$result" | grep -q "$DOMAIN"; then
                echo -e "${RED}[!] 区域传输漏洞存在: $ns${NC}"
            else
                echo -e "${GREEN}[+] $ns 安全${NC}"
            fi
        else
            echo -e "${RED}[-] 无法解析 $ns${NC}"
        fi
    done
fi

# 4. 安全记录检查
echo -e "${YELLOW}[4] DNS安全记录检查${NC}"

# SPF检查
if dig "$DOMAIN" TXT +short 2>/dev/null | grep -q "v=spf1"; then
    echo -e "${GREEN}[+] SPF记录存在${NC}"
else
    echo -e "${RED}[-] SPF记录缺失${NC}"
fi

# DMARC检查
if dig "_dmarc.$DOMAIN" TXT +short 2>/dev/null | grep -q "v=DMARC1"; then
    echo -e "${GREEN}[+] DMARC记录存在${NC}"
else
    echo -e "${RED}[-] DMARC记录缺失${NC}"
fi

# 5. WHOIS信息
echo -e "${YELLOW}[5] WHOIS信息${NC}"
if command -v whois &> /dev/null; then
    whois "$DOMAIN" | grep -E "(Registrar|Creation Date|Updated Date|Expiration Date|Name Server)" | head -10
else
    echo -e "${BLUE}[*] whois命令不可用${NC}"
fi

echo "========================================"
echo -e "${GREEN}[*] DNS侦察完成: $DOMAIN${NC}"
```

![1760347929222](images/1760347929222.png)

### (三)  Boce<在线工具>

https://www.boce.com/

![1760348512073](images/1760348512073.png)

![1760348529027](images/1760348529027.png)

![1760348551769](images/1760348551769.png)

### (四) 360安全大脑 <在线工具>

https://ti.360.cn

![1760349045480](images/1760349045480.png)

![1760349103638](images/1760349103638.png)

![1760349117839](images/1760349117839.png)

### (五)  Net-Craft <在线工具>

https://sitereport.netcraft.com/

![1760349408837](images/1760349408837.png)

![1760349476167](images/1760349476167.png)

---

## **· 子域名发现**

> **子域名收集的意义在于将一个庞大的、防守坚固的“主域名”目标，分解成多个可能疏于防范的“子域名”小目标。** 它遵循了“柿子要挑软的捏”的原则，是攻击链中成本极低但回报极高的一环，能显著提高渗透测试的成功率。
>
> 1. **扩大攻击面**
>
> 主域名（如 `example.com`）的防护通常是最严密的，拥有最强的安全措施（如WAF、防火墙、负载均衡器等）。而子域名（如 `admin.example.com`， `dev.example.com`， `vpn.example.com`）可能由不同团队管理，安全水平参差不齐，更容易存在配置错误或已知漏洞。通过发现这些子域名，攻击者可以找到主站防御体系之外的薄弱环节进行突破。
>
> 2. **发现隐藏或遗忘的资产**
>
> 在企业发展过程中，可能会为特定项目（如测试、演示、临时活动）创建子域名，项目结束后便被遗忘，但服务依然在运行。这些“影子IT”资产通常缺乏维护、不打补丁，是极佳的攻击入口。子域名收集可以帮助发现这些被安全团队忽略的系统和应用。
>
> 3. **识别关键业务和敏感系统**
>
> 许多组织的关键业务功能部署在子域名上，例如：
>
> **管理后台**：`admin.example.com`， `backend.example.com`
>
> **远程接入**：`vpn.example.com`， `remote.example.com`
>
> **邮件系统**：`mail.example.com`， `owa.example.com`
>
> **API接口**：`api.example.com`
>
> **测试和开发环境**：`test.example.com`， `dev.example.com`（这些环境通常安全性较低）
> 定位这些关键系统，可以指引攻击者进行更有针对性的攻击。
>
> 4. **为后续攻击阶段做准备**
>
> 收集到的子域名列表是后续步骤的基础：
>
> **端口扫描与服务识别**：对每个发现的子域名进行端口扫描，找出开放的服务（如HTTP/HTTPS, SSH, FTP, RDP等）。
>
> **目录与文件扫描**：对Web服务进行目录爆破，寻找敏感文件（如备份文件、配置文件、日志文件）。
>
> **漏洞扫描与利用**：针对识别出的Web应用、服务版本进行漏洞扫描和利用尝试。

### (一) JSFinder脚本

```bash
 python JSFinder.py -u https://www.gsupl.edu.cn/ -d -ou url.txt -os s.txt
```

![1760357528641](images/1760357528641.png)

![1760357720373](images/1760357720373.png)

```txt
Find 42 Subdomain:
www.gsupl.edu.cn
xyh.gsupl.edu.cn
bkjxpg.gsupl.edu.cn
mkszyxy.gsupl.edu.cn
fxy.gsupl.edu.cn
msy.gsupl.edu.cn
hjfxy.gsupl.edu.cn
gjjlxy.gsupl.edu.cn
sfjcxy.gsupl.edu.cn
rgznxy.gsupl.edu.cn
jjxy.gsupl.edu.cn
sxy.gsupl.edu.cn
ggy.gsupl.edu.cn
wxxy.gsupl.edu.cn
wgyxy.gsupl.edu.cn
way.gsupl.edu.cn
ysxy.gsupl.edu.cn
tyb.gsupl.edu.cn
jxjyxy.gsupl.edu.cn
yjsc.gsupl.edu.cn
msw.gsupl.edu.cn
kyc.gsupl.edu.cn
zjkxsys.gsupl.edu.cn
sfjdzx.gsupl.edu.cn
fzxl.gsupl.edu.cn
xbmz.gsupl.edu.cn
xhjjfzyj.gsupl.edu.cn
szjjfzyj.gsupl.edu.cn
rsc.gsupl.edu.cn
bkzs.gsupl.edu.cn
jygzc.gsupl.edu.cn
gjjlhzc.gsupl.edu.cn
lib.gsupl.edu.cn
news.gsupl.edu.cn
qsnfzjy.gsupl.edu.cn
ztbcgglzx.gsupl.edu.cn
wlaqxcjd.gsupl.edu.cn
oa.gsupl.edu.cn
mail.gsupl.edu.cn
jwxt.gsupl.edu.cn
res.gsupl.edu.cn
xxgk.gsupl.edu.cn
```



### (二) 暴力破解工具

> 这样的工具很多，这个不好用，半天不出结果

![1760357877619](images/1760357877619.png)



### (三) Kali-dnsenum

```bash
dnsenum <example.com>
```

![1760358365148](images/1760358365148.png)

![1760358402808](images/1760358402808.png)

> 1. **确认主要目标**：主站 (`oldboyedu.com`) 和博客 (`blog.oldboyedu.com`) 在同一IP `203.107.60.192`。
> 2. **发现CDN后的真实服务器**：`www` 子域名在另一个IP段 (`180.95.230.70/29`)，需要单独扫描。
> 3. **识别独立攻击面**：
>    - **邮件系统**：针对腾讯企业邮箱进行钓鱼或密码喷洒攻击。
>    - **静态资源域名**：检查 `static.oldboyedu.com` 是否存在历史解析记录或配置错误导致的信息泄露。



### (五)  搜索引擎收集

```txt
site:oldboyedu.com
```

![1760358833905](images/1760358833905.png)

![1760358860817](images/1760358860817.png)

```txt
title:老男孩教育
```

![1760358930771](images/1760358930771.png)

> google搜索引擎手机信息

```bash
inurl   #用于搜索网页中包含url
	- inurl:www.oldboyedu.com
intext  #搜索网页中内容（body）包含字符串
	- intext:管理
site    #限制你搜索范围的主域名信息
	- site:www.oldboyedu.com
filetype  #查询你网站当中文件的后缀或者拓展名
	- filetype:pdf
intitle   #限制搜索网页标题的信息
link    #根查询主站有链接关系的网站
	- link:www.oldboyedu.com
############################
#组合使用查询信息
site:www.oldboyedu.com  登录
```

> 直接把OA系统找出来了

![1760359271459](images/1760359271459.png)



### (六) FoFa搜索引擎

> 黑客的浏览器，含金量不过多赘述，在淘宝15块就能买到会员
>
> https://fofa.info/

![1760359757306](images/1760359757306.png)

> .......记得登录

![1760359938120](images/1760359938120.png)

```bash
title="老男孩教育"  #从网站标题中搜索
header=""         #从http头中搜索
body=""   #从body信息中搜索内容
ip="10.0.0.100"   #从ip搜索包含10.0.0.100的网站
host=""      #从url中搜索
port="80"    #查找端口是80的资产
protocol="https"   #查询指定协议类型的资产（在开启端口扫描的情况下有效）；
os="centos"    #搜索centos系统的资产
cert="证书的10进制编号"   #查找使用这个证书的网站；
<*************************************************************>
=     #title=""   可以查询不存在的字段，和值为空的字段
!=    #取反
&&    #与
||    #或

==    #title=""   #可以查询存在的字段，或者值为空的字段
```

> 还可导出为json或csv，便于自动化

![1760360439892](images/1760360439892.png)

![1760360365163](images/1760360365163.png)



### (七)  钟馗之眼

> 和fofa差不多
>
> 下载数据要60块就很幽默
>
> https://www.zoomeye.org/

![1760360715095](images/1760360715095.png)



### (八)  威胁信息平台搜集域名

> 都是些网站，直接搜

```bash
360安全情报收集平台：https://ti.360.cn/
华为安全情报收集平台：https://isecurity.huawei.com
奇安信安全情报平台：https://ti.qianxin.com/
微步在线安全情报平台：https://x.threatbook.com/
爱站网： https://icp.aizhan.com/
工业和信息化部政务服务平台： https://beian.miit.gov.cn/
tool域名助手： https://cha.fute.com/
```

---

## **· CDN检测与IP查找**

> CDN（内容分发网络）是一个分布式服务器网络，其目标是将内容（如图片、视频、HTML页面等）快速地交付给用户。当用户访问一个使用了CDN的网站时，他们连接到的并不是网站的源服务器（真实IP），而是离他们地理位置最近的CDN边缘节点。

> **核心思维层次：**
>
> 1. **有无CDN？** -> 多地点Ping，DNS历史记录。
> 2. **有无旁路？** -> 子域名，MX/NS记录，非Web服务。
> 3. **有无历史痕迹？** -> DNS历史，网络空间搜索引擎（证书、图标、标题）。
> 4. **有无自身泄露？** -> 邮件头、RSS、文件、第三方服务。
>
> **工具链推荐：**
>
> - **检测**： `ping` + 在线多地点Ping工具 + SecurityTrails
> - **查找**： `subfinder/amass` -> `dnsx` -> `FOFA/Shodan` (基于证书/图标) -> 检查邮件头/MX记录
> - **验证**： `curl` + `nmap`

### CDN检测方法

#### 记录对比

> **原理**：CDN通常只为Web服务（A记录或CNAME）设置。而邮件服务器（MX记录）、域名服务器（NS记录）等其他记录可能仍然直接指向真实IP。

```bash
# 查询MX记录（邮件交换记录）
nslookup -type=mx target.com
# 或使用dig
dig mx target.com
```

![1760369126756](images/1760369126756.png)



```bash
# 查询NS记录（域名服务器记录）
nslookup -type=ns target.com
dig ns target.com
```

![1760369231344](images/1760369231344.png)

`结果比较`

```bash
#邮件交换记录
服务器:  UnKnown
Address:  218.203.160.194

非权威应答:
oldboyedu.com   MX preference = 5, mail exchanger = mxbiz2.qq.com
oldboyedu.com   MX preference = 5, mail exchanger = mxbiz1.qq.com

#域名服务器记录
服务器:  UnKnown
Address:  218.203.160.194

非权威应答:
oldboyedu.com   nameserver = vip2.alidns.com
oldboyedu.com   nameserver = vip1.alidns.com
```

- **结果判断**：如果查询到的MX记录或NS记录对应的IP与Web服务的IP不同，且不属于CDNIP段，那么这个IP很可能是真实IP的一部分。



#### 多ping策略

> 网站上输入域名，观察全球各地节点的解析结果是否一致。
>
> **结果判断**：
>
> **`未使用CDN`**：全球各地解析出的IP地址基本一致。
>
> **`使用CDN`**：解析出的IP地址分布在不同的地区，且IP属于CloudFlare、Akamai、Fastly等CDN服务商。
>
> https://tools.ipip.net/ping.php

![1760369697247](images/1760369697247.png)

> - **所有测试地点**都返回相同的IP：`203.107.60.192`
> - **TTL值有变化**（45-58），这是CDN的典型特征(负载均衡)
> - 这表明目标使用了**CDN服务**



#### SSL证书匹配

> **原理**：同一个域名在源服务器和CDN节点上使用的SSL证书可能相同。网络空间搜索引擎会记录它扫描每个IP时看到的证书。我们可以通过搜索证书的序列号、指纹或域名来定位使用相同证书的服务器，而源服务器可能就是其中之一。

`首先，获取目标网站的证书信息：`

![1760370800169](images/1760370800169.png)

![1760370875709](images/1760370875709.png)

```bash
# 证书SHA256指纹
证书指纹: 94b56a3e8349eb84a54b156c9948ba44829caeaed2521858e9963ca0fdcd0001

# 公钥指纹1
公钥指纹1: cb3ccbb76031e5e0138f8dd39a23f9de47ffc35e43c1144cea27d46a5ab1cb5f

# 公钥指纹2  
公钥指纹2: 8bb593a93be1d0e8aa22bb887c547890c3e706aad2dab76254f97fb36b82fc26
```

`在FOFA中搜索证书指纹`

```bash
cert="94b56a3e8349eb84a54b156c9948ba44829caeaed2521858e9963ca0fdcd0001"
```

`分析搜索结果`

> 排除已知的CDN IP段
>
> 重点关注：
>
> 类型网IP段
>
> 某省内的IP地址
>
> 开放了非标准端口的服务器

---

## **· 总结**

### 1. DNS信息收集

`目标：了解目标的网络基础设施和架构`

**关键工具与方法**：

**基础查询**：`nslookup`、`dig` - 获取各类DNS记录

**深度分析**：DNS跟踪、权威服务器查询、区域传输测试

**在线平台**：Boce、360安全大脑、Netcraft - 多维度分析

> **核心收获**：
>
> 识别服务提供商（阿里云DNS、腾讯企业邮箱等）
>
> 发现网络架构特征和配置习惯
>
> 获取关键服务器IP地址

### 2. 子域名发现

`目标：扩大攻击面，寻找薄弱环节`

**关键技术路线**：

**自动化工具**：JSFinder、dnsenum - 批量发现子域名

**搜索引擎**：Google、FoFa、钟馗之眼 - 利用公开情报

**暴力破解**：字典攻击发现隐藏资产

> **战略价值**：
>
> 发现被遗忘的测试/开发环境
>
> 定位关键业务系统（管理后台、API接口等）
>
> 找到安全防护较弱的边缘系统

### 3. CDN检测与真实IP查找

`目标：绕过防护层，直击源服务器`

**核心方法论**：

**检测阶段**：多地Ping、DNS记录对比确认CDN存在

> **绕过技术**：
>
> 历史DNS记录追溯
>
> 子域名关联分析
>
> SSL证书指纹匹配
>
> 邮件服务器头信息分析

