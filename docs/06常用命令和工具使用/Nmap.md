# 基础扫描

  ```bash
  nmap -sV -sC -T4 <目标IP或域名>
  
  -sV: 服务版本探测
  -sC: 使用默认 NSE 脚本进行漏洞检测
  -T4: 加快扫描速度（1-5，数字越大越快）
  ```

![1757332991152](images/1757332991152.png)

> 适用场景：快速获取目标开放的端口、服务及版本信息。



# 快速扫描（仅检测开放端口）

  ```bash
  nmap -F -T4 <目标IP>
  -F: 快速扫描（仅检查常见 100 个端口）
  ```

![1757333076222](images/1757333076222.png)

> 适用场景：快速确认目标是否有开放端口。



# 全面扫描（深度探测）

  ```bash
   nmap -p- -sV -sC -O -A -T4 <目标IP>
   
  -p-: 扫描所有 65535 个端口
  -O: 操作系统检测
  -A: 全面模式（包含版本、脚本、OS 检测等）
  ```

![1757333269008](images/1757333269008.png)

> 适用场景：渗透测试中的深度信息收集。



# 隐蔽扫描（避免触发告警）

  ```bash
  nmap -sS -sV -Pn -n -T2 --min-rate=1000 <目标IP>
  
  -sS: SYN 半开扫描（不完成 TCP 握手）
  -Pn: 跳过主机发现（假设目标在线）
  -n: 禁用 DNS 解析（加快扫描）
  --min-rate=1000: 控制发包速率（降低噪音）
  ```

> 适用场景：避免被防火墙或 IDS 检测。



# UDP 端口扫描

  ```bash
   nmap -sU -p 53,123,161 <目标IP>
   
  -sU: UDP 扫描
  -p: 指定端口（如 DNS、NTP、SNMP）
  ```

> 适用场景：探测 UDP 服务（如 DNS 服务器）。



# 输出结果到文件

  ```bash
  nmap -oN result.txt -oX result.xml <目标IP>
  
  -oN: 普通文本格式
  -oX: XML 格式（适合工具解析）
  ```

> 适用场景：保存扫描结果供后续分析。
>

# 绕过防火墙（分片/欺骗）

  ```bash
  nmap -f -D RND:10 -sS -T2 <目标IP>
  
  -f: 分片数据包（绕过简单防火墙）
  -D RND:10: 使用诱饵 IP 混淆来源
  ```

> 适用场景：绕过基础防火墙规则。



---

# Nmap 漏洞扫描核心：NSE 脚本分类

Nmap 的漏洞扫描能力几乎全部来自于 NSE 脚本。这些脚本分为多个类别，与漏洞扫描相关的主要有：

- `vuln`：**最重要的类别**。包含大量已知漏洞的检查脚本（如 EternalBlue, Heartbleed, Shellshock 等）。
- `exploit`：尝试利用已知漏洞。
- `safe`：被认为侵入性小、不易引发崩溃的脚本。
- `intrusive`：侵入性强，可能被目标日志记录或导致服务崩溃。
- `version`：在端口扫描后进一步探测服务版本信息，是漏洞扫描的基础。
- `default`：使用 `-sC` 时运行的默认脚本集合，包含一些基础的安全检查。

------

# Nmap 漏洞扫描命令组合总结

## 基础漏洞扫描（最常用）

这条命令会启用所有 `vuln` 类别的脚本，对目标进行最常见的漏洞检测。

```bash
nmap -sV --script vuln <target>
```

- `-sV`：版本探测。**至关重要**，因为大多数 `vuln` 脚本需要知道服务的确切版本号才能判断是否存在漏洞。
- `--script vuln`：启用所有分类为 `vuln` 的脚本。
- **优点**：覆盖面广，一键式扫描，非常适合初步漏洞发现。
- **缺点**：速度较慢，噪音大，容易被防御设备发现。

## 针对特定服务的漏洞扫描

如果已经通过初步扫描（如 `-sV`）知道了目标运行的服务，可以针对性地使用脚本，提高效率和隐蔽性。

**a) 扫描 SMB 相关漏洞（如 EternalBlue）**

```bash
nmap -p 445 --script smb-vuln-* <target>
# 或更精确地指定几个著名漏洞
nmap -p 445 --script smb-vuln-ms17-010,smb-vuln-ms08-067 <target>
```

**b) 扫描 HTTP/Web 服务漏洞**

```bash
# 扫描常见Web漏洞（如Heartbleed, Shellshock注入点等）
nmap -p 80,443,8080 --script http-vuln-* <target>

# 扫描特定漏洞（如Apache Tomcat漏洞）
nmap -p 8080 --script http-vuln-cve2017-5638 <target>
```

**c) 扫描 FTP 服务漏洞**

```bash
nmap -p 21 --script ftp-vuln* <target>
```

**d) 扫描 SSL/TLS 漏洞（如心脏出血、弱加密套件）**

```bash
nmap -p 443 --script ssl-heartbleed,ssl-enum-ciphers <target>
```

## 结合发现与利用的扫描

> 此命令先进行 SYN 扫描发现端口，然后进行版本探测，最后运行漏洞脚本。这是非常全面但耗时的组合。
>

```bash
nmap -sS -sV --script vuln -oA vulnerability_scan <target>
```

- `-sS`：TCP SYN stealth 扫描（默认扫描方式，半开扫描，相对隐蔽）。
- `-oA`：将结果以三种格式（正常、Grepable、XML）同时输出，便于后续处理。

## 谨慎且相对隐蔽的扫描

> 低调一些，可以先使用 `safe` 类别的脚本进行初步探测。

```bash
nmap -sV --script safe -oA safe_scan <target>
```

## 使用 Nmap 的漏洞扫描与 Metasploit 联动

> Nmap 发现漏洞后，可以直接在 Metasploit 中搜索对应的利用模块。
>

1. **使用 Nmap 输出 XML 格式报告：**

   ```bash
   nmap -sV --script vuln -oX target_scan.xml <target>
   ```

2. **将 XML 报告导入 Metasploit 的数据库：**

   ```bash
   msfconsole
   msf6 > db_import /path/to/target_scan.xml
   ```

3. **在 Metasploit 中查看导入的主机、服务和漏洞信息：**

   ```bash
   msf6 > hosts
   msf6 > services
   msf6 > vulns  # 这一项会显示Nmap通过NSE脚本发现的漏洞！
   ```

## 高级技巧：自定义脚本扫描

> 如果只想使用某个特定的 NSE 脚本，可以直接指定它的路径或名称。
>

```bash
# 使用单个脚本
nmap -sV --script /path/to/script.nse <target>

# 使用多个特定脚本（用逗号分隔，不要有空格）
nmap -sV --script http-headers,http-title <target>

# 排除某个脚本
nmap -sV --script "not intrusive" <target> # 运行所有非侵入式脚本
nmap -sV --script vuln --script-args nohttpvuln # 运行vuln脚本但排除http类（假设参数有效）
```

------

## 重要参数与注意事项

1. **更新脚本库**：NSE 脚本库在不断更新。**必须定期更新**以确保能检测到最新漏洞。

   ```bash
   sudo nmap --script-updatedb
   ```

2. **提供脚本参数**：有些脚本需要额外的参数才能正常工作。

   ```bash
   # 例如，某些HTTP认证脚本需要用户名和密码
   nmap --script http-brute --script-args userdb=/usr/share/nmap/nselib/data/usernames.lst,passdb=/usr/share/nmap/nselib/data/passwords.lst <target>
   ```

3. **性能与隐匿性**：

   - `--max-parallelism 10`：限制并行扫描的数量，降低网络流量。
   - `--scan-delay 1s`：在每个探测包之间延迟1秒，避免触发IPS/IDS的速率告警。
   - **注意**：任何漏洞扫描都会产生大量日志，极易被安全设备发现。

4. **结果解读**：

   - Nmap 的漏洞扫描结果（`VULNERABLE`）通常比较准确，但**仍可能存在误报和漏报**。
   - 对于关键漏洞，建议使用专门的漏洞扫描器（如 Nessus, OpenVAS, Nexpose）进行二次确认。
   - 输出结果中的 `STATE` 字段非常关键，`open` 状态的端口才是真正的目标。

# 总结表格

| 扫描类型           | 目标                                                 | 常用命令示例                                                 | 关键参数说明                                                 | 优点与注意事项                                               |
| :----------------- | :--------------------------------------------------- | :----------------------------------------------------------- | :----------------------------------------------------------- | :----------------------------------------------------------- |
| **综合漏洞扫描**   | 对目标进行全面的常见漏洞检查。                       | `nmap -sV --script vuln <目标>`                              | `-sV`: 版本探测 `--script vuln`: 运行所有**vuln**类别脚本    | **优点**：覆盖面广，一键操作。 **注意**：速度慢，噪音大，极易被安全设备发现。 |
| **专项漏洞扫描**   | 针对特定服务或协议进行精准漏洞探测。                 | **SMB:** `nmap -p 445 --script smb-vuln-* <目标>` **HTTP:** `nmap -p 80,443 --script http-vuln-* <目标>` **FTP:** `nmap -p 21 --script ftp-vuln-* <目标>` **SSL:** `nmap -p 443 --script ssl-heartbleed <目标>` | `-p`: 指定端口 `--script`: 指定脚本类别(`*-vuln-*`)或具体脚本名 | **优点**：针对性强，效率高，结果更精准。 **注意**：需提前了解目标开放的服务。 |
| **基础安全扫描**   | 进行一般性的安全检查，侵入性较低。                   | `nmap -sV --script safe <目标>` `nmap -sV --script default <目标>` | `safe`: 运行“安全”类脚本 `default`: 运行默认脚本（包含基础检查） | **优点**：相对隐蔽，不易导致服务崩溃。 **注意**：发现的漏洞数量可能较少。 |
| **隐蔽扫描**       | 在需要降低扫描速度以避免触发防御机制时使用。         | `nmap -sS -sV --script vuln --scan-delay 1s <目标>` `nmap -sS -sV --script vuln --max-parallelism 10 <目标>` | `-sS`: SYN stealth扫描 `--scan-delay`: 包间隔延迟 `--max-parallelism`: 限制并行扫描数 | **优点**：能有效降低网络流量，绕过简单的IDS/IPS速率限制。 **注意**：扫描时间会急剧增加。 |
| **结果处理与联动** | 将扫描结果导出，供其他工具（如Metasploit）分析利用。 | `nmap -sV --script vuln -oX vulnerabilities.xml <目标>`      | `-oX`: 输出为XML格式（MSF可直接导入）                        | **优点**：便于报告生成和与渗透测试框架联动。 **注意**：XML格式保留了完整的结构化数据。 |

