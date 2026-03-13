## 目标选项

```bash
-u URL, --url=URL       目标URL（例如："http://www.site.com/vuln.php?id=1"）
-l LOGFILE              从Burp或WebScarab代理日志文件中解析目标
-m BULKFILE             扫描文本文件中给定的多个目标
-r REQUESTFILE         从文件加载HTTP请求
-g GOOGLEDORK          处理Google dork结果作为目标URL
-c CONFIGFILE          从INI配置文件中加载选项
```

## 请求选项

```bash
--method=METHOD        强制使用给定的HTTP方法（例如：PUT）
--data=DATA            通过POST发送的数据字符串
--param-del=PARAMDEL   参数值分隔符
--cookie=COOKIE        HTTP Cookie头部
--cookie-del=COOKIEDEL Cookie分隔符
--load-cookies=FILE     包含Netscape/wget格式cookie的文件
--drop-set-cookie       忽略响应中的Set-Cookie头部
--user-agent=AGENT      HTTP User-Agent头部
--random-agent         使用随机选择的User-Agent头部
--host=HOST            HTTP Host头部
--referer=REFERER      HTTP Referer头部
-H HEADER, --header=HEADER  额外的HTTP头部（例如："X-Forwarded-For: 127.0.0.1"）
--headers=HEADERS      额外的HTTP头部（用换行符分隔）
--auth-type=ATYPE      HTTP认证类型（Basic, Digest, NTLM或PKI）
--auth-cred=ACRED      HTTP认证凭证（name:password）
--auth-file=AFILE      HTTP认证PEM证书/私钥文件
--ignore-code=IGNORE   忽略（有问题的）HTTP错误代码
--ignore-proxy         忽略系统默认代理设置
--ignore-redirects     忽略重定向尝试
--ignore-timeouts      忽略连接超时
--proxy=PROXY          使用代理连接到目标URL
--proxy-cred=PCRED     代理认证凭证（name:password）
--proxy-file=PFILE     从文件加载代理列表
--tor                  使用Tor匿名网络
--tor-port=TORPORT     设置Tor代理端口而不是默认端口
--tor-type=TORTYPE     设置Tor代理类型（HTTP, SOCKS4或SOCKS5（默认））
--check-tor            检查Tor是否正确使用
--delay=DELAY          每个HTTP请求之间的延迟（秒）
--timeout=TIMEOUT      连接超时前的等待时间（秒）
--retries=RETRIES      连接超时时的重试次数
--randomize=RPARAM     随机更改给定参数的值
--safe-url=SAFEURL     测试期间经常访问的URL地址
--safe-post=SAFEPOST   发送到安全URL的POST数据
--safe-req=SAFEREQ     从文件加载安全HTTP请求
--safe-freq=SAFEFREQ   从文件加载安全的HTTP请求频率
--skip-urlencode       跳过URL编码的payload数据
--csrf-token=CSRFToken 用于保存anti-CSRF令牌的参数
--csrf-url=CSRFURL     用于提取anti-CSRF令牌的URL
--force-ssl            强制使用SSL/HTTPS
--hpp                  使用HTTP参数污染方法
--eval=EVALCODE        在请求之前评估提供的Python代码
```

## 优化选项

```bash
-o                      开启所有优化开关
--predict-output        预测常见查询输出
--keep-alive            使用持久的HTTP连接
--null-connection       检索没有实际HTTP响应体的页面
--threads=THREADS       最大并发HTTP请求数
```

## 注入选项

```bash
-p TESTPARAMETER        可测试的参数
--skip=SKIP            跳过对给定参数的测试
--skip-static          跳过测试不显示动态内容的参数
--param-exclude=EXCLUDE 正则表达式排除参数进行测试
--dbms=DBMS            强制后端DBMS为此值
--dbms-cred=DBMSCRED   DBMS认证凭证（user:password）
--os=OS                 强制后端DBMS操作系统为此值
--invalid-bignum       使用大数字使参数无效
--invalid-logical      使用逻辑操作使参数无效
--invalid-string       使用随机字符串使参数无效
--no-cast              关闭payload转换机制
--no-escape            关闭字符串转义机制
--prefix=PREFIX        注入payload的前缀字符串
--suffix=SUFFIX        注入payload的后缀字符串
--tamper=TAMPER        使用给定的脚本篡改注入数据
```

## 检测选项

```bash
--level=LEVEL           执行测试的级别（1-5，默认为1）
--risk=RISK            执行测试的风险（1-3，默认为1）
--string=STRING        查询评估为真时要匹配的字符串
--not-string=NOTSTRING 查询评估为假时要匹配的字符串
--regexp=REGEXP        查询评估为真时要匹配的正则表达式
--code=CODE            查询评估为真时要匹配的HTTP代码
--text-only            仅基于文本内容比较页面
--titles               仅基于标题比较页面
```

## 技术选项

```bash
--technique=TECH       使用的SQL注入技术（B:布尔盲注，E:报错注入，U:联合查询注入，S:堆叠查询，T:时间盲注，Q:内联查询）
--time-sec=TIMESEC     延迟DBMS响应的秒数（默认为5）
--union-cols=UCOLS     测试UNION查询注入的列范围
--union-char=UCHAR     用于暴力破解列数的字符
--union-from=UFROM     在UNION查询的FROM部分使用的表
--dns-domain=DNSDOMAIN DNS泄露攻击使用的域名
--second-url=SECONDURL 二阶响应的结果URL
--second-req=SECONDREQ 从文件加载二阶HTTP请求
```

## 指纹选项

```bash
-f, --fingerprint      执行广泛的DBMS版本指纹识别
```

## 枚举选项

```bash
-a, --all              检索所有内容
-b, --banner           检索DBMS banner
--current-user         检索DBMS当前用户
--current-db           检索DBMS当前数据库
--hostname             检索DBMS服务器主机名
--is-dba               检测DBMS当前用户是否为DBA
--users                枚举DBMS用户
--passwords            枚举DBMS用户密码哈希
--privileges           枚举DBMS用户权限
--roles                枚举DBMS用户角色
--dbs                  枚举DBMS数据库
--tables               枚举DBMS数据库表
--columns              枚举DBMS数据库表列
--schema               枚举DBMS模式
--count                检索表的条目数
--dump                 转储DBMS数据库表条目
--dump-all             转储所有DBMS数据库表条目
--search               搜索列、表和/或数据库名
--comments             检索DBMS注释
-D DB                  要枚举的DBMS数据库
-T TBL                 要枚举的DBMS表
-C COL                 要枚举的DBMS列
-X EXCLUDE             不枚举的DBMS标识符
-U USER                要枚举的DBMS用户
--exclude-sysdbs       枚举表时排除DBMS系统数据库
--pivot-column=PIVOTCOL Pivot column name
--where=DUMPWHERE      在转储表时使用WHERE条件
--start=LIMITSTART     要检索的第一个转储表条目
--stop=LIMITSTOP       要检索的最后一个转储表条目
--first=FIRSTCHAR      要检索的第一个查询输出单词字符
--last=LASTCHAR        要检索的最后一个查询输出单词字符
--sql-query=QUERY      要执行的SQL查询
--sql-shell            提示交互式SQL shell
--sql-file=SQLFILE     从文件执行SQL语句
```

## 暴力破解选项

```bash
--common-tables        检查常见表的存在性
--common-columns      检查常见列的存在性
--common-files         Check for common files existence
```

## 文件系统访问选项

```bash
--file-read=RFILE      从后端DBMS文件系统读取文件
--file-write=WFILE     写入文件到后端DBMS文件系统
--file-dest=DFILE      后端DBMS绝对文件路径写入
```

## 操作系统访问选项

```bash
--os-cmd=OSCMD         执行操作系统命令
--os-shell             提示交互式操作系统shell
--os-pwn               提示OOB shell，Meterpreter或VNC
--os-smbrelay          One click prompt for an OOB shell, Meterpreter or VNC
--os-bof               Stored procedure buffer overflow exploitation
--priv-esc             数据库进程用户权限提升
--msf-path=MSFPATH     Metasploit Framework的本地安装路径
--tmp-path=TMPPATH     远程临时文件目录的绝对路径
```

## Windows注册表访问选项

```bash
--reg-read             读取Windows注册表键值
--reg-add              写入Windows注册表键值数据
--reg-del              删除Windows注册表键值
--reg-key=REGKEY       Windows注册表键
--reg-value=REGVAL     Windows注册表键值
--reg-data=REGDATA     Windows注册表键值数据
--reg-type=REGTYPE     Windows注册表键值类型
```

## 通用选项

```bash
-s SESSIONFILE         从存储的（.sqlite）文件加载会话
-t TRAFFICFILE         记录所有HTTP流量到文本文件
--batch                从不询问用户输入，使用默认行为
--binary=BINARY        检索二进制内容时使用的数据条目
--check-internet       在评估目标之前检查互联网连接
--crawl=CRAWLDEPTH     从目标URL开始爬行网站
--crawl-exclude=EXCLUDE 正则表达式排除爬行页面
--csv-del=CSVDEL       输出中使用的CSV分隔符（默认为","）
--charset=CHARSET      强制字符编码
--dump-format=DUMPFMT  转储数据的格式（CSV（默认），HTML或SQLITE）
--encoding=ENCODING    用于数据检索的字符编码
--eta                  显示每个输出的ETA
--flush-session        刷新当前目标的会话文件
--forms                解析和测试目标URL的表单
--fresh-queries        忽略会话文件中存储的查询结果
--har=HARFILE          记录所有HTTP流量到HAR文件
--hex                  使用十六进制转换进行数据检索
--output-dir=OUTPUTDIR 自定义输出目录路径
--parse-errors         解析和显示响应中的DBMS错误消息
--preprocess=PREPROCESS 使用给定脚本预处理响应数据
--repair               重新转储具有未知字符标记（?）的条目
--save=SAVECONFIG      将选项保存到INI配置文件
--scope=SCOPE          从提供的代理日志中过滤目标的正则表达式
--test-filter=TESTFILTER 选择测试的有效载荷和/或标题（例如：ROW）
--test-skip=TESTSKIP   跳过测试的有效载荷和/或标题（例如：BENCHMARK）
--update               更新sqlmap
```

## 杂项选项

```bash
-z MNEMONICS           使用短助记符（例如："flu,bat,ban,tec=EU"）
--alert=ALERT          在找到SQL注入时运行主机操作系统命令
--answers=ANSWERS      设置预定义答案（例如："quit=N,follow=N"）
--beep                 在问题或发现SQL注入时发出提示音
--cleanup              从DBMS中删除sqlmap特定的UDF和表
--dependencies         检查缺少的（可选）sqlmap依赖项
--disable-coloring     禁用控制台输出着色
--gpage=GOOGLEPAGE     Google dork结果中使用的页码
--identify-waf         进行彻底的WAF/IPS/IDS保护测试
--mobile               通过HTTP User-Agent头部模拟智能手机
--offline              在离线模式下工作（仅使用会话数据）
--page-rank            显示Google dork结果的页面排名（PR）
--purge-output         安全删除所有内容输出目录
--smart                仅在启发式为正时进行彻底的测试
--sqlmap-shell         提示交互式sqlmap shell
--tmp-dir=TMPDIR       用于临时文件的本地目录
--web-root=WEBROOT     Web服务器文档根目录（例如："/var/www"）
--wizard               面向初级用户的简单向导界面
```

