<div align="center">

<img src="skills/baidu-netdisk/assets/icon.png" width="96" alt="百度网盘助手" />

# Baidu Netdisk Skill

**用自然语言管理百度网盘**

[![CI](https://github.com/yjzhang527/baidu-netdisk-skill/actions/workflows/smoke.yml/badge.svg?branch=main)](https://github.com/yjzhang527/baidu-netdisk-skill/actions/workflows/smoke.yml)
[![Release](https://img.shields.io/github/v/release/yjzhang527/baidu-netdisk-skill?color=1769e0)](https://github.com/yjzhang527/baidu-netdisk-skill/releases/latest)
[![MIT](https://img.shields.io/badge/license-MIT-167859)](LICENSE)

Windows · macOS · Linux &nbsp; | &nbsp; x64 · ARM64

[快速开始](#快速开始) · [使用示例](#使用示例) · [手动安装](#手动安装) · [English](README.en.md)

[Skills.sh](https://skills.sh/yjzhang527/baidu-netdisk-skill/baidu-netdisk) · [真实网盘测试记录](docs/validation-v1.1.0.md)

</div>

> “看看网盘里的「项目资料」有哪些文件，帮我按大小列出来。”
>
> “在「项目资料」里建个「交付版本」文件夹，把当前目录的报告.pdf 传进去。”

直接告诉 AI 你想做什么，就能搜索和整理文件、上传下载、核对内容、创建限时分享链接或取消分享。支持 Codex、Claude Code 等能运行本地命令的 [Agent Skills](https://agentskills.io/) 助手。

首次使用自动安装 [pant](https://github.com/qwerprog/pan-tools)，手机扫码后复用本机会话。无需百度网盘桌面客户端或开发者 API Key。

> **授权提示**　这是非官方项目。扫码后，pant 可以访问账号中其他目录的文件。请仅在可信设备和可信 Agent 中使用，勿向聊天发送二维码或登录凭据。

## 快速开始

在终端运行以下命令，按提示选择要安装到的 Agent。使用此方式需要 npx。

```sh
npx skills add yjzhang527/baidu-netdisk-skill --skill baidu-netdisk
```

刷新技能列表或重启 Agent，然后试试这条只读指令。

> 使用 baidu-netdisk 检查我的百度网盘登录状态。未登录时提示我扫码。登录成功后列出根目录的文件夹。

扫码时请保持登录进程运行，在手机上确认。Windows 会打开二维码窗口，macOS 和 Linux 在终端显示二维码。已有有效的 pant 会话时会直接复用。

## 使用示例

| 目标 | 可以直接发给 Agent 的指令 |
| --- | --- |
| 查找文件 | 列出网盘 `/项目资料` 里的 PDF，按大小排序。 |
| 创建目录 | 在网盘 `/项目资料` 下新建文件夹「交付版本」。 |
| 上传文件 | 把当前目录的 `report.pdf` 上传到 `/项目资料/交付版本`，遇到同名文件就停下。 |
| 下载文件 | 把网盘 `/项目资料/交付版本/report.pdf` 下载到本地新建的 `报告副本` 目录。 |
| 核对内容 | 把刚才上传的文件回下载到临时目录，比较两份文件的 SHA-256。 |
| 搜索 | 在整个网盘中找文件名包含「年报」的文件，列出完整路径。 |
| 移动 | 把 /草稿/报告.pdf 移到已有的 /交付 目录。 |
| 复制 | 把 /交付/报告.pdf 复制到 /存档，保留原件。 |
| 重命名 | 把 /存档/报告.pdf 改名为 年报.pdf。 |
| 删除 | 将 /草稿/旧版.pdf 移入回收站。 |
| 分享 | 为 /交付/报告.pdf 创建 7 天有效的分享链接，提取码只发给我。 |
| 取消分享 | 用刚才返回的分享 ID 取消这个链接。 |

### v1.1 文件管理命令

以下参数接在启动脚本之后。完整调用示例见[终端用法](#在终端单独运行)。

| 参数 | 规则 |
| --- | --- |
| `search "/" "年报"` | 递归匹配文件名，不检索文件正文或目录名 |
| `move "/来源/a.pdf" "/交付"`、`copy "/来源/a.pdf" "/交付"` | 目标目录须已存在，同名冲突时停止 |
| `rename "/交付/a.pdf" "b.pdf"` | 在原目录改名，新名称不含路径 |
| `delete "/交付/b.pdf" CONFIRM` | 移入回收站，恢复期限以网盘规则为准 |
| `share "/交付/a.pdf" 7 CONFIRM` | 可选 1、7、30 天，pant 自动生成提取码 |
| `unshare "123456" CONFIRM` | 用真实分享 ID 撤销链接 |

每次仅处理一个明确路径，不使用通配符。删除、分享和撤销分享需要明确授权，脚本要求传入 `CONFIRM`。对目录操作会涉及其中的文件。任何拿到链接和提取码的人都可能访问分享内容，请妥善保管。

上传和下载以单个文件为单位。默认跳过同名文件。回下载校验会产生额外流量，适合交付前核对重要文件。

## 手动安装

从 [Releases](https://github.com/yjzhang527/baidu-netdisk-skill/releases/latest) 下载独立 Skill 压缩包，解压后将含有 `SKILL.md` 的整个 `baidu-netdisk` 文件夹放到下表路径。也可以直接复制仓库中的 [skills/baidu-netdisk](skills/baidu-netdisk) 目录。无需 Node.js。

| 宿主 | 个人安装目录 |
| --- | --- |
| Codex | ~/.agents/skills/baidu-netdisk/ |
| Claude Code | ~/.claude/skills/baidu-netdisk/ |
| 其他支持 Agent Skills 的宿主 | 将含 SKILL.md 的目录放到对应技能搜索路径 |

标准 Skill 文件没有统一的安装后执行机制。首次调用任何命令时，启动脚本会检查并自动准备唯一的外部客户端 [pant v5.0.1](https://github.com/qwerprog/pan-tools/releases/tag/v5.0.1)。若要在安装阶段准备好依赖，告诉 Agent “安装这个 Skill 并运行 install 做自检”，或从仓库根目录运行下方命令。宿主可能需要批准网络或执行权限。

## 在终端单独运行

以下示例以仓库根目录为起点。使用独立安装包时，将脚本路径改为解压目录下的 `scripts/pan.ps1` 或 `scripts/pan.sh`。

### Windows PowerShell 5.1 或 PowerShell 7

```powershell
$pan = (Resolve-Path ./skills/baidu-netdisk/scripts/pan.ps1).Path
& $pan install
& $pan status
# 仅未登录时执行
& $pan login
& $pan ls "/"
& $pan upload "C:\Work\report.pdf" "/项目资料"
```

### Linux 与 macOS

```sh
pan=./skills/baidu-netdisk/scripts/pan.sh
sh "$pan" install
sh "$pan" status
# 仅未登录时执行
sh "$pan" login
sh "$pan" ls "/"
sh "$pan" upload "$HOME/report.pdf" "/项目资料"
```

## 使用与授权

- 首次授权时用百度网盘 App 扫码并在手机上确认。Windows 会打开二维码，Linux 和 macOS 在终端显示。保持登录命令运行到完成，再用 status 验证。Windows 无图形界面可先运行 `$env:BAIDU_SKILL_TERMINAL='1'`。请使用自己的私密终端，避免将二维码复制到聊天。
- 已登录的 pant 会话可跨进程复用。网页版和桌面版登录互相独立。不同用户或项目可在调用前设置独立的 `PANT_CONFIG_DIR`，指向仓库之外的私有目录。不要在多个 Agent 中同时切换同一个配置的账号。
- 登录授权可能允许访问网盘中的其他文件。只在可信设备和可信 Agent 上使用，按需限制本机权限。不要提交配置、二维码、登录凭据或真实网盘日志。排查问题时请提供脱敏信息。
- `meta "/路径"` 查询元数据，`mkdir "/新目录"` 创建文件夹。上传目标是已有目录，同名默认跳过。下载用 `download "/项目资料/report.pdf" "/绝对路径/新目录"`，本地目录必须尚不存在且父目录存在。
- 不提供清空回收站、强制覆盖或永久分享操作。确认参数不能代替账号权限控制。需要强隔离时请使用独立账号和受限环境。
- 远端 MD5 有时与本地不一致。要求严格验收时请明确要求回下载并比对 SHA-256，这会消耗下载流量。单纯的上传命令不会自动回下载。

## 平台与依赖

| 系统 | 架构 | 系统工具 |
| --- | --- | --- |
| Windows | x64、ARM64 | PowerShell 5.1+、.NET |
| Linux | x64、ARM64 | POSIX sh、curl、awk、tar、gzip、sha256sum、常规系统工具 |
| macOS | Intel、Apple Silicon | 系统 sh、curl、awk、unzip、shasum、常规系统工具 |

精简 Linux 镜像请先补齐系统工具及 CA 证书。需要访问 GitHub Releases 和百度网盘。无需安装桌面客户端、Go 或 Python。Windows 的脚本执行策略、macOS 系统策略和企业代理仍然适用。

## 供应链与维护

脚本先检查 PATH 中的 pant，只有 SHA-256 与 [锁文件](skills/baidu-netdisk/scripts/pant.lock) 一致才会复用。否则使用用户缓存，首次下载按平台核验压缩包与可执行文件的两组 SHA-256，再原子写入。每次启动前都复核二进制。不会修改全局 PATH。缓存位置如下。

- Windows 使用 %LOCALAPPDATA%/baidu-netdisk-skill
- Linux 使用 $XDG_CACHE_HOME/baidu-netdisk-skill，默认 ~/.cache/baidu-netdisk-skill
- macOS 使用 ~/Library/Caches/baidu-netdisk-skill

可以用 `BAIDU_SKILL_CACHE` 指向用户私有的绝对路径。若提示缓存损坏，先检查文件来源，再移走提示中的那个缓存二进制并重新执行 install。不要跳过校验。离线预置可将锁定版本的 pant 放入 PATH，网盘操作仍需要网络。

升级时核对上游 Release 的资产摘要，逐平台解压验证二进制，更新两个脚本中的版本号和锁文件。锁文件每行依次为平台、压缩包 SHA-256、二进制 SHA-256 和压缩包内路径。提交前运行 `sh tests/smoke.sh` 或 `powershell -NoProfile -File tests/smoke.ps1`。GitHub Actions 配置覆盖六种系统与架构组合，使用隔离目录测试安装、复用和篡改拒绝，不需要网盘账号。原生平台结果以 CI 实际运行记录为准。

本仓库的脚本和说明采用 [MIT](LICENSE)。上游 [pan-tools](https://github.com/qwerprog/pan-tools) 是独立第三方项目，发行包自带 Apache-2.0 LICENSE 与 NOTICE。本仓库不包含其可执行文件或源码。百度网盘接口和认证机制可能变化。

开发者可运行 `go run tests/operations.go`，用隔离的模拟客户端检查命令参数、中文路径和危险操作拦截。六个平台均执行这组测试，无需向 CI 提供账号。仅运行测试需要 Go，使用 Skill 无需安装 Go。

## 反馈

遇到问题请[提交 Issue](https://github.com/yjzhang527/baidu-netdisk-skill/issues)，附上操作系统、CPU 架构、Agent 名称、复现步骤和脱敏报错。请勿上传真实网盘文件或账号配置。
