<img src="skills/baidu-netdisk/assets/icon.png" width="96" alt="Baidu Netdisk Skill" />

# Baidu Netdisk Skill

[Skills.sh](https://skills.sh/yjzhang527/baidu-netdisk-skill/baidu-netdisk) · [Live account validation report (Chinese)](docs/validation-v1.1.0.md)

**Manage Baidu Netdisk in natural language.**

[简体中文](README.md) · [Releases](https://github.com/yjzhang527/baidu-netdisk-skill/releases/latest) · [CI](https://github.com/yjzhang527/baidu-netdisk-skill/actions/workflows/smoke.yml)

> “List the files in /Projects by size. Create a Deliverables folder there and upload report.pdf from my current directory.”

Ask Codex, Claude Code or another local [Agent Skills](https://agentskills.io/) host to check storage, list files, create folders, upload, download or verify a file. No desktop client or developer API key is required.

## Installation

```sh
npx skills add yjzhang527/baidu-netdisk-skill --skill baidu-netdisk
```

Alternatively, extract the standalone skill ZIP from Releases. Copy the entire `baidu-netdisk` folder into your host's skills directory, such as `~/.agents/skills/` for Codex or `~/.claude/skills/` for Claude Code. Reload the host if needed.

## First use

> Use baidu-netdisk to check my session. If necessary, prompt me to scan the QR code. Then list my top-level folders.

The launcher checks for a matching [pant v5.0.1](https://github.com/qwerprog/pan-tools/releases/tag/v5.0.1) binary and installs it on first use if needed. It verifies the archive and binary against [pinned SHA-256 digests](skills/baidu-netdisk/scripts/pant.lock). Keep the login process running while you scan and confirm in the Baidu Netdisk app. Future calls reuse your pant session.

> Upload report.pdf to /Reports. Stop if the name already exists. Download a temporary copy and compare SHA-256 hashes.

Transfers handle one file at a time. Uploads skip existing names. Downloads require a fresh local directory. A round-trip check consumes bandwidth. Remote MD5 values can differ from local values.

## File management in v1.1

Search recursively by filename with `search "/" "keyword"`. Use `move` or `copy` with one source path and an existing destination folder. Use `rename` with a basename. Conflicting names stop the operation.

Use `delete "/item" CONFIRM` to send an item to the recycle bin. Retention depends on Baidu. Use `share "/item" 7 CONFIRM` for a link with an automatically generated access code (1, 7 or 30 days). Revoke it with `unshare "123456" CONFIRM` using the actual share ID. Authorize only specific items, including any folder contents. Keep links and codes private.

The six CI jobs also run `go run tests/operations.go` against an isolated fake client. This checks command dispatch and safety guards without modifying a real account. Go is only a test dependency.

## Requirements and trust

Windows uses PowerShell 5.1+ and .NET. macOS and Linux use POSIX sh, curl, awk, unzip or tar with gzip, and shasum or sha256sum. All three platforms support x64 and ARM64. The [command reference](skills/baidu-netdisk/SKILL.md) covers both launchers. CI tests installation, cache reuse and tamper rejection without signing in.

This unofficial integration can access other files in the authorized account. Use only trusted local hosts. Keep QR codes, account configuration and credentials private. Set `PANT_CONFIG_DIR` to a private directory outside the repository to isolate accounts. [Report issues](https://github.com/yjzhang527/baidu-netdisk-skill/issues) with redacted logs only.

The wrappers and documentation use the [MIT license](LICENSE). The separately downloaded pant client carries its own Apache-2.0 license and notices.
