# AI Workspace Guidance

共用工作區規範，適用於 Claude Code、Gemini CLI 等所有 AI 代理。

## 工作區概述

這是一個「多 AI 代理協作中心」，讓 Claude Code、Gemini CLI、Cursor 共享同一套 Skills、Commands 與規範。唯一的知識來源（Source of Truth）是 `.ai/` 目錄；各工具透過 Windows Junction（或 Symlink）指向此處。

## 初始化設定

新環境或新增工具時，執行 setup 腳本建立 Junction 連結：

```powershell
pwsh -File scripts/setup/setup.ps1
```

這會在 `.claude/`、`.gemini/`、`.cursor/` 下建立指向 `.ai/` 子目錄的 Junction，無需 Administrator 權限。

## 目錄架構（關鍵路徑）

```
ai-workspace/
├── .ai/               # 所有 AI 工具的共用知識庫 (Source of Truth)
│   ├── skills/        # 共用技能庫（各工具透過 Junction/Symlink 指向此處）
│   ├── commands/      # 共用自訂指令
│   └── rules/         # 專案規則與SOP、CLI 代理行為規範（system-prompt-tw/en.md）
├── .gemini/           # Gemini CLI 設定（skills/, commands/ 為 Junction）
├── .claude/           # Claude Code 設定（skills/, commands/ 為 Junction）
├── .cursor/           # Cursor 設定（rules/ 為 Junction）
├── .ai-selector/      # AI Workspace Selector（跨工具啟動器）
├── projects/          # 實際開發專案
├── docs/              # 技術文件與 SOP
└── scripts/           # 自動化腳本（含 setup.ps1）
```

## CLI 代理行為規範

請依語言版本擇一閱讀，作為本工作區的行為準則：

- 繁體中文：`.ai/rules/system-prompt-tw.md`
- English：`.ai/rules/system-prompt-en.md`

## Skills 使用規範

開始任務前先識別對應 Skill，從 `.ai/skills/<skill-name>/SKILL.md` 載入：

| 觸發情境                   | Skill 路徑                            |
| -------------------------- | ------------------------------------- |
| UI設計、CSS、排版、視覺    | `.ai/skills/ui-ux-pro-max/SKILL.md`   |
| 前端元件、樣式             | `.ai/skills/frontend-design/SKILL.md` |
| MCP 伺服器、工具整合       | `.ai/skills/mcp-builder/SKILL.md`     |
| Claude API / Anthropic SDK | `.ai/skills/claude-api/SKILL.md`      |
| Excel / 試算表             | `.ai/skills/xlsx/SKILL.md`            |
| PDF 操作                   | `.ai/skills/pdf/SKILL.md`             |
| PowerPoint                 | `.ai/skills/pptx/SKILL.md`            |
| Word 文件                  | `.ai/skills/docx/SKILL.md`            |
| 網頁應用測試               | `.ai/skills/webapp-testing/SKILL.md`  |

## 自訂指令

`.ai/commands/` 內的指令可直接以 `/` 呼叫：

- `/code-review` — 程式碼審查
- `/explain` — 程式碼說明
- `/summary` — 專案筆記總結 SOP
- `/create-commands` — 建立新自訂指令

## 專案筆記 SOP

AI 代理完成新專案分析後，須執行：

1. **技術掃描**：分析架構、技術棧與核心功能
2. **生成筆記**：於 `docs/projects/<project_name>/SUMMARY.md` 建立摘要
3. **持續更新**：重大架構調整均記錄於對應的專案筆記目錄

## AI Workspace Selector

`.ai-selector/` 提供 PowerShell 模組，安裝後可用：

```powershell
ai           # 互動式選擇 AI 工具與工作區並啟動
ws add .     # 新增當前目錄為工作區
ws list      # 列出所有工作區
```

## 回應語言

預設使用**繁體中文**與使用者溝通。程式碼的變數命名與註解保持**英文**。

## Junction 維護注意事項

修改 `.ai/` 下的目錄結構後，各工具的 Junction 自動反映，無需手動同步。若 Junction 損毀，重新執行 `setup.ps1` 即可修復。
