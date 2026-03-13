# · 概述

> Dirty Pipe（脏管道）是Linux内核中的一个漏洞（CVE-2022-0847），存在于5.8及更高版本的内核中，由Max Kellerman于2022年3月发现。该漏洞允许低权限用户覆盖任意只读文件，包括root拥有的setuid文件，从而实现权限提升。
>
> https://github.com/Arinerron/CVE-2022-0847-DirtyPipe-Exploit

漏洞存在于Linux内核的管道（pipe）机制和页缓存（page cache）管理：

- **管道（Pipe）**：用于进程间通信，内核维护环形缓冲区
- **页缓存**：内核缓存文件数据以减少磁盘I/O
- **漏洞点**：`PIPE_BUF_FLAG_CAN_MERGE`标志的错误处理

---

