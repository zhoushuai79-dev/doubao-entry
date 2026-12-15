# doubao-entry

新机接入的**唯一入口**。这里只有引导脚本，没有任何主机数据、路径、密钥。

## 用法

Windows（PowerShell）：

```powershell
irm https://raw.githubusercontent.com/zhoushuai79-dev/doubao-entry/main/entry.ps1 | iex
```

Linux：

```bash
curl -fsSL https://raw.githubusercontent.com/zhoushuai79-dev/doubao-entry/main/entry.sh | bash
```

## 它只做三件事

1. 要访问权：已有 SSH key 就回车，否则粘贴一个只读 PAT（`doubao-hosts` 的 Contents:Read）。
2. 把私有档案仓 `doubao-hosts` 克隆到临时目录。
3. 跑 `hostctl identify`，打印本机指纹并向你报告是否已登记。

## 它**不做**什么

- 不装软件、不改系统设置、不写注册表。
- 不删临时目录（路径会打印出来，`hostctl` 还原时还要用）。
- 不含任何凭据；PAT 只在内存里用一次，不落盘。

接下去怎么走，全部由 `doubao-hosts` 里的主机档案决定，见第二大脑 `BOOT.md` §2.1。

## 备用入口（国内速度 / 已配好密钥时）

```powershell
$env:DOUBAO_HOSTS_URL = 'git@github-hostctl:zhoushuai79-dev/doubao-hosts.git'
irm https://cdn.jsdelivr.net/gh/zhoushuai79-dev/doubao-entry@main/entry.ps1 | iex
```

设了 `DOUBAO_HOSTS_URL` 就不再问 PAT，直接用它拉档案仓。`cdn.jsdelivr.net` 与 `raw.githubusercontent.com` 互为备份，哪个通用哪个。
