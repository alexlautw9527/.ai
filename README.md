# AI Configuration Setup

`.claude/`、`.codex/` 各自獨立？改了這邊忘了改那邊？

把 `AGENTS.md`、`commands/`、`skills/` 放在 `~/.ai/` 統一管理，用符號連結讓所有 CLI 工具讀取同一份設定。改一次，全部生效。

## Prerequisites

- macOS + `zsh`
- Node.js 18+ 與 `npm`
- `fd`、`rg`、`ast-grep`、`fzf` 必須在 `PATH` 中，因 scripts 與代理行為守則都強制使用這些工具

## Setup Symlinks

`setup-ai-symlinks.sh` 會把 `AGENTS.md`、`commands/`、`skills/` 等檔案建立符號連結到 CLI 會讀取的位置。若調整了檔案路徑或換新機器，務必重新執行，避免代理讀到舊設定。

```bash
chmod +x ~/.ai/scripts/setup-ai-symlinks.sh
~/.ai/scripts/setup-ai-symlinks.sh
```

## 更新 Skill List（for Non-Claude Agents）

非 Claude 代理在回覆前必須讀取 `SKILL_LIST.md`，因此新增或調整 `skills/**/SKILL.md` 後要重建：

```bash
node ~/.ai/scripts/generate-skill-list.js --print
```

- `fd` 會搜尋所有 `SKILL.md` 並解析 frontmatter 的 `name` 與 `description`
- script 直接覆寫 `SKILL_LIST.md`；加上 `--print` 方便立即檢查輸出
- 若 `fd` 缺失或沒有權限讀取 `skills/`，script 會報錯並停止

## Add Figma MCP

Claude Code：

```bash
claude mcp add --transport http figma-remote-mcp https://mcp.figma.com/mcp
```

Codex：

```bash
codex mcp add figma-remote-mcp --url https://mcp.figma.com/mcp
```

編輯 `~/.codex/config.toml`

```
rmcp_client = true

[mcp_servers.figma]
url = "https://mcp.figma.com/mcp"
```

執行

```
codex mcp login figma
```

## 目錄導覽

- `AGENTS.md`：全域規範
- `commands/`：常用命令範本
- `skills/`：每個技能一個目錄，含 `SKILL.md` 與相關指南；新增技能後記得重跑 `generate-skill-list.js`
- `scripts/setup-ai-symlinks.sh`：符號連結腳本，確保 `.ai` 內容在多個開發環境保持一致
