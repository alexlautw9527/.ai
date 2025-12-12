# .AI

維護一組 `AGENTS.md`、`commands/`、`skills/` 放在 `~/.ai/` 統一管理
用符號連結讓所有 Agent 讀取同一份設定

## 1. Init

將此資料夾，放在 `~/`，路徑會是 `~/.ai`

## 2. Setup Symlinks

`setup-ai-symlinks.sh` 會把 `AGENTS.md`、`commands/`、`skills/` 等檔案建立符號連結到各個 CLI 會讀取的位置

```bash
chmod +x ~/.ai/scripts/setup-ai-symlinks.sh
~/.ai/scripts/setup-ai-symlinks.sh
```

### 2.1 Cursor Setup

Settings → Cursor Settings → Rules and Commands → User Rules → Add Rule

新增以下規則：

```
MUST read: ~/.ai/AGENTS.md
```

## 3. 建立與更新 Skill List（for Non-Claude Agents）

> 如果主要還是使用 Cursor 和 Claude Code 可跳過此步驟

非 Claude Agents 在回覆前必須讀取 `SKILL_LIST.md`，因此新增或調整 `skills/**/SKILL.md` 後要運行：

```bash
node ~/.ai/scripts/generate-skill-list.js --print
```

- `fd` 會搜尋所有 `SKILL.md` 並解析 frontmatter 的 `name` 與 `description`
- script 直接覆寫 `SKILL_LIST.md`；加上 `--print` 方便立即檢查輸出
- 若 `fd` 缺失或沒有權限讀取 `skills/`，script 會報錯並停止

## 4. Add Figma MCP

Claude Code：

```bash
claude mcp add --transport http figma-remote-mcp https://mcp.figma.com/mcp
```

Codex：

先運行

```bash
codex mcp add figma-remote-mcp --url https://mcp.figma.com/mcp
```

編輯 `~/.codex/config.toml`，第一行新增：

```
experimental_use_rmcp_client = true
```

執行

```
codex mcp login figma-remote-mcp
```

## 5. 開始使用

Claude Code

```
/tech-spec-writer [...your context file path]
```

Codex 等，主動說明「啟用 command tech-spec-writer」他會記得去資料夾掃

## 目錄導覽

- `AGENTS.md`：全域規範
- `commands/`：常用命令範本
- `skills/`：每個技能一個目錄，含 `SKILL.md` 與相關指南；新增技能後記得重跑 `generate-skill-list.js`
- `scripts/setup-ai-symlinks.sh`：符號連結腳本，確保 `.ai` 內容在多個開發環境保持一致
