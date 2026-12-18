# Baidu Netdisk Skill · 百度网盘

面向支持 [Agent Skills](https://agentskills.io/) 且能运行本地命令的 AI 助手。用自然语言查询百度网盘、创建目录、上传和下载单个文件。支持中文路径，复用当前用户的 pant 登录状态。非百度官方项目。

> “把本地 report.pdf 上传到网盘 /项目资料/，遇到同名文件就停下，完成后核对大小。”

## 安装

执行以下命令，按提示选择 Codex、Claude Code 或其他兼容宿主。使用此安装方式需要 npx。安装器完成后可重启宿主或刷新技能列表。

```sh
npx skills add yjzhang527/baidu-netdisk-skill --skill baidu-netdisk
```

也可以直接复制整个 [skills/baidu-netdisk](skills/baidu-netdisk) 目录，保留子目录。手工安装不需要 Node.js。只需选择一种方式。

| 宿主 | 个人安装目录 |
| --- | --- |
| Codex | ~/.agents/skills/baidu-netdisk/ |
| Claude Code | ~/.claude/skills/baidu-netdisk/ |
| 其他支持 Agent Skills 的宿主 | 将含 SKILL.md 的目录放到对应技能搜索路径 |

标准 Skill 文件没有统一的安装后执行机制。首次调用任何命令时，启动脚本会检查并自动准备唯一的外部客户端 [pant v5.0.1](https://github.com/qwerprog/pan-tools/releases/tag/v5.0.1)。若要在安装阶段准备好依赖，告诉 Agent “安装这个 Skill 并运行 install 做自检”，或从仓库根目录运行下方命令。宿主可能需要批准网络或执行权限。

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
- 不提供删除、覆盖、分享操作。不要将 AI 的行为约定当作访问控制。需要强隔离时请使用独立账号和受限环境。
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

## English quick start

Copy `skills/baidu-netdisk` into a compatible agent's skills directory or run `npx skills add yjzhang527/baidu-netdisk-skill --skill baidu-netdisk`. Ask your agent to check your Baidu Netdisk session. The first invocation provisions a hash-pinned pant CLI. Scan the QR code privately if needed. The launchers share the command contract documented in [SKILL.md](skills/baidu-netdisk/SKILL.md). This unofficial integration requires a trusted local shell, HTTPS access and a Baidu account.
